import 'dart:async';

import 'ar_node_3d_config.dart';
import 'ar_node_manager.dart';

/// No-op [ARNodeManager] implementation for Phase 1 and unit tests.
///
/// All methods are no-ops; [onModelTapped] is an empty stream that never emits.
///
/// Phase 1: [kAR3DNodes] is empty so [placeModel] is never called. This class
/// exists so [PanoramaARController] can depend on the abstract interface and
/// Phase 3 can swap in the real ARCore implementation behind the provider.
class MockARNodeManager implements ARNodeManager {
  // Empty broadcast controller — never emits.
  // Broadcast so multiple listeners can subscribe without error.
  final StreamController<String> _tapController =
      StreamController<String>.broadcast();

  @override
  Future<void> placeModel(
    ARNode3DConfig config,
    List<double> worldOffset,
  ) async {
    // Phase 1 no-op.
    // Phase 3: delegates to ARObjectManager.addNode with config.assetPath.
  }

  @override
  Future<void> removeModel(String poiId) async {
    // Phase 1 no-op.
  }

  @override
  Future<void> removeAll() async {
    // Phase 1 no-op.
  }

  @override
  Future<void> enableFocusMode(String poiId) async {
    // Phase 1–2 no-op.
    // Phase 3: drives ARKit/ARCore animation APIs to highlight [poiId]'s node.
  }

  @override
  Future<void> disableFocusMode() async {
    // Phase 1–2 no-op.
  }

  @override
  Stream<String> get onModelTapped => _tapController.stream;

  /// Release the internal stream controller.
  ///
  /// Call from [arNodeManagerProvider]'s `ref.onDispose` when the mock is used
  /// in a scoped context (e.g. integration tests).
  void dispose() {
    _tapController.close();
  }
}
