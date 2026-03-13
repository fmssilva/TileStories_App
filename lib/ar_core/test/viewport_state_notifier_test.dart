// =============================================================================
// VIEWPORT STATE NOTIFIER — UNIT TESTS (Layer 1)
// =============================================================================
//
// Pure Dart / Riverpod tests. No Flutter widgets, no image loading.
// All state transitions go through ViewportStateNotifier.
//
// Run with:
//   flutter test lib/ar_core/test/viewport_state_notifier_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state_provider.dart';

// ── Helpers ────────────────────────────────────────────────────────────────

/// Returns an isolated [ViewportStateNotifier] via a fresh [ProviderContainer].
///
/// Callers own the container; they should call [container.dispose()] after use.
(ProviderContainer container, ViewportStateNotifier notifier) _makeNotifier() {
  final container = ProviderContainer();
  final notifier = container.read(viewportStateProvider.notifier);
  return (container, notifier);
}

/// Builds a [Matrix4] matching the InteractiveViewer column-major layout.
///
/// [scale] → m[0] / m[5]; [tx] → m[12]; [ty] → m[13].
Matrix4 _buildMatrix({
  required double scale,
  required double tx,
  required double ty,
}) {
  return Matrix4.identity()
    ..setEntry(0, 0, scale)
    ..setEntry(1, 1, scale)
    ..setEntry(0, 3, tx)
    ..setEntry(1, 3, ty);
}

