import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/ar_core/abstractions/ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/abstractions/ar_session_manager.dart';
import 'package:grande_panorama_ar/ar_core/abstractions/image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/implementations/arcore/arcore_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/arcore/arcore_session_manager.dart';
import 'package:grande_panorama_ar/ar_core/implementations/camera/camera_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_session_manager.dart';
import 'package:grande_panorama_ar/ar_core/implementations/static_image/static_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_availability.dart';
import 'package:grande_panorama_ar/ar_core/nodes/ar_node_manager.dart';
import 'package:grande_panorama_ar/ar_core/nodes/mock_ar_node_manager.dart';
import '../config/panorama_reference_images.dart';

/// Compile-time flag: set to true via --dart-define=USE_REAL_AR=true to
/// activate real ARCore/ARKit implementations instead of mocks.
///
/// Usage:
///   flutter run  --dart-define=USE_REAL_AR=true
///   flutter test --dart-define=USE_REAL_AR=true
const bool kUseRealAR = bool.fromEnvironment('USE_REAL_AR');

/// Compile-time flag: shows AR debug overlay (tracking state, FPS, marker counts).
/// Enabled via --dart-define=SHOW_AR_DEBUG=true.
///
/// Usage:
///   flutter run --dart-define=SHOW_AR_DEBUG=true
const bool kShowARDebugOverlay = bool.fromEnvironment('SHOW_AR_DEBUG');

/// AR infrastructure providers (session + tracker + frame providers)
///
/// Kept separate from [panorama_ar_providers.dart] to avoid circular imports
/// (the controller imports these; the main providers file imports the controller).
///
/// When [kUseRealAR] is false (default): uses mock implementations (no device needed).
/// When [kUseRealAR] is true: uses ARCore/ARKit via ar_flutter_plugin_plus.

/// AR Session Manager provider
///
/// Returns [ARCoreSessionManager] for real AR (--dart-define=USE_REAL_AR=true)
/// or [MockARSessionManager] for testing / development on non-AR devices.
final arSessionManagerProvider = Provider<ARSessionManager>((ref) {
  if (kUseRealAR) {
    final manager = ARCoreSessionManager();
    ref.onDispose(manager.dispose);
    return manager;
  }
  return MockARSessionManager();
});

/// AR Image Tracker provider
///
/// Returns [ARCoreImageTracker] for real AR (--dart-define=USE_REAL_AR=true)
/// or [MockARImageTracker] for testing / development.
///
/// [anchorDelay] on the mock is set to 2 seconds so the "no markers before
/// anchor" state is observable during manual testing. Tests can override with
/// a zero-delay [MockARImageTracker].
final arImageTrackerProvider = Provider<ARImageTracker>((ref) {
  if (kUseRealAR) {
    final session = ref.read(arSessionManagerProvider) as ARCoreSessionManager;
    final tracker = ARCoreImageTracker(session);
    ref.onDispose(tracker.dispose);
    return tracker;
  }
  return MockARImageTracker(anchorDelay: const Duration(seconds: 2));
});

/// Creates a new [StaticImageFrameProvider] for offline (static image) mode.
///
/// [imageSize] matches the actual pixel dimensions of the panorama mosaic
/// asset (2393×817) so that [_buildPOIMarkersInImageSpace] places markers at
/// the correct coordinates inside the [InteractiveViewer] child.
///
/// The initial [viewportSize] is a reasonable default; the view must call
/// [StaticImageFrameProvider.updateViewportSize] once the real layout size
/// is known (via [LayoutBuilder]).
final offlineFrameProviderProvider = Provider<ImageFrameProvider>((ref) {
  final controller = TransformationController();
  final provider = StaticImageFrameProvider(
    assetPath: kPanoramaMosaicAssetPath,
    imageSize: const Size(2393, 817), // Actual pixel dimensions of the asset
    physicalWidth: PanoramaReferenceImages.lisbon1755.physicalWidth,
    transformationController: controller,
    viewportSize: const Size(
      800,
      600,
    ), // Default; updated by view on first layout
  );
  ref.onDispose(() {
    provider.dispose();
    controller.dispose();
  });
  return provider;
});

/// Creates a new [MockImageFrameProvider] for AR Live mode (Phase 1 placeholder).
///
/// Creates a [CameraFrameProvider] for AR Live mode (Phase C – real camera).
///
/// The camera is resolved lazily inside [CameraFrameProvider.start], so the
/// provider is created synchronously. The controller disposes it on tear-down.
final liveFrameProviderProvider = Provider<ImageFrameProvider>((ref) {
  final provider = CameraFrameProvider();
  ref.onDispose(provider.dispose);
  return provider;
});

/// ARCore / ARKit availability on the current device.
///
/// Probes the native platform by attempting a lightweight method-channel call
/// to the ARCore service.  On devices where Google Play Services for AR is not
/// installed or the hardware is not certified (e.g. Redmi Note 14 Pro), the
/// channel throws a [PlatformException] or [MissingPluginException], and this
/// provider resolves to [ArAvailability.unavailable].
///
/// In non-real-AR builds ([kUseRealAR] == false) the provider always returns
/// [ArAvailability.available] so development builds are unaffected.
///
/// The result is cached for the lifetime of the provider scope — availability
/// does not change while the app is running.
final arAvailabilityProvider = FutureProvider<ArAvailability>((ref) async {
  // In mock / development mode, AR is always "available" (we use mocks).
  if (!kUseRealAR) return ArAvailability.available;

  try {
    // Probe ARCore by invoking a harmless method on the session channel.
    // Channel ID 0 is used for the probe; a real session always starts from 1.
    // If ARCore is not installed/supported, the platform throws immediately.
    const probeChannel = MethodChannel('arsession_probe');
    await probeChannel.invokeMethod<void>('checkAvailability');
    return ArAvailability.available;
  } on MissingPluginException {
    // Plugin not registered at all — running in a context with no AR support.
    return ArAvailability.unavailable;
  } on PlatformException catch (e) {
    // Platform returned an error — treat specific codes as "unavailable".
    // Common codes: ARCORE_NOT_INSTALLED, ARCORE_TOO_OLD, UNSUPPORTED_DEVICE.
    final unsupportedCodes = {
      'ARCORE_NOT_INSTALLED',
      'ARCORE_TOO_OLD',
      'UNSUPPORTED_DEVICE',
      'CAMERA_PERMISSION_DENIED',
    };
    if (unsupportedCodes.contains(e.code)) {
      return ArAvailability.unavailable;
    }
    // Any other PlatformException on this probe means the channel exists but
    // 'checkAvailability' is unknown — ARCore IS present, method just unrecognised.
    return ArAvailability.available;
  }
});

/// 3D AR node manager provider.
///
/// Phase 1: always returns [MockARNodeManager] — [kAR3DNodes] is empty so
/// [placeModel] is never called, but the interface is wired into
/// [PanoramaARController] so Phase 3 can swap in the real implementation
/// behind a single provider change, with zero controller or widget changes.
///
/// Phase 3 upgrade path:
/// ```dart
/// if (kUseRealAR) {
///   final objectManager = ref.read(arObjectManagerProvider);
///   return ARCoreNodeManager(objectManager);
/// }
/// return MockARNodeManager();
/// ```
final arNodeManagerProvider = Provider<ARNodeManager>((ref) {
  final manager = MockARNodeManager();
  ref.onDispose(manager.dispose);
  return manager;
});
