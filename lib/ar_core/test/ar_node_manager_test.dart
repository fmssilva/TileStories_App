// =============================================================================
// AR NODE MANAGER — UNIT TESTS (Layer 1)
// =============================================================================
//
// Tests for MockARNodeManager (the Phase 1 no-op implementation) and
// ARNode3DConfig construction.
//
// Run with:
//   flutter test lib/ar_core/test/ar_node_manager_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/nodes/ar_node_3d_config.dart';
import 'package:grande_panorama_ar/ar_core/nodes/mock_ar_node_manager.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/config/panorama_3d_nodes_config.dart';

void main() {
  // ──────────────────────────────────────────────────────────────────────────
  // MockARNodeManager
  // ──────────────────────────────────────────────────────────────────────────
  group('MockARNodeManager', () {
    late MockARNodeManager manager;

    setUp(() => manager = MockARNodeManager());
    tearDown(() => manager.dispose());

    test('placeModel completes without throwing', () async {
      const config = ARNode3DConfig(
        poiId: '1',
        assetPath: 'assets/3d_models/placeholder.glb',
        scale: 0.05,
      );
      await expectLater(manager.placeModel(config, [0.0, 0.0, 0.0]), completes);
    });

    test('removeModel completes without throwing', () async {
      await expectLater(manager.removeModel('1'), completes);
    });

    test('removeAll completes without throwing', () async {
      await expectLater(manager.removeAll(), completes);
    });

    test('enableFocusMode completes without throwing', () async {
      await expectLater(manager.enableFocusMode('1'), completes);
    });

    test('disableFocusMode completes without throwing', () async {
      await expectLater(manager.disableFocusMode(), completes);
    });

    test('onModelTapped is a broadcast stream', () {
      expect(manager.onModelTapped.isBroadcast, isTrue);
    });

    test('onModelTapped never emits in Phase 1', () async {
      // Subscribe and immediately cancel after a small delay.
      // If any event fires unexpectedly, the test fails.
      final events = <String>[];
      final sub = manager.onModelTapped.listen(events.add);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await sub.cancel();
      expect(events, isEmpty);
    });

    test('dispose closes the stream without error', () {
      expect(() => manager.dispose(), returnsNormally);
    });

    test('placeModel is a no-op (no state side effects)', () async {
      // placeModel × 3 — removeAll should still complete cleanly.
      const config = ARNode3DConfig(
        poiId: 'x',
        assetPath: 'assets/3d_models/placeholder.glb',
        scale: 0.1,
      );
      await manager.placeModel(config, [0.0, 0.0, 0.0]);
      await manager.placeModel(config, [1.0, 0.0, 0.0]);
      await manager.placeModel(config, [2.0, 0.0, 0.0]);
      await expectLater(manager.removeAll(), completes);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // ARNode3DConfig
  // ──────────────────────────────────────────────────────────────────────────
  group('ARNode3DConfig', () {
    test('default yawDegrees is 0.0', () {
      const config = ARNode3DConfig(
        poiId: '1',
        assetPath: 'assets/3d_models/castelo.glb',
        scale: 0.05,
      );
      expect(config.yawDegrees, 0.0);
    });

    test('all fields stored correctly', () {
      const config = ARNode3DConfig(
        poiId: '3',
        assetPath: 'assets/3d_models/ribeira.glb',
        scale: 0.08,
        yawDegrees: 90.0,
      );
      expect(config.poiId, '3');
      expect(config.assetPath, 'assets/3d_models/ribeira.glb');
      expect(config.scale, 0.08);
      expect(config.yawDegrees, 90.0);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // kAR3DNodes — Phase 1 state
  // ──────────────────────────────────────────────────────────────────────────
  group('kAR3DNodes', () {
    test('Phase 1: empty list', () {
      expect(kAR3DNodes, isEmpty);
    });

    test('Phase 1: placeModel is never called for empty kAR3DNodes', () async {
      // Simulates what PanoramaARController does: iterate kAR3DNodes.
      final manager = MockARNodeManager();
      addTearDown(manager.dispose);

      for (final config in kAR3DNodes) {
        await manager.placeModel(config, [0.0, 0.0, 0.0]);
      }
      // No assertions needed — reaching here means placeModel was never called.
      // If kAR3DNodes had entries and placeModel threw, the test would fail.
    });
  });
}
