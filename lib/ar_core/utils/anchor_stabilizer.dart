import 'package:vector_math/vector_math_64.dart';

/// Exponential Moving Average (EMA) smoothing filter for AR anchor transforms.
///
/// ARCore image tracking positions can jitter slightly on each frame.
/// This stabilizer averages the translation component of incoming [Matrix4]
/// transforms to reduce that noise, keeping rendered overlays steady.
///
/// Usage:
/// ```dart
/// final stabilizer = AnchorStabilizer(alpha: 0.3);
/// final smoothed = stabilizer.smooth(rawMatrix);
/// ```
///
/// [alpha] is the smoothing factor:
///   - `0.0` → anchor never moves (fully frozen to first sample)
///   - `1.0` → no smoothing (passthrough)
///   - `0.2–0.4` → good default for image-tracking overlays
class AnchorStabilizer {
  /// EMA smoothing factor. Typical range: 0.2 – 0.4.
  final double alpha;

  Matrix4? _smoothed;

  AnchorStabilizer({this.alpha = 0.3})
    : assert(alpha >= 0.0 && alpha <= 1.0, 'alpha must be in range [0.0, 1.0]');

  /// Returns a smoothed copy of [incoming].
  ///
  /// On the first call the input is returned unchanged (cold-start).
  /// Subsequent calls apply the EMA filter to the translation component.
  /// Rotation and scale are taken directly from [incoming] (jitter there
  /// is usually imperceptible).
  Matrix4 smooth(Matrix4 incoming) {
    if (_smoothed == null) {
      _smoothed = incoming.clone();
      return _smoothed!;
    }

    final Vector3 t = incoming.getTranslation();
    final Vector3 s = _smoothed!.getTranslation();

    final double sx = s.x + alpha * (t.x - s.x);
    final double sy = s.y + alpha * (t.y - s.y);
    final double sz = s.z + alpha * (t.z - s.z);

    // Start from the incoming matrix (keeps latest rotation/scale) then
    // overwrite the translation with our smoothed value.
    final Matrix4 result = incoming.clone()..setTranslationRaw(sx, sy, sz);

    _smoothed = result.clone();
    return result;
  }

  /// Resets the smoothing history.
  ///
  /// Call this when the tracked image is lost and later re-detected so the
  /// filter does not carry stale state across separate tracking sessions.
  void reset() => _smoothed = null;
}
