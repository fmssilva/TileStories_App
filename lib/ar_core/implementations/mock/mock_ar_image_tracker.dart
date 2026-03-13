import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import '../../abstractions/ar_image_tracker.dart';
import '../../models/ar_anchor.dart';
import '../../models/ar_reference_image.dart';
import '../../models/ar_transform.dart';

/// Mock AR image tracker for testing without real AR
///
/// Simulates image detection and tracking.
/// Useful for:
/// - Testing AR logic without a physical device
/// - UI development
/// - Automated testing
class MockARImageTracker implements ARImageTracker {
  /// Creates a [MockARImageTracker].
  ///
  /// [anchorDelay] controls how long after [registerImage] is called the mock
  /// simulates a successful image detection.
  ///
  /// - Pass [Duration.zero] (default) in automated tests so no timers stay
  ///   pending after the test ends.
  /// - Pass `Duration(seconds: 2)` from [arImageTrackerProvider] so the
  ///   browser/manual test workflow can observe the "no markers before anchor"
  ///   state (STEP 16 in [test_tasks_floating.dart]).
  ///
  /// [autoDetect] controls whether [registerImage] automatically fires a
  /// synthetic detection event after [anchorDelay].
  ///
  /// - `true` (default): keeps the existing offline-test behaviour — the mock
  ///   always "finds" the image and emits an anchor, so offline tests reach
  ///   the `tracking` state without any real camera.
  /// - `false`: [registerImage] records the image but does **not** fire any
  ///   anchor event.  Use this in live-camera tests so that fake anchor events
  ///   never set [PanoramaARState.currentAnchor], preventing mock POI markers
  ///   from appearing in the AR Live view.  Detection can still be triggered
  ///   explicitly by calling [simulateDetection].
  MockARImageTracker({
    this.anchorDelay = Duration.zero,
    this.autoDetect = true,
  });

  /// How long to wait before simulating image detection.
  final Duration anchorDelay;

  /// Whether [registerImage] fires an automatic synthetic detection event.
  ///
  /// Set to `false` in live-camera tests to prevent fake [ARAnchor] events
  /// from polluting the state and causing mock markers to appear in live mode.
  final bool autoDetect;

  final StreamController<ARAnchor> _imageAnchorsController =
      StreamController<ARAnchor>.broadcast();
  final StreamController<ARAnchor> _anchorUpdatesController =
      StreamController<ARAnchor>.broadcast();

  final Map<String, ARReferenceImage> _registeredImages = {};
  final List<ARAnchor> _activeAnchors = [];
  final List<Timer> _trackingTimers = [];

  @override
  Future<void> registerImage(ARReferenceImage image) async {
    if (kDebugMode) {
      debugPrint('[MockAR] Registering image: ${image.name} (${image.id})');
    }
    _registeredImages[image.id] = image;

    if (!autoDetect) {
      // Live-camera tests: do not fire a synthetic anchor event.
      // currentAnchor stays null → "Searching…" overlay shows → no mock
      // markers appear in the AR Live view.
      if (kDebugMode) {
        debugPrint('[MockAR] autoDetect=false — skipping synthetic detection');
      }
      return;
    }

    // Simulate detection after anchorDelay so the UI can show the
    // "no anchor yet → no markers" state before the mock fires.
    // Stored in _trackingTimers so clearImages() / dispose() can cancel it
    // before the Flutter test framework complains about pending timers.
    final detectionTimer = Timer(anchorDelay, () {
      _simulateImageDetection(image);
    });
    _trackingTimers.add(detectionTimer);
  }

  @override
  Future<void> unregisterImage(String imageId) async {
    if (kDebugMode) debugPrint('[MockAR] Unregistering image: $imageId');
    _registeredImages.remove(imageId);
    _activeAnchors.removeWhere((anchor) => anchor.imageId == imageId);
  }

  @override
  Future<void> clearImages() async {
    if (kDebugMode) debugPrint('[MockAR] Clearing all images');
    _registeredImages.clear();
    _activeAnchors.clear();
    for (final t in _trackingTimers) {
      t.cancel();
    }
    _trackingTimers.clear();
  }

  @override
  Stream<ARAnchor> get imageAnchors => _imageAnchorsController.stream;

  @override
  Stream<ARAnchor> get anchorUpdates => _anchorUpdatesController.stream;

  @override
  List<ARAnchor> get activeAnchors => List.unmodifiable(_activeAnchors);

  /// Simulate image detection (for testing)
  void _simulateImageDetection(ARReferenceImage image) {
    if (!_registeredImages.containsKey(image.id)) return;

    if (kDebugMode) debugPrint('[MockAR] Image detected: ${image.name}');

    final anchor = ARAnchor(
      id: 'anchor_${image.id}_${DateTime.now().millisecondsSinceEpoch}',
      imageId: image.id,
      transform: ARTransform.fromPosition(Offset.zero),
      confidence: 1.0,
      lastUpdate: DateTime.now(),
    );

    _activeAnchors.add(anchor);
    _imageAnchorsController.add(anchor);

    // Simulate periodic updates (tracking)
    _simulateTracking(anchor);
  }

  /// Simulate continuous tracking updates
  void _simulateTracking(ARAnchor anchor) {
    final timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!_activeAnchors.any((a) => a.id == anchor.id)) {
        t.cancel();
        _trackingTimers.remove(t);
        return;
      }

      // Simulate slight position changes (tracking jitter)
      final updatedAnchor = anchor.copyWith(
        lastUpdate: DateTime.now(),
        confidence: 0.95 + (DateTime.now().millisecond % 10) * 0.005,
      );

      _anchorUpdatesController.add(updatedAnchor);
    });
    _trackingTimers.add(timer);
  }

  /// Manually trigger image detection (for testing)
  void simulateDetection(String imageId) {
    final image = _registeredImages[imageId];
    if (image != null) {
      _simulateImageDetection(image);
    }
  }

  /// Stop tracking an anchor (simulate tracking loss)
  void simulateTrackingLoss(String anchorId) {
    _activeAnchors.removeWhere((anchor) => anchor.id == anchorId);
    if (kDebugMode) debugPrint('[MockAR] Tracking lost for anchor: $anchorId');
  }

  /// Dispose and clean up
  Future<void> dispose() async {
    for (final t in _trackingTimers) {
      t.cancel();
    }
    _trackingTimers.clear();
    await _imageAnchorsController.close();
    await _anchorUpdatesController.close();
    _registeredImages.clear();
    _activeAnchors.clear();
  }
}
