import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/ar_core/abstractions/image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/implementations/static_image/static_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_availability.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/utils/coordinate_converter.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state_provider.dart';
import 'package:grande_panorama_ar/ar_core/widgets/camera_permission_gate.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/timeline/timeline_domain.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import '../config/panorama_reference_images.dart';
import '../controllers/panorama_ar_state.dart';
import '../providers/panorama_ar_providers.dart';
import '../../providers/panorama_providers.dart';
import '../../models/poi.dart';
// POIRenderMode + POIRenderSpec — used to filter and style markers from renderSpecs.
import '../../services/poi_visibility_service.dart';
import 'ar_debug_overlay.dart';
import 'poi_detail_sheet.dart';
import 'poi_summary_card.dart';
import 'ar_first_time_overlay.dart';
import 'ar_not_available_widget.dart';
import 'ar_poi_marker.dart';
import 'ar_tracking_indicator.dart';
import 'panorama_top_bar.dart';
import 'poi_legend_button.dart';

// ─────────────────────────────────────────────────────────────────────────────
// EPOCH LABEL AUTO-HIDE WRAPPER
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps [EpochLabel] with auto-hide behaviour.
///
/// On first render the label is immediately visible for 3 seconds, then
/// fades out.  Each subsequent epoch change restarts the 3-second timer so
/// the label re-appears briefly then hides again.
///
/// WHY HERE and not inside [EpochLabel]?
///   [EpochLabel] is also used by [TimelineSlider] tests that assert the
///   label is always visible.  Moving the hide logic to the AR view keeps
///   the base widget unchanged and all existing tests green.
class _EpochLabelAutoHide extends ConsumerStatefulWidget {
  const _EpochLabelAutoHide();

  @override
  ConsumerState<_EpochLabelAutoHide> createState() =>
      _EpochLabelAutoHideState();
}

class _EpochLabelAutoHideState extends ConsumerState<_EpochLabelAutoHide> {
  Timer? _hideTimer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _scheduleHide();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  /// Cancels any pending timer, makes label visible, and starts a new 3 s
  /// countdown to hide it.
  void _scheduleHide() {
    _hideTimer?.cancel();
    if (mounted) setState(() => _visible = true);
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch the epoch so we restart the timer on every epoch change.
    ref.listen(timelineProvider, (_, __) => _scheduleHide());

    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: AnimationTokens.medium,
      child: const EpochLabel(),
    );
  }
}

/// Main AR view for the panorama domain.
///
/// Shows the AR background (offline static image OR live camera) plus
/// the POI marker overlay, tracking state indicators, and the mode toggle.
///
/// ## Layout structure
/// ```
/// Scaffold
///   AppBar [title, AR mode toggle via PanoramaTopBar, visibility toggle]
///   body: Stack
///     ├─ LayoutBuilder ─ _buildARScene (background + markers)
///     ├─ searching overlay (conditional)
///     ├─ error overlay (conditional)
///     ├─ tracking indicator (Positioned top-left)
///     └─ debug panel (Positioned top-right, kDebugMode only)
/// ```
class PanoramaARView extends ConsumerStatefulWidget {
  const PanoramaARView({super.key});

  @override
  ConsumerState<PanoramaARView> createState() => _PanoramaARViewState();
}

class _PanoramaARViewState extends ConsumerState<PanoramaARView> {
  /// Natural pixel dimensions of the panorama mosaic image.
  ///
  /// Resolved once on init via [_loadImageInfo].
  /// Used by [computeBoxFitContainLayout] to position POI markers correctly
  /// when drawing screen-space markers in live mode.
  /// The scene is NOT gated on this — the camera/offline viewers handle their
  /// own loading states.
  ui.Image? _panoramaImage;

  /// Debounce timer for [ViewportStateNotifier.updateFromMatrix].
  ///
  /// The [TransformationController] fires on every animation tick (up to 60/s).
  /// Writing to the Riverpod state on every tick would cause the full POI
  /// marker layer to rebuild at 60 fps — unnecessarily expensive in Phase 1.
  /// A 16 ms debounce limits updates to at most one per raster frame.
  Timer? _viewportDebounce;

