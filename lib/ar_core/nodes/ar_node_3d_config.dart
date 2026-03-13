/// Configuration for a single 3D GLB node to be placed in the AR scene.
///
/// Phase 1: [kAR3DNodes] is empty — these configs are defined here for
/// architecture completeness but no GLB files are loaded until Phase 3
/// (after physical panel dimensions are confirmed with the museum).
///
/// Plain Dart class — no Freezed, no JSON. Config objects are created at
/// compile time as `const` literals in `panorama_3d_nodes_config.dart`.
class ARNode3DConfig {
  const ARNode3DConfig({
    required this.poiId,
    required this.assetPath,
    required this.scale,
    this.yawDegrees = 0.0,
  });

  /// The POI this node represents (matches [POI.id]).
  final String poiId;

  /// Asset path of the GLB model file.
  ///
  /// Example: `'assets/3d_models/castelo_sao_jorge.glb'`
  ///
  /// Phase 1: all paths are placeholder strings — files do NOT exist yet.
  final String assetPath;

  /// Uniform scale applied to the model.
  ///
  /// Calibrated so the model occupies a visually correct size relative to the
  /// physical panel. Exact values determined with AR device testing in Phase 3.
  final double scale;

  /// Clockwise yaw rotation in degrees around the Y-axis (vertical).
  ///
  /// 0° = model faces the camera (towards viewer).
  /// Positive values rotate clockwise when viewed from above.
  final double yawDegrees;

  @override
  String toString() =>
      'ARNode3DConfig(poiId=$poiId, assetPath=$assetPath, scale=$scale)';
}
