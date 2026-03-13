import 'dart:typed_data';
import 'package:flutter/material.dart';

/// A single frame delivered by an [ImageFrameProvider].
///
/// Carries the raw pixel data (if available) and the region of the reference
/// image that is currently visible -- this is what the AR feature-matching
/// pipeline consumes, regardless of whether the source is a static image or
/// the live camera.
///
/// **Offline mode (StaticImageFrameProvider)**
///   [bytes] is null (no raw capture needed).
///   [visibleRegion] is the viewport crop computed from the
///   InteractiveViewer's TransformationController matrix.
///
/// **Live mode (CameraFrameProvider -- Phase C)**
///   [bytes] contains the camera frame data (BGRA / JPEG).
///   [visibleRegion] is `Rect.fromLTWH(0, 0, 1, 1)` (full frame).
@immutable
class ImageFrame {
  /// Raw pixel bytes from the source (BGRA or JPEG).
  ///
  /// `null` in offline/static-image mode where no raw capture is needed.
  final Uint8List? bytes;

  /// The region of the reference image that is currently visible,
  /// expressed in normalized coordinates where:
  ///   (0, 0) = top-left of the full reference image
  ///   (1, 1) = bottom-right of the full reference image
  ///
  /// Camera mode: always `Rect.fromLTWH(0, 0, 1, 1)` (full frame).
  /// Offline mode: the viewport crop (sub-rect) from the pan/zoom state.
  final Rect visibleRegion;

  /// When this frame was captured / generated.
  final DateTime timestamp;

  /// Physical size hint in metres -- used by feature matching for scale.
  ///
  /// Injected from the domain layer (e.g. `ARReferenceImage.physicalWidth`).
  /// `null` means no scale hint is available.
  final Size? physicalSizeHint;

  const ImageFrame({
    this.bytes,
    required this.visibleRegion,
    required this.timestamp,
    this.physicalSizeHint,
  });

  @override
  String toString() =>
      'ImageFrame(visibleRegion: $visibleRegion, '
      'hasBytes: ${bytes != null}, '
      'timestamp: $timestamp)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageFrame &&
          runtimeType == other.runtimeType &&
          visibleRegion == other.visibleRegion &&
          timestamp == other.timestamp &&
          physicalSizeHint == other.physicalSizeHint;

  @override
  int get hashCode => Object.hash(visibleRegion, timestamp, physicalSizeHint);
}