  @override
  void initState() {
    super.initState();
    _loadImageInfo();
    // Wire viewport matrix listener after first frame so providers are ready.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _attachViewportListener(),
    );
  }

  @override
  void dispose() {
    _viewportDebounce?.cancel();
    super.dispose();
  }

  /// Attaches a debounced [TransformationController] listener to
  /// [ViewportStateNotifier].
  ///
  /// Only wired for [StaticImageFrameProvider] (offline mode). The live-AR
  /// path uses [ViewportStateNotifier.updateFromARPose] instead.
  void _attachViewportListener() {
    if (!mounted) return;
    final frameProvider = ref.read(offlineFrameProviderProvider);
    if (frameProvider is! StaticImageFrameProvider) return;

    frameProvider.transformationController.addListener(() {
      _viewportDebounce?.cancel();
      _viewportDebounce = Timer(const Duration(milliseconds: 16), () {
        if (!mounted) return;
        ref
            .read(viewportStateProvider.notifier)
            .updateFromMatrix(
              frameProvider.transformationController.value,
              frameProvider.imageSize,
              frameProvider.viewportSize,
            );
      });
    });
  }

  /// Resolve the asset image once to get its natural pixel dimensions.
  ///
  /// This is needed to compute the exact BoxFit.contain layout for POI
  /// marker positioning. On error, falls back to a known aspect ratio so
  /// the UI never stays stuck on the loading spinner.
  Future<void> _loadImageInfo() async {
    final imageProvider = const AssetImage(kPanoramaMosaicAssetPath);
    final stream = imageProvider.resolve(const ImageConfiguration());

    stream.addListener(
      ImageStreamListener(
        (info, _) {
          if (mounted) {
            setState(() {
              _panoramaImage = info.image;
              if (kDebugMode) {
                debugPrint(
                  '[PanoramaAR] Image loaded: '
                  '${_panoramaImage!.width}x${_panoramaImage!.height}',
                );
              }
            });
          }
        },
        onError: (error, _) {
          if (kDebugMode) debugPrint('[PanoramaAR] Image load error: $error');
          // No-op: scene renders without image info; markers use fallback dims.
        },
      ),
    );
  }

  // ── build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Select only the fields used outside of _buildARScene so that a change to
    // renderSpecs or showMarkers does NOT rebuild the overlay layer, and a
    // displayMode change does NOT trigger a full AR scene rebuild.
    final trackingState = ref.watch(
      panoramaARControllerProvider.select((s) => s.trackingState),
    );
    final errorMessage = ref.watch(
      panoramaARControllerProvider.select((s) => s.errorMessage),
    );
    final arState = ref.watch(panoramaARControllerProvider);
    final displayMode = ref.watch(poiDisplayModeProvider);
    final selectedPOI = ref.watch(selectedPOIProvider);

    return Scaffold(
      // No AppBar — full-screen immersive layout; custom chrome via Stack.
      // ExcludeFocusTraversal at body level ensures the focus-traversal system
      // never walks into the InteractiveViewer's internal _RenderTheater, which
      // is not yet laid out when focus traversal runs after the first build.
      // This is the definitive fix for the "RenderBox NEEDS-LAYOUT" assertion.
      body: ExcludeFocusTraversal(
        child: Stack(
          children: [
            // ── [0] Background + POI marker layer ──────────────────────────
            // In offline mode show immediately — markers use provider imageSize.
            // In live mode show immediately too — the camera preview handles its
            // own loading state (spinner while initialising, preview when ready).
            _buildARScene(context, arState),

            // ── [1] ARFirstTimeOverlay (full-screen, live mode only) ───────
            const Positioned.fill(child: ARFirstTimeOverlay()),

            // ── [2a] POISummaryCard overlay (conditional) ─────────────────
            //
            // Layout rules:
            //   • Card is always 280 dp wide (never stretches).
            //   • Positioned near the marker using the POI's normalised X
            //     coordinate, clamped so the card never overflows the screen.
            //   • A full-screen transparent GestureDetector placed BEHIND the
            //     card closes it when the user taps anywhere else.
            if (displayMode == POIDisplayMode.summary && selectedPOI != null)
              Positioned.fill(
                child: _buildSummaryCardWithBarrier(context, selectedPOI),
              ),

            // ── [2b] POIDetailSheet overlay (conditional, full-screen) ─────
            if (displayMode == POIDisplayMode.sheet && selectedPOI != null)
              POIDetailSheet(poi: selectedPOI),

            // ── [2c] Searching overlay ─────────────────────────────────────
            if (trackingState.isSearching) _buildSearchingOverlay(context),

            // ── [3] Error overlay ──────────────────────────────────────────
            if (trackingState.hasError && errorMessage != null)
              _buildErrorOverlay(context, errorMessage),

            // ── [4] ARTrackingIndicator (bottom-left, live mode only) ──────
            Positioned(
              bottom: Spacing.xl2 + 120,
              left: Spacing.lg,
              child: const ARTrackingIndicator(),
            ),

            // ── [5] AR debug overlay (compile-time gated, dev only) ────────
            if (kShowARDebugOverlay)
              Positioned(
                bottom: Spacing.sm,
                left: Spacing.sm,
                child: const ARDebugOverlay(),
              ),

            // ── [6] Epoch label (above timeline slider, auto-hides after 3s) ─
            Positioned(
              bottom: Spacing.xl2 + 64,
              left: Spacing.lg,
              child: const _EpochLabelAutoHide(),
            ),

            // ── [7] Timeline slider (bottom, above safe area) ──────────────
            // Hidden (but not removed) when a POI overlay is open — removal
            // causes layout jump; IgnorePointer keeps the layout stable while
            // preventing accidental epoch changes while reading POI details.
            Positioned(
              bottom: Spacing.xl2,
              left: Spacing.lg,
              right: Spacing.lg,
              child: AnimatedOpacity(
                opacity: displayMode == POIDisplayMode.none ? 1.0 : 0.0,
                duration: AnimationTokens.fast,
                child: IgnorePointer(
                  ignoring: displayMode != POIDisplayMode.none,
                  child: const SafeArea(top: false, child: TimelineSlider()),
                ),
              ),
            ),

            // ── [8] POI Legend Button (top-right, below status bar) ────────
            const Positioned(
              top: kToolbarHeight,
              right: 0,
              child: SafeArea(
                bottom: false,
                left: false,
                child: Padding(
                  padding: EdgeInsets.only(top: Spacing.sm, right: Spacing.md),
                  child: POILegendButton(),
                ),
              ),
            ),

            // ── [9] Top bar (last = rendered on top of all content) ────────
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: PanoramaTopBar(),
            ),
          ],
        ),
      ),
    );
  }

  // ── AR scene (background + markers) ───────────────────────────────────────

  /// Builds the full AR scene: background viewer + POI marker overlay.
  ///
  /// The background comes from [ImageFrameProvider.buildViewerWidget], which
  /// returns an [InteractiveViewer] in offline mode or a camera preview in
  /// live mode. POI markers are overlaid using [BoxFit.contain] math to place
  /// each marker at the correct screen coordinate.
  /// Builds the full AR scene: background viewer + POI marker overlay.
  ///
  /// ## Offline mode
  /// Uses [StaticImageFrameProvider.buildViewerWithOverlay] so that POI
  /// markers are placed INSIDE the [InteractiveViewer] child — they live in
  /// image-pixel coordinates and pan/zoom with the image automatically.
  ///
  /// ## Live mode
  /// The camera preview fills the screen.  POI markers are overlaid on top
  /// of the camera feed using [BoxFit.contain] math.
  Widget _buildARScene(BuildContext context, PanoramaARState arState) {
    final frameProvider = ref.watch(imageFrameProviderProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final containerSize = constraints.biggest;

        // Notify static provider of current viewport size (for visibleRegion).
        _notifyViewportSize(frameProvider, containerSize);

        // Offline mode: show markers as soon as we have POIs loaded (the mock
        // session goes straight to tracking after a short delay — no image
        // matching is needed in offline/browse mode).
        // Uses renderSpecs so epoch filtering and label-overlap suppression apply.
        final showMarkersOffline =
            arState.showMarkers &&
            arState.renderSpecs.isNotEmpty &&
            arState.trackingState == ARTrackingState.tracking;

        // Live mode: only show markers when the panorama image has been
        // physically recognised by the AR tracker (anchor present).
        final showMarkersLive =
            arState.showMarkers &&
            arState.trackingState == ARTrackingState.tracking &&
            arState.currentAnchor != null;

        // ── OFFLINE mode: markers go INSIDE the InteractiveViewer ─────────
        if (!arState.isLiveMode && frameProvider is StaticImageFrameProvider) {
          // Use the provider's declared image size (matches the asset).
          final imageW = frameProvider.imageSize.width;
          final imageH = frameProvider.imageSize.height;

          final overlays = showMarkersOffline
              ? _buildPOIMarkersInImageSpace(arState, imageW, imageH)
              : <Widget>[];

          if (kDebugMode && showMarkersOffline) {
            debugPrint(
              '[PanoramaAR] offline markers: ${overlays.length}'
              ' trackingState=${arState.trackingState.name}'
              ' imageSize=${imageW.toInt()}x${imageH.toInt()}',
            );
          }

          return frameProvider.buildViewerWithOverlay(
            context,
            ref,
            overlayChildren: overlays,
          );
        }

        // Safety-net: if we reach this point while NOT in live mode (e.g. in
        // tests where frameProvider is MockImageFrameProvider rather than
        // StaticImageFrameProvider, so the early-exit above was skipped), fall
        // back to a plain viewer rather than touching any AR/camera channel.
        if (!arState.isLiveMode) {
          return SizedBox(
            width: containerSize.width,
            height: containerSize.height,
            child: frameProvider.buildViewerWidget(context, ref),
          );
        }

        // ── LIVE mode: guard for AR availability ──────────────────────────
        // Check whether ARCore is available on this device before trying to
        // build the AR view. On unsupported hardware (e.g. Redmi Note 14 Pro)
        // we show ARNotAvailableWidget with a CTA to switch to offline mode.
        final availabilityAsync = ref.watch(arAvailabilityProvider);

        // While the probe is in-flight, show a small spinner (resolves fast).
        if (availabilityAsync.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // If unavailable (or probe errored), show the friendly fallback UI.
        final availability =
            availabilityAsync.value ?? ArAvailability.unavailable;
        if (availability == ArAvailability.unavailable) {
          if (kDebugMode) {
            debugPrint('[PanoramaAR] ARCore unavailable — showing fallback UI');
          }
          return const ARNotAvailableWidget();
        }

        // ── LIVE mode: background + markers in screen space ───────────────
        // When running with real AR (--dart-define=USE_REAL_AR=true), the
        // ar_flutter_plugin_plus ARView widget renders the native camera feed
        // and manages camera permissions internally — we use buildARWidget().
        //
        // When using mocks (default / no dart-define), we keep the original
        // CameraFrameProvider path for UI development without a device.
        final Widget background = SizedBox(
          width: containerSize.width,
          height: containerSize.height,
          child: kUseRealAR
              ? ref.read(arSessionManagerProvider).buildARWidget(context)
              : CameraPermissionGate(
                  child: frameProvider.buildViewerWidget(context, ref),
                ),
        );

        // Log live-mode marker state every time this builder runs.
        // This makes it immediately obvious in test output whether mock anchors
        // are leaking into live mode (shows "LIVE markers: N anchor:X").
        if (kDebugMode && arState.isLiveMode) {
          final liveMarkerCount = showMarkersLive
              ? arState.renderSpecs.length
              : 0;
          debugPrint(
            '[PanoramaAR] LIVE markers: $liveMarkerCount'
            ' showMarkersLive=$showMarkersLive'
            ' anchor=${arState.currentAnchor != null ? arState.currentAnchor!.imageId : "null"}'
            ' trackingState=${arState.trackingState.name}',
          );
        }

        return Stack(
          children: [
            Positioned.fill(child: background),
            if (showMarkersLive)
              ..._buildPOIMarkersInScreenSpace(arState, containerSize),
          ],
        );
      },
    );
  }

  /// Notifies a [StaticImageFrameProvider] of the current viewport size.
  void _notifyViewportSize(ImageFrameProvider provider, Size size) {
    if (provider is StaticImageFrameProvider) {
      provider.updateViewportSize(size);
    }
  }

  /// Builds [Positioned] POI markers in IMAGE-PIXEL coordinates.
  ///
  /// These are placed inside the [InteractiveViewer] child [Stack], so they
  /// automatically pan and zoom with the image.
  ///
  /// [imageW] / [imageH] are the natural pixel dimensions of the panorama.
  /// Each marker is placed at `(poi.x * imageW, poi.y * imageH)`.
  ///
  /// Uses [PanoramaARState.renderSpecs] so epoch filtering, opacity, and
  /// label-overlap suppression (from [POIVisibilityService]) are applied.
  List<Widget> _buildPOIMarkersInImageSpace(
    PanoramaARState arState,
    double imageW,
    double imageH,
  ) {
    return arState.renderSpecs
        .where((spec) => spec.mode != POIRenderMode.hidden)
        .map((spec) {
          final poi = spec.poi;
          final halfSize = spec.lodScale.sizeDp / 2;
          final left = poi.x * imageW - halfSize;
          final top = poi.y * imageH - halfSize;

          return Positioned(
            left: left,
            top: top,
            child: ARPOIMarker(
              poi: poi,
              lodScale: spec.lodScale,
              isSelected: ref.read(selectedPOIProvider)?.id == poi.id,
              isVisible: arState.showMarkers,
              opacity: spec.opacity,
              showLabel: spec.showLabel,
              onTap: () {
                if (kDebugMode) {
                  debugPrint('[PanoramaAR] Marker tapped: ${poi.id}');
                }
                ref.read(selectedPOIProvider.notifier).selectPOI(poi);
                ref
                    .read(poiDisplayModeProvider.notifier)
                    .open(POIDisplayMode.summary);
              },
            ),
          );
        })
        .toList();
  }

  /// Builds [Positioned] POI markers in SCREEN-PIXEL coordinates.
  ///
  /// Used in live (camera) mode where there is no [InteractiveViewer] and
  /// the POI overlay uses [BoxFit.contain] math against the container size.
  List<Widget> _buildPOIMarkersInScreenSpace(
    PanoramaARState arState,
    Size containerSize,
  ) {
    final imageWidth = _panoramaImage?.width.toDouble() ?? 4000.0;
    final imageHeight = _panoramaImage?.height.toDouble() ?? 1000.0;

    final layout = computeBoxFitContainLayout(
      containerSize: containerSize,
      imageSize: Size(imageWidth, imageHeight),
    );

    // Use renderSpecs so epoch filtering, opacity, and label-overlap apply.
    return arState.renderSpecs
        .where((spec) => spec.mode != POIRenderMode.hidden)
        .map((spec) {
          final poi = spec.poi;
          final screenPos = poiToScreenPosition(
            normalizedX: poi.x,
            normalizedY: poi.y,
            layout: layout,
          );

          return Positioned(
            left: screenPos.dx,
            top: screenPos.dy,
            child: ARPOIMarker(
              poi: poi,
              lodScale: spec.lodScale,
              isSelected: ref.read(selectedPOIProvider)?.id == poi.id,
              isVisible: arState.showMarkers,
              opacity: spec.opacity,
              showLabel: spec.showLabel,
              onTap: () {
                if (kDebugMode) {
                  debugPrint('[PanoramaAR] Marker tapped: ${poi.id}');
                }
                ref.read(selectedPOIProvider.notifier).selectPOI(poi);
                ref
                    .read(poiDisplayModeProvider.notifier)
                    .open(POIDisplayMode.summary);
              },
            ),
          );
        })
        .toList();
  }

  // ── Overlays ───────────────────────────────────────────────────────────────

  /// Builds the [POISummaryCard] positioned near its marker, plus a
  /// full-screen transparent barrier that closes the card on tap-outside.
  ///
  /// Positioning logic:
  ///   - The card is always [_kCardWidth] dp wide.
  ///   - The left edge is derived from [poi.x] (normalised 0–1) scaled to the
  ///     screen width, then nudged left by half the card width so the card
  ///     centres on the marker.
  ///   - The result is clamped so the card never overflows screen edges.
  ///   - If the POI is in the upper third of the screen (y < 0.33) the card
  ///     appears BELOW the marker (S5 card-flip rule); otherwise above.
  static const double _kCardWidth = 280;

  Widget _buildSummaryCardWithBarrier(BuildContext context, POI poi) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;

    // Derive horizontal position from the POI's normalised X coordinate.
    final rawLeft = poi.x * screenWidth - _kCardWidth / 2;
    final left = rawLeft.clamp(
      Spacing.lg,
      screenWidth - _kCardWidth - Spacing.lg,
    );

    // Card-flip: if the POI sits in the top-third of the screen place the
    // card below the marker (i.e. at a higher top value).  Otherwise place
    // it above the timeline chrome at the usual bottom offset.
    final isNearTop = poi.y < 0.33;
    final cardBottom = isNearTop
        ? null // will use 'top' instead
        : Spacing.xl2 + 140.0;
    final cardTop = isNearTop ? screenHeight * poi.y + Spacing.xl : null;

    return Stack(
      children: [
        // ── Tap-outside barrier (full-screen, behind the card) ───────────
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              ref.read(poiDisplayModeProvider.notifier).close();
              ref.read(selectedPOIProvider.notifier).selectPOI(null);
            },
          ),
        ),

        // ── The card itself (fixed width, positioned near marker) ─────────
        Positioned(
          key: const Key('poi_summary_card_positioned'),
          bottom: cardBottom,
          top: cardTop,
          left: left,
          width: _kCardWidth,
          child: POISummaryCard(poi: poi),
        ),
      ],
    );
  }

  Widget _buildSearchingOverlay(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(
        (255 * 0.5).round(),
      ), // AR overlay: scrim over live camera feed
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(Spacing.xl),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search, size: 64, color: context.primary),
                const SizedBox(height: Spacing.lg),
                Text(
                  ref.tr(
                    t(
                      pt: 'Aponte a câmera para o panorama',
                      en: 'Point camera at the panorama',
                    ),
                  ),
                  style: context.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Spacing.md),
                Text(
                  ref.tr(
                    t(
                      pt: 'Procurando pela imagem de referência...',
                      en: 'Searching for reference image...',
                    ),
                  ),
                  style: context.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOverlay(BuildContext context, String errorMessage) {
    return Container(
      color: Colors.black.withAlpha(
        (255 * 0.7).round(),
      ), // AR overlay: error scrim over live camera feed
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(Spacing.xl),
          color: context.error.withAlpha((255 * 0.1).round()),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 64, color: context.error),
                const SizedBox(height: Spacing.lg),
                Text(
                  ref.tr(t(pt: 'Erro no AR', en: 'AR Error')),
                  style: context.headlineSmall.copyWith(color: context.error),
                ),
                const SizedBox(height: Spacing.md),
                Text(
                  errorMessage,
                  style: context.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
