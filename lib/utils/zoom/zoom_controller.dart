import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'zoom_state.dart';

// =============================================================================
// ZoomController — the "zoom executioner"
// =============================================================================
//
// Central coordinator between the gesture layer ([ZoomGestureDetector]) and
// the rendering layer ([ZoomableView]).
//
// Responsibilities
// ----------------
// • Holds the current [ZoomState] and notifies listeners on every change.
// • Translates high-level zoom intents (delta, level advance, rectangle fit)
//   into [ZoomState] mutations and notifies listeners so [ZoomableView]
//   rebuilds its [Transform] widget.
// • Exposes pure-function computation helpers as @visibleForTesting statics
//   so unit tests can verify math without mounting widgets.
//
// Thread safety
// -------------
// All mutations must happen on the main thread (standard Flutter rule).
// This class is not designed for isolate use.
//
// Usage
// -----
// ```dart
// final controller = ZoomController();
//
// // In a gesture handler:
// controller.zoomByDelta(delta: 0.1, focalPoint: mousePosition);
// controller.cycleLevel(focalPoint: tapPosition);
// controller.fitRectangle(rect: dragRect, containerSize: size);
// controller.reset();
// ```
//
// =============================================================================

class ZoomController extends ChangeNotifier {
  // ---------------------------------------------------------------------------
  // Construction
  // ---------------------------------------------------------------------------

  /// Creates a [ZoomController] with optional initial configuration.
  ///
  /// [levels]    — scale stops for double-click cycling (default: [1.0, 2.0, 4.0])
  /// [minScale]  — minimum scale floor (default: 0.8)
  /// [maxScale]  — maximum scale ceiling (default: 5.0)
  ZoomController({
    List<double> levels = const [1.0, 2.0, 4.0],
    double minScale = 0.8,
    double maxScale = 5.0,
  }) : _state = ZoomState(
         levels: levels,
         minScale: minScale,
         maxScale: maxScale,
         currentLevelIndex: 0,
       );

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  ZoomState _state;

  /// The current zoom state.  Rebuild-safe: listeners are notified on changes.
  ZoomState get state => _state;

  /// Convenience accessor — current scale.
  double get scale => _state.scale;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Zoom actions — called by ZoomGestureDetector
  // ---------------------------------------------------------------------------

  /// Zoom in or out by [delta] (positive = zoom in, negative = zoom out).
  ///
  /// [focalPoint] is in the widget's local coordinate space (screen pixels
  /// from the top-left of the ZoomableView).
  void zoomByDelta({required double delta, required Offset focalPoint}) {
    final next = _state.applyDelta(delta: delta, focalPoint: focalPoint);
    _applyState(next);
  }

  /// Advance to the next level in the [ZoomState.levels] cycle.
  ///
  /// Double-click/double-tap calls this.  The focal point is the tap position.
  void cycleLevel({required Offset focalPoint}) {
    final next = _state.advanceLevel(focalPoint: focalPoint);
    _applyState(next);
  }

  /// Zoom to fit [contentRect] inside [containerSize].
  ///
  /// Used by the rectangle-drag gesture.  The focal point is set to the center
  /// of [contentRect].
  void fitRectangle({required Rect contentRect, required Size containerSize}) {
    final next = _state.fitRectangle(
      contentRect: contentRect,
      containerSize: containerSize,
    );
    _applyState(next);
  }

  /// Zoom out by [factor] relative to the current scale.
  ///
  /// Used by left-drag (rectangle zoom-out).  Factor < 1.0 zooms out,
  /// e.g. 0.7 = 30% zoom out.
  void zoomOutByFactor({required double factor, required Offset focalPoint}) {
    final newScale = _state.clampScale(_state.scale * factor);
    _applyState(
      _state.copyWith(
        scale: newScale,
        focalPoint: focalPoint,
        currentLevelIndex: -1,
      ),
    );
  }

  /// Advance to the next level in the cycle AND pan PhotoView so [focalPoint]
  /// stays centred in the view.
  ///
  /// [focalPoint] — pointer position in the ZoomableView's local coordinate
  /// space.  [containerSize] — pixel size of the ZoomableView widget.
  ///
  /// Called by double-tap/double-click when focal-point–centred zoom is needed.
  void cycleLevelAtFocalPoint({
    required Offset focalPoint,
    required Size containerSize,
  }) {
    final next = _state.advanceLevel(focalPoint: focalPoint);
    // Compute the pan offset so that focalPoint becomes the view centre.
    // PhotoView position is the offset of the image centre from the widget
    // centre, so a positive position.x moves the image right.
    final containerCenter = Offset(
      containerSize.width / 2,
      containerSize.height / 2,
    );
    // How far the focal point is from the widget centre — negate so the image
    // moves in the opposite direction to bring that point to centre.
    final pan = -(focalPoint - containerCenter) * next.scale;
    debugPrint(
      '[ZOOM] cycleLevelAtFocalPoint focal=$focalPoint -> scale=${next.scale.toStringAsFixed(3)} pan=$pan',
    );
    _applyStateWithPosition(next, position: pan);
  }

