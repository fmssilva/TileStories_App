import 'package:grande_panorama_ar/ar_core/nodes/ar_node_3d_config.dart';

/// Compile-time list of 3D AR nodes planned for the panorama.
///
/// **Phase 1: empty.** GLB files are NOT added until:
/// 1. Physical panel dimensions confirmed with museum staff
/// 2. GLB models sourced, compressed, and added to assets/3d_models/
/// 3. Device testing on real AR hardware validates placement
///
/// See `PROJECT_GUIDES/AR_TRACKING_STRATEGY.md` for the full checklist.
///
/// **Phase 3 candidates** (do not add until checklist is complete):
/// - POI id=1 (Castelo de São Jorge)
/// - POI id=2 (Sé de Lisboa)
/// - POI id=3 (Paço da Ribeira)
/// - POI id=5 (Torre de Belém)
/// - POI id=6 (Convento do Carmo)
///
/// Example of a future entry (NOT active yet):
/// ```dart
/// ARNode3DConfig(
///   poiId: '1',
///   assetPath: 'assets/3d_models/castelo_sao_jorge.glb',
///   scale: 0.05,
///   yawDegrees: 180.0,
/// )
/// ```
const List<ARNode3DConfig> kAR3DNodes = [];
