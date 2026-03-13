import 'package:freezed_annotation/freezed_annotation.dart';
import 'ar_transform.dart';

part 'ar_anchor.freezed.dart';

/// Represents a tracked position in AR space
///
/// An anchor is a fixed point in the real world that AR system tracks.
/// For image tracking, the anchor represents the detected reference image's
/// position and orientation in 3D space.
@freezed
sealed class ARAnchor with _$ARAnchor {
  const factory ARAnchor({
    /// Unique identifier for this anchor
    required String id,

    /// The ID of the reference image this anchor is tracking
    required String imageId,

    /// Transform representing the anchor's position and rotation
    required ARTransform transform,

    /// Confidence level of tracking (0.0 - 1.0)
    /// 1.0 = perfect tracking, 0.0 = lost tracking
    @Default(1.0) double confidence,

    /// Timestamp of last update
    required DateTime lastUpdate,
  }) = _ARAnchor;
}
