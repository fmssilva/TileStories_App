import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ar_transform.freezed.dart';

/// Represents a 3D transformation in AR space
///
/// Encapsulates position, rotation, and scale information
/// using Flutter's Matrix4 for transformations.
@freezed
sealed class ARTransform with _$ARTransform {
  const factory ARTransform({
    /// Transformation matrix combining translation, rotation, and scale
    required Matrix4 matrix,

    /// Position in 3D space (x, y, z)
    required Offset position,

    /// Rotation in degrees around each axis
    @Default(Offset.zero) Offset rotation,

    /// Scale factor (1.0 = normal size)
    @Default(1.0) double scale,
  }) = _ARTransform;

  /// Creates an identity transform (no transformation)
  factory ARTransform.identity() =>
      ARTransform(matrix: Matrix4.identity(), position: Offset.zero);

  /// Creates a transform from just a position
  factory ARTransform.fromPosition(Offset position) =>
      ARTransform(matrix: Matrix4.identity(), position: position);
}
