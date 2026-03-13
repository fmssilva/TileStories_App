import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/ar_core/abstractions/image_frame_provider.dart';
import '../controllers/panorama_ar_controller.dart';
import '../controllers/panorama_ar_state.dart';
import 'ar_infrastructure_providers.dart';

// Re-export infrastructure providers so consumers only need to import
// this one file to access the full panorama AR provider surface.
export 'ar_infrastructure_providers.dart';

/// Panorama AR controller provider
///
/// Single Riverpod provider for [PanoramaARController].
/// Widgets watch [panoramaARControllerProvider] to get [PanoramaARState].
final panoramaARControllerProvider =
    NotifierProvider<PanoramaARController, PanoramaARState>(
      PanoramaARController.new,
    );

/// Active [ImageFrameProvider] for the panorama AR scene.
///
/// Rebuilds whenever [PanoramaARState.isLiveMode] changes, ensuring the widget
/// tree receives the correct provider (offline vs. live camera) after a mode
/// switch.
///
/// - Offline mode: [offlineFrameProviderProvider] → [StaticImageFrameProvider]
/// - AR Live mode: [liveFrameProviderProvider] → [CameraFrameProvider]
final imageFrameProviderProvider = Provider<ImageFrameProvider>((ref) {
  final isLive = ref.watch(
    panoramaARControllerProvider.select((s) => s.isLiveMode),
  );
  return isLive
      ? ref.watch(liveFrameProviderProvider)
      : ref.watch(offlineFrameProviderProvider);
});
