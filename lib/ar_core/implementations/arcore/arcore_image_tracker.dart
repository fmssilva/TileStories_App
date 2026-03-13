import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart' show Offset;
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

// ── plugin imports ─────────────────────────────────────────────────────────────
// (No prefixed import needed — onImageDetected is assigned by type inference.)
// ── own abstractions / models ─────────────────────────────────────────────────
import '../../abstractions/ar_image_tracker.dart';
import '../../models/ar_anchor.dart';
import '../../models/ar_reference_image.dart';
import '../../models/ar_transform.dart';
import '../../utils/anchor_stabilizer.dart';
import 'arcore_session_manager.dart';

/// Real ARCore/ARKit image tracker powered by ar_flutter_plugin_plus.
///
/// ## How it works
/// 1. Caller registers one or more [ARReferenceImage]s via [registerImage].
/// 2. On the first detection of an image the plugin fires the
///    `onImageDetected` callback on [ARCoreSessionManager].
/// 3. This class bridges that callback into [imageAnchors] (first detection)
///    and [anchorUpdates] (continuous updates) streams.
/// 4. Raw Matrix4 transforms are smoothed by an [AnchorStabilizer] before
///    emission to reduce jitter.
///
/// ## Threading
/// All plugin callbacks arrive on the main isolate — no locking needed.
class ARCoreImageTracker implements ARImageTracker {
  final ARCoreSessionManager _sessionManager;

  // ── streams ───────────────────────────────────────────────────────────────
  final StreamController<ARAnchor> _imageAnchorsController =
      StreamController<ARAnchor>.broadcast();
  final StreamController<ARAnchor> _anchorUpdatesController =
      StreamController<ARAnchor>.broadcast();

  // ── bookkeeping ───────────────────────────────────────────────────────────
  final Map<String, ARReferenceImage> _registeredImages = {};
  final Map<String, ARAnchor> _activeAnchors = {};

  /// One stabilizer per tracked image so each image's position is smoothed
  /// independently.
  final Map<String, AnchorStabilizer> _stabilizers = {};

  bool _callbackRegistered = false;

  /// Pending registration future — ensures concurrent [registerImage] calls
  /// all await the same [_ensureCallbackRegistered] operation.
  Future<void>? _callbackRegistrationFuture;

  ARCoreImageTracker(this._sessionManager);

  // ── ARImageTracker contract ───────────────────────────────────────────────

  @override
  Future<void> registerImage(ARReferenceImage image) async {
    _registeredImages[image.id] = image;

    // Tell the session manager about this asset path so start() can pass it
    // to the plugin's onInitialize(trackingImagePaths: ...).
    _sessionManager.addTrackingImagePath(image.assetPath);

    // Ensure the callback is wired once the ARView surface is ready.
    // Use _callbackRegistrationFuture to serialise concurrent calls: if two
    // registerImage() calls race, both await the same future instead of both
    // entering _ensureCallbackRegistered().
    if (!_callbackRegistered) {
      _callbackRegistrationFuture ??= _ensureCallbackRegistered();
      await _callbackRegistrationFuture;
    }

    if (kDebugMode) {
      debugPrint(
        '[ARCoreTracker] Registered image: ${image.name} '
        '(physicalWidth=${image.physicalWidth}m)',
      );
    }
  }

  @override
  Future<void> unregisterImage(String imageId) async {
    _registeredImages.remove(imageId);
    _activeAnchors.remove(imageId);
    _stabilizers.remove(imageId);
    if (kDebugMode) debugPrint('[ARCoreTracker] Unregistered image: $imageId');
  }

  @override
  Future<void> clearImages() async {
    _registeredImages.clear();
    _activeAnchors.clear();
    _stabilizers.clear();
    if (kDebugMode) debugPrint('[ARCoreTracker] Cleared all images');
  }

  @override
  Stream<ARAnchor> get imageAnchors => _imageAnchorsController.stream;

