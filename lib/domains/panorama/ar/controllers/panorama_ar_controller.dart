import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/ar_core/abstractions/ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/abstractions/ar_session_manager.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_session_config.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state_provider.dart';
import 'package:grande_panorama_ar/domains/panorama/services/poi_visibility_service.dart';
import 'package:grande_panorama_ar/domains/timeline/providers/timeline_provider.dart';
import '../../repositories/pois_repository.dart';
import '../../providers/panorama_providers.dart';
import '../config/panorama_reference_images.dart';
import '../providers/ar_infrastructure_providers.dart';
import 'panorama_ar_state.dart';

/// Panorama AR Controller
///
/// Manages AR state for the panorama domain.
/// Coordinates between:
/// - AR session/tracking (via ARSessionManager and ARImageTracker)
/// - POI data (via POIsRepository)
/// - Scene building (via PanoramaARSceneBuilder)
/// - UI state (PanoramaARState)
///
/// [ImageFrameProvider] lifecycle is managed by [imageFrameProviderProvider]
/// (which reads [offlineFrameProviderProvider] or [liveFrameProviderProvider]
/// based on [PanoramaARState.isLiveMode]).  The controller just calls
/// [start]/[stop] on the active provider when the mode changes.
class PanoramaARController extends Notifier<PanoramaARState> {
  late final POIsRepository _repository;
  late final ARSessionManager _sessionManager;
  late final ARImageTracker _tracker;

  static const _visibilityService = POIVisibilityService();
  static const _visibilityConfig = POIVisibilityConfig.phase1();

  StreamSubscription<ARTrackingState>? _stateSubscription;
  StreamSubscription? _anchorSubscription;

  @override
  PanoramaARState build() {
    _repository = ref.read(poisRepositoryProvider);
    _sessionManager = ref.read(arSessionManagerProvider);
    _tracker = ref.read(arImageTrackerProvider);

    // Recompute renderSpecs whenever viewport zoom/region changes.
    ref.listen(viewportStateProvider, (_, __) => _recomputeRenderSpecs());

    // Recompute renderSpecs whenever the selected epoch changes.
    ref.listen(timelineProvider, (_, __) => _recomputeRenderSpecs());

    ref.onDispose(() {
      _stateSubscription?.cancel();
      _anchorSubscription?.cancel();
      _tracker.clearImages();
      _sessionManager.dispose();
    });

    _initialize();
    return const PanoramaARState();
  }

  /// Recompute [PanoramaARState.renderSpecs] from the current POI list,
  /// viewport state, and selected epoch.
  ///
  /// No-op if POIs haven't been loaded yet.
  void _recomputeRenderSpecs() {
    if (!ref.mounted) return;
    final pois = state.allPOIs;
    if (pois.isEmpty) return;

    final viewport = ref.read(viewportStateProvider);
    final epoch = ref.read(timelineProvider);
    final specs = _visibilityService.computeVisible(
      allPois: pois,
      viewport: viewport,
      epoch: epoch,
      config: _visibilityConfig,
    );
    state = state.copyWith(renderSpecs: specs);
    if (kDebugMode) {
      debugPrint(
        '[PanoramaAR] renderSpecs: ${specs.length} visible'
        ' (epoch=${epoch.name}, lod=${viewport.lodTier.name})',
      );
    }
  }

  /// Initialize AR session and load POIs.
  Future<void> _initialize() async {
    try {
      if (kDebugMode) debugPrint('[PanoramaAR] Initializing...');

      final pois = await _repository.loadPOIs();
      if (!ref.mounted) return;
      if (kDebugMode) debugPrint('[PanoramaAR] Loaded ${pois.length} POIs');

      state = state.copyWith(allPOIs: pois);
      if (kDebugMode) {
        debugPrint(
          '[PanoramaAR] State updated: allPOIs=${pois.length} trackingState=${state.trackingState.name}',
        );
      }

      // Compute initial renderSpecs now that POIs are available.
      _recomputeRenderSpecs();

      final config = ARSessionConfig.imageTracking();
      await _sessionManager.initialize(config);
      if (!ref.mounted) return;

      _stateSubscription = _sessionManager.stateStream.listen((s) {
        if (!ref.mounted) return;
        if (kDebugMode) debugPrint('[PanoramaAR] State: $s');
        state = state.copyWith(trackingState: s);
      });

      await _tracker.registerImage(PanoramaReferenceImages.lisbon1755);
      if (!ref.mounted) return;

      _anchorSubscription = _tracker.imageAnchors.listen((anchor) {
        if (!ref.mounted) return;
        if (kDebugMode) {
          debugPrint('[PanoramaAR] Image detected: ${anchor.imageId}');
        }
        state = state.copyWith(
          currentAnchor: anchor,
          trackingState: ARTrackingState.tracking,
        );
      });

      await _sessionManager.start();
      if (!ref.mounted) return;

      // Start the offline frame provider (initial mode).
      await ref.read(offlineFrameProviderProvider).start();
      if (!ref.mounted) return;
      if (kDebugMode) debugPrint('[PanoramaAR] AR session started');
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('[PanoramaAR] Error initializing: $e\n$stackTrace');
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        trackingState: ARTrackingState.error,
        errorMessage: 'Failed to initialize AR: $e',
      );
    }
  }

  // ── Mode toggle ────────────────────────────────────────────────────────────

  /// Switch between offline (static image) and AR Live (camera) modes.
  ///
  /// Stops the current frame provider, starts the new one, and updates
  /// [PanoramaARState.isLiveMode] so [imageFrameProviderProvider] rebuilds.
  Future<void> setLiveMode(bool live) async {
    if (state.isLiveMode == live) return;
    if (kDebugMode) debugPrint('[PanoramaAR] setLiveMode($live)');

    // Stop the currently active provider.
    final current = live
        ? ref.read(offlineFrameProviderProvider)
        : ref.read(liveFrameProviderProvider);
    await current.stop();

    // Update state — this causes imageFrameProviderProvider to switch.
    state = state.copyWith(isLiveMode: live);
    if (!ref.mounted) return;

    // Log anchor state so live-mode marker bugs are immediately visible in logs.
    if (kDebugMode) {
      debugPrint(
        '[PanoramaAR] setLiveMode($live): '
        'currentAnchor=${state.currentAnchor != null ? state.currentAnchor!.imageId : "null"} '
        'trackingState=${state.trackingState.name}',
      );
    }

    // Start the newly active provider.
    final next = live
        ? ref.read(liveFrameProviderProvider)
        : ref.read(offlineFrameProviderProvider);
    try {
      await next.start();
    } catch (e) {
      if (kDebugMode) debugPrint('[PanoramaAR] Frame provider start error: $e');
      // Non-fatal: mode switch already applied. Provider may recover on next call.
    }
    if (!ref.mounted) return;

    if (kDebugMode) {
      debugPrint('[PanoramaAR] Mode switched: isLiveMode=$live');
    }
  }

  // ── POI actions ────────────────────────────────────────────────────────────

  void toggleMarkers() {
    final newValue = !state.showMarkers;
    if (kDebugMode) debugPrint('[PanoramaAR] Markers visible: $newValue');
    state = state.copyWith(showMarkers: newValue);
  }
}
