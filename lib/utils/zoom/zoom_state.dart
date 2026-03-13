import 'package:flutter/painting.dart';

// =============================================================================
// ZoomState — pure value object
// =============================================================================
//
// Holds the current zoom state of a [ZoomableView].  Entirely immutable;
// every mutation returns a new instance via [copyWith].
//
// Coordinate system
// -----------------
// • [scale] is relative to the initial "contain" fit (1.0 = fit to screen).
// • [focalPoint] is in *logical screen coordinates* (pixels from top-left of
//   the ZoomableView widget).  It represents the point around which the last
//   zoom gesture was centered.
//
// Level cycling (double-click / double-tap)
// -----------------------------------------
// [ZoomState.levels] defines the scale stops for the double-click cycle.
// The cycle always wraps: last level → back to level 0.
// Default stops: 1.0 (fit) → 2.0 (2× zoom) → 4.0 (4× zoom) → 1.0 …
//
// =============================================================================

/// Immutable snapshot of a [ZoomableView]'s zoom state.
class ZoomState {
  /// Current zoom scale, relative to the "contain" fit (1.0 = fit-to-screen).
  final double scale;

  /// Logical screen position (in the ZoomableView's local coordinate space)
  /// of the focal point for the last zoom gesture.  Defaults to the center.
  final Offset focalPoint;

  /// Minimum allowed scale (default 0.8 — slightly smaller than fit).
  final double minScale;

  /// Maximum allowed scale (default 5.0 — 5× the fit scale).
  final double maxScale;

  /// Ordered list of discrete scale stops for the double-click level cycle.
  ///
  /// The cycle is: levels[0] → levels[1] → … → levels[n-1] → levels[0] → …
  /// The first entry should match (or be close to) the initial "fit" scale.
  final List<double> levels;

  /// Index of the currently active level in [levels].
  ///
  /// -1 means the current [scale] is not at any named level (e.g. the user
  /// is mid-pinch).  The next double-click will advance to levels[0].
  final int currentLevelIndex;

  const ZoomState({
    this.scale = 1.0,
    this.focalPoint = Offset.zero,
    this.minScale = 0.8,
    this.maxScale = 5.0,
    this.levels = const [1.0, 2.0, 4.0],
    this.currentLevelIndex = 0,
  });

  // ---------------------------------------------------------------------------
  // Immutable copy helpers
  // ---------------------------------------------------------------------------

  ZoomState copyWith({
    double? scale,
    Offset? focalPoint,
    double? minScale,
    double? maxScale,
    List<double>? levels,
    int? currentLevelIndex,
  }) {
    return ZoomState(
      scale: scale ?? this.scale,
      focalPoint: focalPoint ?? this.focalPoint,
      minScale: minScale ?? this.minScale,
      maxScale: maxScale ?? this.maxScale,
      levels: levels ?? this.levels,
      currentLevelIndex: currentLevelIndex ?? this.currentLevelIndex,
    );
  }

  // ---------------------------------------------------------------------------
  // Derived helpers (pure functions — no side effects)
  // ---------------------------------------------------------------------------

  /// Clamps [value] to [[minScale], [maxScale]].
  double clampScale(double value) => value.clamp(minScale, maxScale);

  /// Returns the next level index in the cycle (wraps around).
  int get nextLevelIndex => (currentLevelIndex + 1) % levels.length;

  /// Scale for the next cycle stop.
  double get nextLevelScale => levels[nextLevelIndex];

  /// Whether the current [scale] is at a named level stop.
  bool get isAtNamedLevel => currentLevelIndex >= 0;

  // ---------------------------------------------------------------------------
  // Pure computation helpers (exposed @visibleForTesting via ZoomController)
  // ---------------------------------------------------------------------------

  /// Returns a [ZoomState] with scale incremented by [delta] (can be negative).
  ///
  /// [delta] > 0 → zoom in; [delta] < 0 → zoom out.
  /// The scale is clamped to [[minScale], [maxScale]].
  /// [currentLevelIndex] is reset to -1 because the user is no longer at a
  /// named level stop.
  ZoomState applyDelta({required double delta, required Offset focalPoint}) {
    final newScale = clampScale(scale + delta);
    return copyWith(
      scale: newScale,
      focalPoint: focalPoint,
      currentLevelIndex: -1,
    );
  }

  /// Returns a [ZoomState] snapped to the next level in the cycle.
  ///
  /// If the current scale differs from the expected level scale (e.g. after a
  /// pinch), the next advance always goes to levels[0] first (reset to fit).
  ZoomState advanceLevel({required Offset focalPoint}) {
    final nextIndex = (currentLevelIndex + 1) % levels.length;
    return copyWith(
      scale: levels[nextIndex],
      focalPoint: focalPoint,
      currentLevelIndex: nextIndex,
    );
  }

  /// Returns a [ZoomState] reset to the first level (fit-to-screen).
  ZoomState resetToFit() {
    return copyWith(
      scale: levels[0],
      focalPoint: Offset.zero,
      currentLevelIndex: 0,
    );
  }

  /// Returns a [ZoomState] that zooms to fit [contentRect] inside [containerSize].
  ///
  /// Computes the scale needed so [contentRect] fills the container, clamped
  /// to [[minScale], [maxScale]].  The focal point is set to the center of
  /// [contentRect].
  ZoomState fitRectangle({
    required Rect contentRect,
    required Size containerSize,
  }) {
    if (contentRect.isEmpty || containerSize.isEmpty) return this;

    final scaleX = containerSize.width / contentRect.width;
    final scaleY = containerSize.height / contentRect.height;
    // Use the smaller scale to ensure the whole rect is visible.
    final fitScale = clampScale(scaleX < scaleY ? scaleX : scaleY);

    return copyWith(
      scale: fitScale,
      focalPoint: contentRect.center,
      currentLevelIndex: -1,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZoomState &&
          other.scale == scale &&
          other.focalPoint == focalPoint &&
          other.minScale == minScale &&
          other.maxScale == maxScale &&
          other.currentLevelIndex == currentLevelIndex;

  @override
  int get hashCode =>
      Object.hash(scale, focalPoint, minScale, maxScale, currentLevelIndex);

  @override
  String toString() =>
      'ZoomState(scale: ${scale.toStringAsFixed(2)}, '
      'focal: $focalPoint, '
      'level: $currentLevelIndex/${levels.length - 1}, '
      'range: [$minScale, $maxScale])';
}
