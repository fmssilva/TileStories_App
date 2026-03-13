import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ar_renderable.freezed.dart';

/// Base class for anything that can be rendered in AR
///
/// Uses Freezed union types to handle different renderable types
/// in a type-safe manner.
@freezed
sealed class ARRenderable with _$ARRenderable {
  /// A 2D marker renderable (like POI markers)
  ///
  /// [id]: Unique identifier (matches domain object ID, e.g., POI.id)
  /// [imageCoordinate]: Position on reference image (0.0-1.0 normalized)
  /// [builder]: Function that builds the Flutter widget to display
  /// [screenPosition]: Calculated screen position (set by renderer)
  const factory ARRenderable.marker({
    required String id,
    required Offset imageCoordinate,
    required Widget Function(BuildContext) builder,
    Offset? screenPosition,
  }) = ARMarkerRenderable;

  /// A 3D model renderable (future implementation)
  ///
  /// [id]: Unique identifier
  /// [imageCoordinate]: Position on reference image (0.0-1.0 normalized)
  /// [modelPath]: Path to 3D model file (.glb, .gltf)
  /// [scale]: Scale factor for the model
  const factory ARRenderable.model3D({
    required String id,
    required Offset imageCoordinate,
    required String modelPath,
    @Default(1.0) double scale,
  }) = ARModelRenderable;
}