  @override
  Stream<ARAnchor> get anchorUpdates => _anchorUpdatesController.stream;

  @override
  List<ARAnchor> get activeAnchors => List.unmodifiable(_activeAnchors.values);

  /// Releases stream controllers. Call when the AR session is fully torn down.
  Future<void> dispose() async {
    await _imageAnchorsController.close();
    await _anchorUpdatesController.close();
    if (kDebugMode) debugPrint('[ARCoreTracker] Disposed');
  }

  // ── Internal ──────────────────────────────────────────────────────────────

  /// Waits for the native ARView surface to be ready, then wires the
  /// [onImageDetected] callback on the plugin's session manager.
  ///
  /// This is idempotent — subsequent calls are no-ops.
  Future<void> _ensureCallbackRegistered() async {
    await _sessionManager.viewReady;

    final session = _sessionManager.pluginSessionManager;
    if (session == null) {
      if (kDebugMode) {
        debugPrint(
          '[ARCoreTracker] WARNING: plugin session still null after viewReady',
        );
      }
      return;
    }

    session.onImageDetected = _onImageDetected;
    _callbackRegistered = true;
    if (kDebugMode) {
      debugPrint('[ARCoreTracker] onImageDetected callback registered');
    }
  }

  /// Plugin callback: fires on initial detection AND on every subsequent
  /// update frame (when [continuousImageTracking] is true).
  ///
  /// Signature matches [ARImageDetectionResultHandler]:
  ///   `void Function(String imageName, Matrix4 transformation)`
  void _onImageDetected(String imageName, Matrix4 transformation) {
    if (kDebugMode) {
      debugPrint('[ARCoreTracker] Image detected: $imageName');
    }

    // Look up the registered image by name (the plugin uses the file basename
    // as the image name, matching what we pass in trackingImagePaths).
    final ARReferenceImage? refImage = _findByName(imageName);
    if (refImage == null) {
      if (kDebugMode) {
        debugPrint(
          '[ARCoreTracker] Received detection for unknown image "$imageName" — ignoring',
        );
      }
      return;
    }

    // Smooth the transform
    final AnchorStabilizer stabilizer = _stabilizers.putIfAbsent(
      refImage.id,
      () => AnchorStabilizer(),
    );
    final Matrix4 smoothed = stabilizer.smooth(transformation);

    // Build ARTransform from the smoothed Matrix4
    final Vector3 translation = smoothed.getTranslation();
    final ARTransform transform = ARTransform(
      matrix: smoothed,
      position: Offset(translation.x, translation.y),
    );

    final bool isFirstDetection = !_activeAnchors.containsKey(refImage.id);

    final ARAnchor anchor = ARAnchor(
      id: '${refImage.id}_anchor',
      imageId: refImage.id,
      transform: transform,
      confidence: 1.0,
      lastUpdate: DateTime.now(),
    );

    _activeAnchors[refImage.id] = anchor;

    if (isFirstDetection) {
      if (kDebugMode) {
        debugPrint('[ARCoreTracker] First detection: ${refImage.name}');
      }
      _imageAnchorsController.add(anchor);
    } else {
      _anchorUpdatesController.add(anchor);
    }
  }

  /// Finds a registered [ARReferenceImage] whose asset path basename matches
  /// [imageName] (the string the plugin provides in the callback).
  ///
  /// The plugin passes the filename without directory — e.g. for an asset path
  /// `assets/images/panorama_mosaic.jpg` it emits `panorama_mosaic.jpg`.
  ARReferenceImage? _findByName(String imageName) {
    for (final img in _registeredImages.values) {
      // Match by ID first (exact)
      if (img.id == imageName) return img;

      // Match by asset basename
      final String basename = img.assetPath.split('/').last;
      if (basename == imageName) return img;

      // Match by display name
      if (img.name == imageName) return img;
    }
    return null;
  }
}
