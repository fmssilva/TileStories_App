import 'dart:async';

import 'ar_node_3d_config.dart';

/// Abstract interface for managing 3D AR node placement.
///
/// Consumed by [PanoramaARController] when an anchor is detected and the LOD
/// tier is [LODTier.close] or [LODTier.intimate] (Phase 3+).
///
/// Phase 1 uses [MockARNodeManager] exclusively — [kAR3DNodes] is empty so
/// [placeModel] is never called. Phase 3 swaps in an ARCore-backed
/// implementation behind the [arNodeManagerProvider] without touching any
/// controller or widget code.
///
/// No ARCore / Flutter imports here — implementations handle the platform
/// surface; this contract stays platform-agnostic.
abstract class ARNodeManager {
  /// Place a 3D model in the scene at [worldOffset] from the detected anchor.
  ///
  /// [worldOffset] is a 3-component vector `[x, y, z]` in metres, expressed
  /// in the coordinate space of the anchor's image plane.
  ///
  /// Phase 1: [MockARNodeManager] is a no-op.
  /// Phase 3: delegates to `ARObjectManager.addNode`.
  Future<void> placeModel(ARNode3DConfig config, List<double> worldOffset);

  /// Remove the node for [poiId] from the scene.
  ///
  /// No-op if no model has been placed for [poiId].
  Future<void> removeModel(String poiId);

  /// Remove all 3D nodes from the scene.
  Future<void> removeAll();

  /// Highlight [poiId]'s model (e.g. bring it closer, slow-rotate).
  ///
  /// Phase 1–2: no-op in [MockARNodeManager].
  /// Phase 3: driven by ARKit/ARCore animation APIs.
  Future<void> enableFocusMode(String poiId);

  /// Disable focus mode and return all models to default transform.
  Future<void> disableFocusMode();

  /// Emits the [poiId] of the model the user tapped.
  ///
  /// In [MockARNodeManager] this stream never emits — no 3D models exist.
  /// Phase 3: wired to `ARObjectManager.onNodeTap`.
  Stream<String> get onModelTapped;
}
