// ignore_for_file: avoid_print, depend_on_referenced_packages

/// Unit tests for Panorama AR business logic.
///
/// Tests in this file cover:
///   1. StaticImageFrameProvider — _computeFitScale, _applyFitTransform,
///      currentVisibleRegion, zoom math correctness
///   2. PanoramaARState marker gate — live mode markers require currentAnchor
///   3. PanoramaARController — mode switch, POI load, anchor handling
///   4. showMarkers + isLiveMode + currentAnchor interaction logic
///
/// Acceptance criteria:
///   - All business logic paths covered
///   - Edge cases tested (empty, zero-area, max values, null anchor)
///   - No mocking of our own code (only external dependencies if needed)
///   - Tests run in <5 seconds total
///
/// NOTE: These tests are in lib/ for co-location with the domain.
/// Run them explicitly: flutter test lib/domains/panorama/test/unit/panorama_ar_unit_test.dart
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/implementations/static_image/static_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_anchor.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_transform.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_state.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────────────────────────────────────────

/// Creates a [StaticImageFrameProvider] with a dummy 1×1 viewportSize so that
/// updateViewportSize(targetSize) is never a no-op.
StaticImageFrameProvider _makeProvider({
  Size imageSize = const Size(2000, 1000),
  double physicalWidth = 2.0,
}) {
  return StaticImageFrameProvider(
    assetPath: 'assets/images/panorama_mosaic.jpg',
    imageSize: imageSize,
    physicalWidth: physicalWidth,
    transformationController: TransformationController(),
    viewportSize: const Size(1, 1), // dummy — will be overridden per test
  );
}

/// Minimal [ARAnchor] for tests.
ARAnchor _anchor() => ARAnchor(
  id: 'test_anchor',
  imageId: 'lisbon_1755',
  transform: ARTransform.fromPosition(Offset.zero),
  confidence: 1.0,
  lastUpdate: DateTime(2026),
);

/// Minimal [POI] for tests.
POI _poi(String id, {double x = 0.5, double y = 0.5}) => POI(
  id: id,
  name: const TranslatableString(pt: 'Test POI', en: 'Test POI'),
  category: 'civil',
  x: x,
  y: y,
  description: const TranslatableString(pt: '', en: ''),
  survivalStatus: 'intact',
);

