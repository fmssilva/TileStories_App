import '../models/ar_anchor.dart';
import '../models/ar_reference_image.dart';

/// Abstract AR image tracker
///
/// Manages detection and tracking of reference images in the AR camera view.
/// Implementations use platform-specific image recognition
/// (ARCore Augmented Images, ARKit Image Tracking, etc.).
abstract class ARImageTracker {
  /// Register a reference image for tracking
  ///
  /// The AR system will search for this image in the camera feed.
  /// Multiple images can be registered, up to the limit specified
  /// in ARSessionConfig.maxTrackedImages.
  ///
  /// Throws [ARException] if image cannot be registered.
  Future<void> registerImage(ARReferenceImage image);

  /// Unregister a reference image
  ///
  /// Stops tracking the specified image.
  Future<void> unregisterImage(String imageId);

  /// Unregister all reference images
  Future<void> clearImages();

  /// Stream of newly detected image anchors
  ///
  /// Emits when a registered image is first detected in the camera feed.
  /// Each detection creates a new anchor with a unique ID.
  Stream<ARAnchor> get imageAnchors;

  /// Stream of anchor position/rotation updates
  ///
  /// Emits continuously while an image is tracked, providing
  /// updated position and rotation data as the camera or image moves.
  Stream<ARAnchor> get anchorUpdates;

  /// Get list of currently tracked anchors
  List<ARAnchor> get activeAnchors;
}
