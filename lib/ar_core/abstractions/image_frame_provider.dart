import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/image_frame.dart';

/// Contract for anything that delivers image frames to the AR pipeline.
///
/// Two concrete implementations are planned:
///
///   **StaticImageFrameProvider** (offline mode)
///   Wraps an [InteractiveViewer] around a full static image.
///   The user pans/zooms to frame the target region.
///   Computes [ImageFrame.visibleRegion] from the [TransformationController].
///
///   **CameraFrameProvider** (live mode -- Phase C)
///   Streams frames from the device camera.
///   [ImageFrame.visibleRegion] is always `Rect.fromLTWH(0, 0, 1, 1)`.
///
/// The feature-matching pipeline and the POI overlay logic depend ONLY on
/// this interface -- they are completely unaware of which source is active.
///
/// ## Lifecycle
/// ```
/// provider.start()              // begin delivering frames
/// provider.frames               // subscribe to the frame stream
/// provider.buildViewerWidget()  // render the background widget
/// provider.stop()               // pause frame delivery
/// provider.dispose()            // release all resources
/// ```
abstract class ImageFrameProvider {
  /// Stream of frames ready for AR feature matching.
  ///
  /// Each emission represents the current view state:
  /// - offline: a new frame whenever the pan/zoom transform changes
  /// - camera: a new frame for each camera image buffer received
  Stream<ImageFrame> get frames;

  /// Builds the full-screen background widget for the AR scene.
  ///
  /// - [StaticImageFrameProvider] returns an [InteractiveViewer] with the
  ///   panorama image.
  /// - [CameraFrameProvider] returns a `CameraPreview` widget.
  ///
  /// The returned widget is display-only; all interaction is handled
  /// internally by the provider's [TransformationController] or camera SDK.
  Widget buildViewerWidget(BuildContext context, WidgetRef ref);

  /// Whether this provider is currently delivering frames.
  bool get isActive;

  /// Start delivering frames via [frames].
  ///
  /// For [StaticImageFrameProvider]: begins listening to controller changes.
  /// For [CameraFrameProvider]: starts the camera capture session.
  Future<void> start();

  /// Stop delivering frames.
  ///
  /// The provider can be restarted with [start]. Resources are NOT released
  /// (use [dispose] for that).
  Future<void> stop();

  /// Release all resources held by this provider.
  ///
  /// After calling [dispose], the provider must not be used again.
  void dispose();
}
