import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'viewport_state.dart';

/// Session-level [ViewportState] provider.
///
/// Two writers:
/// - **Offline mode:** [ViewportStateNotifier.updateFromMatrix] — called from
///   `panorama_ar_view.dart` whenever the [TransformationController] fires.
///   The view debounces to ≥16 ms intervals (one raster frame) to avoid
///   rebuilding the marker layer 60 times per second.
/// - **Live AR mode:** [ViewportStateNotifier.updateFromARPose] — Phase 1
///   stub that sets `mode = liveAR`; real distance-to-zoom math deferred to
///   Phase 3.
///
/// Readers: [POIVisibilityService], [TimelineSlider], future marker painters.
final viewportStateProvider =
    NotifierProvider<ViewportStateNotifier, ViewportState>(
      ViewportStateNotifier.new,
    );

/// Manages [ViewportState] transitions.
///
/// All state changes go through [copyWith] (Freezed) — no manual object
/// construction outside [ViewportState.initial].
class ViewportStateNotifier extends Notifier<ViewportState> {
  @override
  ViewportState build() => ViewportState.initial();

  // ── Mode ─────────────────────────────────────────────────────────────────

  /// Switch between offline and live-AR rendering modes.
  void setMode(ViewportMode mode) {
    if (state.mode == mode) return;
    state = state.copyWith(mode: mode);
  }

  // ── Offline: InteractiveViewer matrix ────────────────────────────────────

  /// Update viewport state from the [InteractiveViewer]'s [TransformationController].
  ///
  /// Called on every matrix change (listener on [TransformationController]).
  /// The caller is responsible for debouncing — this method applies the update
  /// unconditionally.  A 16 ms debounce guard in the view is sufficient to
  /// avoid redundant rebuilds at 60 fps.
  ///
  /// ## Coordinate mathematics
  ///
  /// The [InteractiveViewer] matrix maps content coordinates to viewport
  /// coordinates:
  ///
  ///   `viewport_pt = matrix * content_pt`
  ///
  /// Component layout (column-major Matrix4):
  /// ```
  ///   [  scale    0    0   tx  ]
  ///   [    0    scale  0   ty  ]
  ///   [    0      0    1    0  ]
  ///   [    0      0    0    1  ]
  /// ```
  /// - `matrix[0]` (= `matrix.storage[0]`) → uniform scale (=zoomLevel)
  /// - `matrix[12]` (= `matrix.storage[12]`) → X translation in viewport px
  /// - `matrix[13]` (= `matrix.storage[13]`) → Y translation in viewport px
  ///
  /// The visible top-left in content space is `-tx / scale`, and the visible
  /// size in content px is `viewportSize / scale`.  Dividing by [imageSize]
  /// normalises everything to 0–1 coords.
  ///
  /// Values are clamped to [0, 1] to prevent out-of-range normalised coords
  /// from over-panning.
  void updateFromMatrix(Matrix4 matrix, Size imageSize, Size viewportSize) {
    final scale = matrix.storage[0]; // uniform scale in col-major M4
    if (scale <= 0) return; // guard against degenerate matrices

    final tx = matrix.storage[12]; // viewport-space X translation
    final ty = matrix.storage[13]; // viewport-space Y translation

    // Visible rect in content (image) pixel space.
    final visibleLeft = (-tx / scale).clamp(0.0, imageSize.width);
    final visibleTop = (-ty / scale).clamp(0.0, imageSize.height);
    final visibleWidth = (viewportSize.width / scale).clamp(
      0.0,
      imageSize.width,
    );
    final visibleHeight = (viewportSize.height / scale).clamp(
      0.0,
      imageSize.height,
    );

    // Normalise to 0–1.
    final normLeft = visibleLeft / imageSize.width;
    final normTop = visibleTop / imageSize.height;
    final normRight = ((visibleLeft + visibleWidth) / imageSize.width).clamp(
      0.0,
      1.0,
    );
    final normBottom = ((visibleTop + visibleHeight) / imageSize.height).clamp(
      0.0,
      1.0,
    );

    final visibleRegion = Rect.fromLTRB(
      normLeft,
      normTop,
      normRight,
      normBottom,
    );

    state = state.copyWith(
      zoomLevel: scale,
      centerNormalized: visibleRegion.center,
      visibleRegionNormalized: visibleRegion,
      mode: ViewportMode.offline,
    );
  }

  // ── Live AR: camera pose ──────────────────────────────────────────────────

  /// Phase 1 stub — sets [ViewportMode.liveAR] and a fixed zoom level.
  ///
  /// Real distance-to-zoom conversion (using [estimatedDistance] and the
  /// panel's known physical width) is deferred to Phase 3 when 3D GLB models
  /// are introduced.  For Phase 1 and 2, a fixed `zoomLevel = 2.0` is
  /// sufficient for [LODTier.mid] enriched markers.
  ///
  /// [anchor] is accepted but unused in Phase 1; it will carry pose data in
  /// Phase 3 for computing the exact visible region from the camera transform.
  void updateFromARPose(Object anchor, double estimatedDistance) {
    state = state.copyWith(zoomLevel: 2.0, mode: ViewportMode.liveAR);
  }
}
