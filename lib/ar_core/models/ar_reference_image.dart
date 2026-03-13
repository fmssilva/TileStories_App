import 'package:freezed_annotation/freezed_annotation.dart';

part 'ar_reference_image.freezed.dart';

/// Represents a reference image for AR tracking
///
/// Contains metadata about an image that AR system will recognize and track.
@freezed
sealed class ARReferenceImage with _$ARReferenceImage {
  const factory ARReferenceImage({
    /// Unique identifier for this reference image
    required String id,

    /// Display name for the image
    required String name,

    /// Path to the image asset
    required String assetPath,

    /// Physical width of the image in meters
    /// Used to calculate scale and distance
    required double physicalWidth,

    /// Optional description
    String? description,
  }) = _ARReferenceImage;
}
