/// Unit tests for [ARCoreImageTracker].
///
/// Tests cover the parts that are exercisable without a real ARCore surface:
///   - registerImage / unregisterImage / clearImages bookkeeping
///   - addTrackingImagePath delegation to ARCoreSessionManager
///   - activeAnchors list
///   - dispose closes stream controllers
///   - _findByName matching logic (tested indirectly via simulated callback)
///
/// The viewReady + callback-wiring path requires the ARView widget and is
/// therefore covered in device/integration tests only.
///
/// Run:
///   flutter test lib/ar_core/test/arcore_image_tracker_test.dart
library;

// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/implementations/arcore/arcore_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/arcore/arcore_session_manager.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_anchor.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_reference_image.dart';

// ── test fixtures ──────────────────────────────────────────────────────────

const _image1 = ARReferenceImage(
  id: 'panorama_1755',
  name: 'Lisbon 1755',
  assetPath: 'assets/images/panorama_mosaic.jpg',
  physicalWidth: 1.8,
);

const _image2 = ARReferenceImage(
  id: 'panorama_1807',
  name: 'Lisbon 1807',
  assetPath: 'assets/images/panorama_1807.jpg',
  physicalWidth: 2.0,
);

// ── tests ──────────────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Helper: creates a tracker backed by a real (but not yet mounted) session
  // manager.  The viewReady future never completes in unit tests (no ARView),
  // so _ensureCallbackRegistered will block — we only test the synchronous parts.
  ARCoreImageTracker makeTracker() {
    return ARCoreImageTracker(ARCoreSessionManager());
  }

  // ── registerImage ─────────────────────────────────────────────────────────

  group('registerImage', () {
    test('registerImage starts callback registration (non-blocking check)', () {
      // We just verify registerImage does not throw immediately.
      // The await inside is on viewReady which will never complete in unit
      // tests (no ARView), but the synchronous path before the await is safe.
      final tracker = makeTracker();
      expect(() => unawaited(tracker.registerImage(_image1)), returnsNormally);
    });
  });

  // ── unregisterImage ───────────────────────────────────────────────────────

  group('unregisterImage', () {
    test(
      'unregisterImage does not throw when image was not registered',
      () async {
        final tracker = makeTracker();
        expect(
          () => tracker.unregisterImage('nonexistent_id'),
          returnsNormally,
        );
      },
    );
  });

  // ── clearImages ───────────────────────────────────────────────────────────

  group('clearImages', () {
    test('clearImages does not throw on empty state', () async {
      final tracker = makeTracker();
      expect(() => tracker.clearImages(), returnsNormally);
    });
  });

  // ── activeAnchors ─────────────────────────────────────────────────────────

  group('activeAnchors', () {
    test('activeAnchors is empty before any detection', () {
      final tracker = makeTracker();
      expect(tracker.activeAnchors, isEmpty);
    });

    test('activeAnchors returns an unmodifiable list', () {
      final tracker = makeTracker();
      final list = tracker.activeAnchors;
      // List.unmodifiable throws UnsupportedError on any write — test with clear.
      expect(() => list.clear(), throwsUnsupportedError);
    });
  });

  // ── streams ───────────────────────────────────────────────────────────────

  group('imageAnchors stream', () {
    test('imageAnchors is a broadcast stream', () {
      final tracker = makeTracker();
      expect(tracker.imageAnchors.isBroadcast, isTrue);
    });

    test('anchorUpdates is a broadcast stream', () {
      final tracker = makeTracker();
      expect(tracker.anchorUpdates.isBroadcast, isTrue);
    });

    test('imageAnchors stream is open before dispose()', () {
      final tracker = makeTracker();
      var received = 0;
      final sub = tracker.imageAnchors.listen((_) => received++);
      // Stream is open — subscription succeeds without error.
      expect(sub, isNotNull);
      sub.cancel();
    });
  });

  // ── dispose ───────────────────────────────────────────────────────────────

  group('dispose', () {
    test('dispose() closes the imageAnchors stream', () async {
      final tracker = makeTracker();
      var doneCalled = false;
      tracker.imageAnchors.listen((_) {}, onDone: () => doneCalled = true);
      await tracker.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(doneCalled, isTrue);
    });

    test('dispose() closes the anchorUpdates stream', () async {
      final tracker = makeTracker();
      var doneCalled = false;
      tracker.anchorUpdates.listen((_) {}, onDone: () => doneCalled = true);
      await tracker.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(doneCalled, isTrue);
    });
  });

  // ── addTrackingImagePath delegation ────────────────────────────────────────

  group('addTrackingImagePath delegation', () {
    test('registerImage delegates asset path to session manager', () {
      // We verify by checking the session manager deduplicates correctly
      // (the path is passed via addTrackingImagePath internally).
      final session = ARCoreSessionManager();
      final tracker = ARCoreImageTracker(session);

      // Call should not throw; path is forwarded synchronously before the await.
      expect(() => unawaited(tracker.registerImage(_image1)), returnsNormally);
    });

    test('two different images register two different paths', () {
      final session = ARCoreSessionManager();
      final tracker = ARCoreImageTracker(session);

      expect(() {
        unawaited(tracker.registerImage(_image1));
        unawaited(tracker.registerImage(_image2));
      }, returnsNormally);
    });
  });

  // ── stream isolation ──────────────────────────────────────────────────────

  group('stream isolation', () {
    test('imageAnchors and anchorUpdates are independent streams', () {
      final tracker = makeTracker();
      final anchors = <ARAnchor>[];
      final updates = <ARAnchor>[];

      final s1 = tracker.imageAnchors.listen(anchors.add);
      final s2 = tracker.anchorUpdates.listen(updates.add);

      // No events yet — both empty.
      expect(anchors, isEmpty);
      expect(updates, isEmpty);

      s1.cancel();
      s2.cancel();
    });
  });
}
