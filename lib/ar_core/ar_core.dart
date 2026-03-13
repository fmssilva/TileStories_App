/// Public API barrel for the ar_core module
///
/// Single import point for all ar_core abstractions, models, and utilities.
///
/// Usage from any domain:
///   import 'package:grande_panorama_ar/ar_core/ar_core.dart';
///
/// Note: mock implementations are NOT exported here because they are
/// implementation details of Phase 1 / testing. Import them directly
/// from ar_core/implementations/mock/ when you need them in tests.
library;

// ---- Abstractions ----
// Abstract contracts that any AR engine must implement.
export 'abstractions/ar_session_manager.dart';
export 'abstractions/ar_image_tracker.dart';
export 'abstractions/image_frame_provider.dart';

// ---- Models ----
// Immutable value objects shared across all AR features.
export 'models/ar_anchor.dart';
export 'models/ar_reference_image.dart';
export 'models/ar_renderable.dart';
export 'models/ar_session_config.dart';
export 'models/ar_tracking_state.dart';
export 'models/ar_transform.dart';
export 'models/image_frame.dart';

// ---- Implementations (non-mock) ----
// Concrete providers for production use.
export 'implementations/camera/camera_frame_provider.dart';
export 'implementations/arcore/arcore_session_manager.dart';
export 'implementations/arcore/arcore_image_tracker.dart';

// ---- Widgets ----
// Reusable AR UI widgets (domain-agnostic).
export 'widgets/camera_permission_gate.dart';

// ---- Viewport ----
// Normalised viewport state bridging the frame layer and the experience layer.
export 'viewport/viewport_state.dart';
export 'viewport/viewport_state_provider.dart';

// ---- Nodes ----
// 3D AR node management (Phase 1: abstract interface + no-op mock).
export 'nodes/ar_node_3d_config.dart';
export 'nodes/ar_node_manager.dart';
export 'nodes/mock_ar_node_manager.dart';

// ---- Utilities ----
// Domain-agnostic math and helper functions.
export 'utils/coordinate_converter.dart';
export 'utils/viewport_math.dart';
export 'utils/anchor_stabilizer.dart';