void main() {
  // ──────────────────────────────────────────────────────────────────────────
  // ViewportState.initial
  // ──────────────────────────────────────────────────────────────────────────
  group('ViewportState.initial', () {
    test('zoomLevel is 1.0', () {
      expect(ViewportState.initial().zoomLevel, 1.0);
    });

    test('mode is offline', () {
      expect(ViewportState.initial().mode, ViewportMode.offline);
    });

    test('centerNormalized is (0.5, 0.5)', () {
      expect(ViewportState.initial().centerNormalized, const Offset(0.5, 0.5));
    });

    test('visibleRegionNormalized is full rect', () {
      expect(
        ViewportState.initial().visibleRegionNormalized,
        const Rect.fromLTWH(0, 0, 1, 1),
      );
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // ViewportStateNotifier — initial state
  // ──────────────────────────────────────────────────────────────────────────
  group('ViewportStateNotifier — initial build', () {
    test('state equals ViewportState.initial()', () {
      final (container, _) = _makeNotifier();
      addTearDown(container.dispose);

      expect(container.read(viewportStateProvider), ViewportState.initial());
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // setMode
  // ──────────────────────────────────────────────────────────────────────────
  group('setMode', () {
    test('switches to liveAR', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.setMode(ViewportMode.liveAR);
      expect(container.read(viewportStateProvider).mode, ViewportMode.liveAR);
    });

    test('switches back to offline', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.setMode(ViewportMode.liveAR);
      notifier.setMode(ViewportMode.offline);
      expect(container.read(viewportStateProvider).mode, ViewportMode.offline);
    });

    test('no-op when mode already matches', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      final stateBefore = container.read(viewportStateProvider);
      notifier.setMode(ViewportMode.offline); // already offline
      expect(
        identical(container.read(viewportStateProvider), stateBefore),
        isTrue,
        reason: 'State object should not be replaced when mode is unchanged',
      );
    });

    test('does not change zoomLevel', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.setMode(ViewportMode.liveAR);
      expect(container.read(viewportStateProvider).zoomLevel, 1.0);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // updateFromMatrix — identity matrix
  // ──────────────────────────────────────────────────────────────────────────
  group('updateFromMatrix — identity matrix', () {
    // Identity matrix: scale=1, tx=0, ty=0.
    // visible region = full image → normRect = (0,0,1,1).
    // center = (0.5, 0.5).

    late ProviderContainer container;
    late ViewportStateNotifier notifier;

    setUp(() {
      final result = _makeNotifier();
      container = result.$1;
      notifier = result.$2;
    });

    tearDown(() => container.dispose());

    test('zoomLevel is 1.0', () {
      notifier.updateFromMatrix(
        Matrix4.identity(),
        const Size(2393, 817),
        const Size(800, 600),
      );
      expect(container.read(viewportStateProvider).zoomLevel, 1.0);
    });

    test('mode is set to offline', () {
      notifier.updateFromMatrix(
        Matrix4.identity(),
        const Size(2393, 817),
        const Size(800, 600),
      );
      expect(container.read(viewportStateProvider).mode, ViewportMode.offline);
    });

    test('centerNormalized is approximately (0.167, 0.367)', () {
      // With identity matrix (scale=1, tx=0, ty=0):
      //   visibleLeft = 0, visibleTop = 0
      //   visibleWidth = 800 (clamped to imageWidth 2393 — fits)
      //   visibleHeight = 600 (clamped to imageHeight 817 — fits)
      //   normRight = min(800/2393, 1.0) ≈ 0.334
      //   normBottom = min(600/817, 1.0) ≈ 0.734
      //   center ≈ (0.167, 0.367)
      notifier.updateFromMatrix(
        Matrix4.identity(),
        const Size(2393, 817),
        const Size(800, 600),
      );
      final center = container.read(viewportStateProvider).centerNormalized;
      expect(center.dx, closeTo(0.167, 0.01));
      expect(center.dy, closeTo(0.367, 0.01));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // updateFromMatrix — 2× zoom
  // ──────────────────────────────────────────────────────────────────────────
  group('updateFromMatrix — 2x zoom', () {
    test('zoomLevel is 2.0', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.updateFromMatrix(
        _buildMatrix(scale: 2.0, tx: 0, ty: 0),
        const Size(2393, 817),
        const Size(800, 600),
      );
      expect(container.read(viewportStateProvider).zoomLevel, 2.0);
    });

    test('visibleWidth is halved relative to viewport', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.updateFromMatrix(
        _buildMatrix(scale: 2.0, tx: 0, ty: 0),
        const Size(2393, 817),
        const Size(800, 600),
      );
      final region = container
          .read(viewportStateProvider)
          .visibleRegionNormalized;
      // visibleWidth = 800/2 = 400 → normRight = 400/2393 ≈ 0.167
      expect(region.right, closeTo(0.167, 0.01));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // updateFromMatrix — degenerate matrix guard
  // ──────────────────────────────────────────────────────────────────────────
  group('updateFromMatrix — degenerate matrix', () {
    test('zero scale: state is NOT updated', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      final stateBefore = container.read(viewportStateProvider);
      notifier.updateFromMatrix(
        Matrix4.zero(),
        const Size(2393, 817),
        const Size(800, 600),
      );
      expect(
        identical(container.read(viewportStateProvider), stateBefore),
        isTrue,
        reason: 'Zero-scale matrix should be a no-op',
      );
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // LODTier boundaries (via ViewportStateX extension)
  // ──────────────────────────────────────────────────────────────────────────
  group('LODTier boundaries', () {
    ViewportState _stateWithZoom(double zoom) => ViewportState(
      zoomLevel: zoom,
      centerNormalized: const Offset(0.5, 0.5),
      visibleRegionNormalized: const Rect.fromLTWH(0, 0, 1, 1),
      mode: ViewportMode.offline,
    );

    test('zoom 1.0 → overview', () {
      expect(_stateWithZoom(1.0).lodTier, LODTier.overview);
    });

    test('zoom 1.99 → overview (boundary)', () {
      expect(_stateWithZoom(1.99).lodTier, LODTier.overview);
    });

    test('zoom 2.0 → mid', () {
      expect(_stateWithZoom(2.0).lodTier, LODTier.mid);
    });

    test('zoom 2.5 → mid', () {
      expect(_stateWithZoom(2.5).lodTier, LODTier.mid);
    });

    test('zoom 3.99 → mid (boundary)', () {
      expect(_stateWithZoom(3.99).lodTier, LODTier.mid);
    });

    test('zoom 4.0 → close', () {
      expect(_stateWithZoom(4.0).lodTier, LODTier.close);
    });

    test('zoom 5.0 → close', () {
      expect(_stateWithZoom(5.0).lodTier, LODTier.close);
    });

    test('zoom 7.99 → close (boundary)', () {
      expect(_stateWithZoom(7.99).lodTier, LODTier.close);
    });

    test('zoom 8.0 → intimate', () {
      expect(_stateWithZoom(8.0).lodTier, LODTier.intimate);
    });

    test('zoom 9.0 → intimate', () {
      expect(_stateWithZoom(9.0).lodTier, LODTier.intimate);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // updateFromARPose (Phase 1 stub)
  // ──────────────────────────────────────────────────────────────────────────
  group('updateFromARPose — Phase 1 stub', () {
    test('sets mode to liveAR', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.updateFromARPose(Object(), 1.5);
      expect(container.read(viewportStateProvider).mode, ViewportMode.liveAR);
    });

    test('sets zoomLevel to 2.0', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.updateFromARPose(Object(), 1.5);
      expect(container.read(viewportStateProvider).zoomLevel, 2.0);
    });

    test('LODTier after stub is mid', () {
      final (container, notifier) = _makeNotifier();
      addTearDown(container.dispose);

      notifier.updateFromARPose(Object(), 1.5);
      expect(container.read(viewportStateProvider).lodTier, LODTier.mid);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // ViewportState value equality (Freezed-generated)
  // ──────────────────────────────────────────────────────────────────────────
  group('ViewportState equality', () {
    test('two .initial() instances are equal', () {
      expect(ViewportState.initial(), ViewportState.initial());
    });

    test('different zoomLevel → not equal', () {
      final a = ViewportState.initial();
      final b = a.copyWith(zoomLevel: 2.0);
      expect(a, isNot(b));
    });

    test('copyWith preserves unchanged fields', () {
      final a = ViewportState.initial();
      final b = a.copyWith(zoomLevel: 3.0);
      expect(b.mode, ViewportMode.offline);
      expect(b.centerNormalized, const Offset(0.5, 0.5));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // Provider isolation
  // ──────────────────────────────────────────────────────────────────────────
  group('provider isolation', () {
    test('two containers have independent state', () {
      final (c1, n1) = _makeNotifier();
      final (c2, _) = _makeNotifier();
      addTearDown(c1.dispose);
      addTearDown(c2.dispose);

      n1.setMode(ViewportMode.liveAR);
      expect(c1.read(viewportStateProvider).mode, ViewportMode.liveAR);
      expect(c2.read(viewportStateProvider).mode, ViewportMode.offline);
    });
  });
}