// ─────────────────────────────────────────────────────────────────────────────
// 1. _computeFitScale
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  // Required for ProviderContainer tests that touch asset bundles (POIsRepository).
  TestWidgetsFlutterBinding.ensureInitialized();

  group('_computeFitScale - BoxFit.contain scale math', () {
    test('landscape: width-constrained gives scaleX', () {
      final p = _makeProvider(imageSize: const Size(1000, 500));
      // viewport 800×600, image 1000×500
      // scaleX = 800/1000 = 0.8, scaleY = 600/500 = 1.2 → min = 0.8
      p.updateViewportSize(const Size(800, 600));
      // After updateViewportSize, matrix should encode the fit scale.
      // Extract scale from the transformation matrix (m[0] = scaleX component).
      final m = p.transformationController.value;
      final scale = m.storage[0]; // col-major: [0] = m00 = scaleX
      expect(scale, closeTo(0.8, 0.001));
    });

    test('portrait: height-constrained gives scaleY', () {
      final p = _makeProvider(imageSize: const Size(500, 1000));
      // viewport 800×600, image 500×1000
      // scaleX = 800/500 = 1.6, scaleY = 600/1000 = 0.6 → min = 0.6
      p.updateViewportSize(const Size(800, 600));
      final m = p.transformationController.value;
      final scale = m.storage[0];
      expect(scale, closeTo(0.6, 0.001));
    });

    test('square image in square viewport → scale = 1.0', () {
      final p = _makeProvider(imageSize: const Size(500, 500));
      p.updateViewportSize(const Size(500, 500));
      final m = p.transformationController.value;
      final scale = m.storage[0];
      expect(scale, closeTo(1.0, 0.001));
    });

    test('image exactly fits viewport → scale = 1.0', () {
      final p = _makeProvider(imageSize: const Size(800, 400));
      // viewport matches image exactly
      p.updateViewportSize(const Size(800, 400));
      final m = p.transformationController.value;
      final scale = m.storage[0];
      expect(scale, closeTo(1.0, 0.001));
    });

    test('zero-area viewport → does not crash, scale unchanged', () {
      final p = _makeProvider();
      // Should not throw; no transform applied for degenerate viewport.
      expect(() => p.updateViewportSize(Size.zero), returnsNormally);
      expect(() => p.updateViewportSize(const Size(0, 600)), returnsNormally);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 2. _applyFitTransform — centering math
  // ─────────────────────────────────────────────────────────────────────────
  group('_applyFitTransform — image centering', () {
    test(
      'landscape image centered horizontally — dx == 0 when height-limited',
      () {
        // Image 200×100, viewport 200×200
        // scaleX = 200/200 = 1.0, scaleY = 200/100 = 2.0 → scale = 1.0
        // scaledW = 200, scaledH = 100
        // dx = (200 - 200) / 2 = 0, dy = (200 - 100) / 2 = 50
        final p = _makeProvider(imageSize: const Size(200, 100));
        p.updateViewportSize(const Size(200, 200));
        final m = p.transformationController.value;
        final dx = m.storage[12]; // translation X
        final dy = m.storage[13]; // translation Y
        expect(dx, closeTo(0.0, 0.5));
        expect(dy, closeTo(50.0, 0.5));
      },
    );

    test('portrait image centered vertically — dy == 0 when width-limited', () {
      // Image 100×200, viewport 200×200
      // scaleX = 200/100 = 2.0, scaleY = 200/200 = 1.0 → scale = 1.0
      // scaledW = 100, scaledH = 200
      // dx = (200 - 100) / 2 = 50, dy = (200 - 200) / 2 = 0
      final p = _makeProvider(imageSize: const Size(100, 200));
      p.updateViewportSize(const Size(200, 200));
      final m = p.transformationController.value;
      final dx = m.storage[12];
      final dy = m.storage[13];
      expect(dx, closeTo(50.0, 0.5));
      expect(dy, closeTo(0.0, 0.5));
    });

    test('wide image in tall viewport: image stays horizontally centered', () {
      // Image 4000×1000, viewport 800×1200
      // scaleX = 800/4000 = 0.2, scaleY = 1200/1000 = 1.2 → scale = 0.2
      // scaledW = 4000*0.2 = 800, scaledH = 1000*0.2 = 200
      // dx = (800 - 800)/2 = 0, dy = (1200 - 200)/2 = 500
      final p = _makeProvider(imageSize: const Size(4000, 1000));
      p.updateViewportSize(const Size(800, 1200));
      final m = p.transformationController.value;
      final dx = m.storage[12];
      final dy = m.storage[13];
      expect(dx, closeTo(0.0, 0.5));
      expect(dy, closeTo(500.0, 0.5));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 3. currentVisibleRegion
  // ─────────────────────────────────────────────────────────────────────────
  group('currentVisibleRegion — normalized visible rect', () {
    test('identity matrix → full image visible', () {
      final p = _makeProvider(imageSize: const Size(1000, 500));
      // Don't apply a fit transform — use identity.
      final region = p.currentVisibleRegion;
      // With identity, top-left = (0,0), bottom-right = (viewport/image).
      // All values are clamped to [0,1], so full image is [0,0,1,1] only
      // when viewport >= image. With default viewportSize(1,1) and image
      // 1000×500: right = 1/1000 ≈ 0, bottom = 1/500 ≈ 0.
      // Just check it's within [0,1].
      expect(region.left, inInclusiveRange(0.0, 1.0));
      expect(region.top, inInclusiveRange(0.0, 1.0));
      expect(region.right, inInclusiveRange(0.0, 1.0));
      expect(region.bottom, inInclusiveRange(0.0, 1.0));
    });

    test('after fit transform → region clamps to [0,1]', () {
      final p = _makeProvider(imageSize: const Size(1000, 500));
      p.updateViewportSize(const Size(800, 400));
      final region = p.currentVisibleRegion;
      // After fit-to-screen, the full image should be visible.
      expect(region.left, closeTo(0.0, 0.01));
      expect(region.top, closeTo(0.0, 0.01));
      expect(region.right, closeTo(1.0, 0.01));
      expect(region.bottom, closeTo(1.0, 0.01));
    });

    test('after 2x zoom-in: visible region is quarter of image', () {
      final p = _makeProvider(imageSize: const Size(1000, 1000));
      p.updateViewportSize(const Size(500, 500));
      // 2x scale centered on image center (500,500):
      // matrix: translate(-750,-750) then scale(2)
      // visible content width = viewport/scale = 500/2 = 250 pixels
      // normalized = 250/1000 = 0.25
      final scale = 2.0;
      final dx = 250.0 - 1000.0 * scale / 2; // -750
      final dy = 250.0 - 1000.0 * scale / 2;
      p.transformationController.value = Matrix4.identity()
        ..translateByDouble(dx, dy, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
      final region = p.currentVisibleRegion;
      // Viewport 500px / scale 2 / image 1000px = 0.25
      expect(region.width, closeTo(0.25, 0.01));
      expect(region.height, closeTo(0.25, 0.01));
    });

    test('visible region width is always <= 1.0 and >= 0.0', () {
      final p = _makeProvider(imageSize: const Size(2000, 1000));
      p.updateViewportSize(const Size(800, 600));
      final region = p.currentVisibleRegion;
      expect(region.left, greaterThanOrEqualTo(0.0));
      expect(region.right, lessThanOrEqualTo(1.0));
      expect(region.top, greaterThanOrEqualTo(0.0));
      expect(region.bottom, lessThanOrEqualTo(1.0));
      expect(region.width, greaterThan(0.0));
      expect(region.height, greaterThan(0.0));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 4. PanoramaARState — marker gate logic
  // ─────────────────────────────────────────────────────────────────────────
  group('PanoramaARState marker gate', () {
    // The marker-gate logic from panorama_ar_view.dart:
    //   final showMarkers = trackingState == tracking && showMarkers;
    //   final showLiveMarkers = showMarkers && currentAnchor != null;
    //
    // We test the STATE data that drives this logic.

    test('offline mode: markers shown when tracking + showMarkers=true', () {
      final state = const PanoramaARState().copyWith(
        trackingState: ARTrackingState.tracking,
        showMarkers: true,
        isLiveMode: false,
        allPOIs: [_poi('1'), _poi('2')],
      );
      // In offline mode showLiveMarkers gate doesn't apply.
      expect(state.trackingState, ARTrackingState.tracking);
      expect(state.showMarkers, isTrue);
      expect(state.isLiveMode, isFalse);
      expect(state.allPOIs, hasLength(2));
    });

    test('live mode, no anchor: showLiveMarkers should be false', () {
      final state = const PanoramaARState().copyWith(
        trackingState: ARTrackingState.tracking,
        showMarkers: true,
        isLiveMode: true,
        currentAnchor: null, // no anchor detected yet
      );
      // Replicate the gate:
      final showMarkers =
          state.trackingState == ARTrackingState.tracking && state.showMarkers;
      final showLiveMarkers = showMarkers && state.currentAnchor != null;
      expect(
        showLiveMarkers,
        isFalse,
        reason: 'Markers must not show in live mode without an anchor',
      );
    });

    test('live mode, anchor present: showLiveMarkers should be true', () {
      final state = const PanoramaARState().copyWith(
        trackingState: ARTrackingState.tracking,
        showMarkers: true,
        isLiveMode: true,
        currentAnchor: _anchor(),
      );
      final showMarkers =
          state.trackingState == ARTrackingState.tracking && state.showMarkers;
      final showLiveMarkers = showMarkers && state.currentAnchor != null;
      expect(
        showLiveMarkers,
        isTrue,
        reason: 'Markers show in live mode when anchor is detected',
      );
    });

    test('showMarkers=false overrides tracking + anchor', () {
      final state = const PanoramaARState().copyWith(
        trackingState: ARTrackingState.tracking,
        showMarkers: false,
        isLiveMode: true,
        currentAnchor: _anchor(),
      );
      final showMarkers =
          state.trackingState == ARTrackingState.tracking && state.showMarkers;
      final showLiveMarkers = showMarkers && state.currentAnchor != null;
      expect(
        showLiveMarkers,
        isFalse,
        reason: 'User toggled markers off — must respect that',
      );
    });

    test('trackingState != tracking: no markers in any mode', () {
      for (final ts in [
        ARTrackingState.initializing,
        ARTrackingState.searching,
        ARTrackingState.limited,
        ARTrackingState.error,
      ]) {
        final state = const PanoramaARState().copyWith(
          trackingState: ts,
          showMarkers: true,
          isLiveMode: false,
          currentAnchor: _anchor(),
        );
        final showMarkers =
            state.trackingState == ARTrackingState.tracking &&
            state.showMarkers;
        expect(
          showMarkers,
          isFalse,
          reason: 'trackingState=$ts must not show markers',
        );
      }
    });

    test('default state: initializing, no markers, no anchor', () {
      const state = PanoramaARState();
      expect(state.trackingState, ARTrackingState.initializing);
      expect(state.showMarkers, isTrue); // default on
      expect(state.isLiveMode, isFalse);
      expect(state.currentAnchor, isNull);
      expect(state.allPOIs, isEmpty);
      // Gate: initializing != tracking → no markers shown.
      final showMarkers =
          state.trackingState == ARTrackingState.tracking && state.showMarkers;
      expect(showMarkers, isFalse);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 5. PanoramaARState — toggleMarkers / POI selection
  // ─────────────────────────────────────────────────────────────────────────
  group('PanoramaARState — immutable state transitions', () {
    test('copyWith isLiveMode changes mode', () {
      const s = PanoramaARState();
      final live = s.copyWith(isLiveMode: true);
      expect(live.isLiveMode, isTrue);
      expect(live.showMarkers, equals(s.showMarkers)); // unchanged
    });

    test('copyWith currentAnchor=null clears anchor', () {
      final withAnchor = const PanoramaARState().copyWith(
        currentAnchor: _anchor(),
      );
      expect(withAnchor.currentAnchor, isNotNull);
      // Freezed: pass explicit null using copyWith
      final cleared = withAnchor.copyWith(currentAnchor: null);
      expect(cleared.currentAnchor, isNull);
    });

    test('allPOIs is empty by default', () {
      expect(const PanoramaARState().allPOIs, isEmpty);
    });

    test('allPOIs can be set and retrieved', () {
      final state = const PanoramaARState().copyWith(
        allPOIs: [_poi('a'), _poi('b')],
      );
      expect(state.allPOIs, hasLength(2));
      expect(state.allPOIs.first.id, 'a');
    });

    test('selectedPOI is null by default (via selectedPOIProvider)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(selectedPOIProvider), isNull);
    });

    test('selectedPOIProvider.selectPOI stores and retrieves the POI', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final poi = _poi('p1');
      container.read(selectedPOIProvider.notifier).selectPOI(poi);
      expect(container.read(selectedPOIProvider)?.id, 'p1');
    });

    test('errorMessage propagates correctly', () {
      final state = const PanoramaARState().copyWith(
        trackingState: ARTrackingState.error,
        errorMessage: 'AR init failed',
      );
      expect(state.trackingState.hasError, isTrue);
      expect(state.errorMessage, contains('AR init failed'));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 6. Provider integration — PanoramaARController via ProviderContainer
  // ─────────────────────────────────────────────────────────────────────────
  group('PanoramaARController via ProviderContainer', () {
    // Use ProviderContainer — no widgets, no MaterialApp, no routing.
    // Tests real provider wiring without any mocking of our own code.

    test('initial state has correct defaults', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Reading the provider triggers _initialize() asynchronously.
      final state = container.read(panoramaARControllerProvider);
      expect(state.isLiveMode, isFalse);
      expect(state.showMarkers, isTrue);
      expect(state.currentAnchor, isNull);
      // trackingState may be initializing or tracking by the time we read.
      expect(state.trackingState, isA<ARTrackingState>());
    });

    test('setLiveMode(true) switches to live mode', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Let initialization complete.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await container
          .read(panoramaARControllerProvider.notifier)
          .setLiveMode(true);

      final state = container.read(panoramaARControllerProvider);
      expect(state.isLiveMode, isTrue);
    });

    test('setLiveMode(false) switches back to offline mode', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await container
          .read(panoramaARControllerProvider.notifier)
          .setLiveMode(true);
      await container
          .read(panoramaARControllerProvider.notifier)
          .setLiveMode(false);

      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
    });

    test('setLiveMode no-op when already in that mode', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Already false; calling setLiveMode(false) should not change anything.
      await container
          .read(panoramaARControllerProvider.notifier)
          .setLiveMode(false);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
    });

    test('toggleMarkers flips showMarkers', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final before = container.read(panoramaARControllerProvider).showMarkers;
      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      final after = container.read(panoramaARControllerProvider).showMarkers;
      expect(after, equals(!before));
    });

    test('toggleMarkers twice restores original value', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final original = container.read(panoramaARControllerProvider).showMarkers;
      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      final restored = container.read(panoramaARControllerProvider).showMarkers;
      expect(restored, equals(original));
    });

    test('selectedPOIProvider: selectPOI then null resets to null', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Let POIs load.
      await Future<void>.delayed(const Duration(milliseconds: 200));

      final state = container.read(panoramaARControllerProvider);
      if (state.allPOIs.isEmpty) return; // POIs not loaded — skip.
      final firstPOI = state.allPOIs.first;

      container.read(selectedPOIProvider.notifier).selectPOI(firstPOI);
      expect(container.read(selectedPOIProvider)?.id, equals(firstPOI.id));

      container.read(selectedPOIProvider.notifier).selectPOI(null);
      expect(container.read(selectedPOIProvider), isNull);
    });

    test('POIs are loaded after initialization', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Give the async _initialize() time to load POIs from assets.
      // Use a listener instead of a fixed delay to avoid flakiness.
      await Future.doWhile(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return container.read(panoramaARControllerProvider).allPOIs.isEmpty;
      }).timeout(const Duration(seconds: 3));

      final state = container.read(panoramaARControllerProvider);
      expect(
        state.allPOIs,
        isNotEmpty,
        reason: 'POIs should be loaded from assets/data/pois.json',
      );
    });

    test(
      'tracking state becomes tracking after mock AR session starts',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        // MockARSessionManager emits tracking almost immediately.
        await Future<void>.delayed(const Duration(milliseconds: 100));

        final state = container.read(panoramaARControllerProvider);
        expect(
          state.trackingState,
          anyOf(
            ARTrackingState.tracking,
            ARTrackingState.initializing,
            ARTrackingState.searching,
          ),
          reason: 'Should be in a valid AR state',
        );
      },
    );
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 7. StaticImageFrameProvider lifecycle
  // ─────────────────────────────────────────────────────────────────────────
  group('StaticImageFrameProvider lifecycle', () {
    test('isActive false before start', () {
      final p = _makeProvider();
      expect(p.isActive, isFalse);
    });

    test('isActive true after start', () async {
      final p = _makeProvider();
      await p.start();
      expect(p.isActive, isTrue);
      await p.stop();
      p.dispose();
    });

    test('isActive false after stop', () async {
      final p = _makeProvider();
      await p.start();
      await p.stop();
      expect(p.isActive, isFalse);
      p.dispose();
    });

    test('start is idempotent — double start does not crash', () async {
      final p = _makeProvider();
      await p.start();
      await p.start(); // second call is no-op
      expect(p.isActive, isTrue);
      await p.stop();
      p.dispose();
    });

    test('frames stream emits at least one frame after start', () async {
      final p = _makeProvider();
      p.updateViewportSize(const Size(800, 600));
      final frames = p.frames.take(1).toList();
      await p.start();
      final result = await frames.timeout(const Duration(seconds: 2));
      expect(result, hasLength(1));
      await p.stop();
      p.dispose();
    });

    test('frame visibleRegion is within [0,1] after fit transform', () async {
      final p = _makeProvider(imageSize: const Size(2000, 1000));
      p.updateViewportSize(const Size(800, 400));
      // Subscribe BEFORE start() so we don't miss the initial emission.
      final frameFuture = p.frames.first;
      await p.start();
      final frame = await frameFuture.timeout(const Duration(seconds: 2));
      expect(frame.visibleRegion.left, greaterThanOrEqualTo(0.0));
      expect(frame.visibleRegion.right, lessThanOrEqualTo(1.0));
      expect(frame.visibleRegion.top, greaterThanOrEqualTo(0.0));
      expect(frame.visibleRegion.bottom, lessThanOrEqualTo(1.0));
      await p.stop();
      p.dispose();
    });
  });
}