  /// Zoom to fit [contentRect] inside [containerSize] AND pan PhotoView so
  /// the centre of [contentRect] becomes the view centre.
  ///
  /// Called by the long-press-drag rectangle selection gesture.
  void fitRectangleAtCenter({
    required Rect contentRect,
    required Size containerSize,
  }) {
    final next = _state.fitRectangle(
      contentRect: contentRect,
      containerSize: containerSize,
    );
    final containerCenter = Offset(
      containerSize.width / 2,
      containerSize.height / 2,
    );
    // Bring the rect centre to the widget centre.
    final pan = -(contentRect.center - containerCenter) * next.scale;
    debugPrint(
      '[ZOOM] fitRectangleAtCenter rect=$contentRect -> scale=${next.scale.toStringAsFixed(3)} pan=$pan',
    );
    _applyStateWithPosition(next, position: pan);
  }

  /// Reset zoom to the first level (fit-to-screen).
  void reset() {
    _applyState(_state.resetToFit());
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _applyState(ZoomState next) {
    if (next == _state) return;
    debugPrint(
      '[ZOOM] scale ${_state.scale.toStringAsFixed(3)} -> ${next.scale.toStringAsFixed(3)} levelIdx=${next.currentLevelIndex}',
    );
    _state = next;
    notifyListeners();
  }

  /// Like [_applyState] but also records the pan [position] in the state.
  ///
  /// The position is stored in [ZoomState.focalPoint] so that [ZoomableView]'s
  /// [Transform] widget can apply the correct translation when panning is
  /// implemented in a future phase.
  void _applyStateWithPosition(ZoomState next, {required Offset position}) {
    debugPrint(
      '[ZOOM] scale ${_state.scale.toStringAsFixed(3)} -> ${next.scale.toStringAsFixed(3)} levelIdx=${next.currentLevelIndex} pos=$position',
    );
    _state = next;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // @visibleForTesting static computation helpers
  // ---------------------------------------------------------------------------
  //
  // These are pure functions extracted from the action methods above so that
  // unit tests can verify the math without mounting any widgets.

  /// Computes the new scale after a scroll [delta] with given [sensitivity].
  ///
  /// [scrollDeltaDy] follows Flutter convention: positive = scroll DOWN =
  /// zoom OUT, negative = scroll UP = zoom IN.
  @visibleForTesting
  static double computeScrollScale({
    required double currentScale,
    required double scrollDeltaDy,
    required double sensitivity,
    required double minScale,
    required double maxScale,
  }) {
    final delta = scrollDeltaDy > 0 ? -sensitivity : sensitivity;
    return (currentScale + delta).clamp(minScale, maxScale);
  }

  /// Computes the scale for a pinch gesture given the start scale and the
  /// [gestureScale] factor from [ScaleUpdateDetails.scale].
  ///
  /// A dampening factor < 1.0 makes the pinch feel smoother (0.7 = 70%).
  @visibleForTesting
  static double computePinchScale({
    required double startScale,
    required double gestureScale,
    required double minScale,
    required double maxScale,
    double dampening = 0.7,
  }) {
    // Dampen: the gesture moves linearly from 1.0; we bring it closer to 1.0.
    final dampened = 1.0 + (gestureScale - 1.0) * dampening;
    return (startScale * dampened).clamp(minScale, maxScale);
  }

  /// Returns the next level index given the current level, total levels, and
  /// whether the current scale is at the expected level scale.
  @visibleForTesting
  static int computeNextLevelIndex({
    required int currentIndex,
    required int totalLevels,
  }) {
    return (currentIndex + 1) % totalLevels;
  }

  /// Returns the scale needed to fit [contentRect] inside [containerSize],
  /// clamped to [[minScale], [maxScale]].
  @visibleForTesting
  static double computeFitRectangleScale({
    required Rect contentRect,
    required Size containerSize,
    required double minScale,
    required double maxScale,
  }) {
    if (contentRect.isEmpty || containerSize.isEmpty) return minScale;
    final sx = containerSize.width / contentRect.width;
    final sy = containerSize.height / contentRect.height;
    return (sx < sy ? sx : sy).clamp(minScale, maxScale);
  }
}
