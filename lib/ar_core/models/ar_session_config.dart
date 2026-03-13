import 'package:freezed_annotation/freezed_annotation.dart';

part 'ar_session_config.freezed.dart';

/// Configuration for an AR session
///
/// Defines the parameters and capabilities required for an AR session.
@freezed
sealed class ARSessionConfig with _$ARSessionConfig {
  const factory ARSessionConfig({
    /// Enable image tracking
    @Default(true) bool enableImageTracking,

    /// Enable plane detection (for placing 3D objects on surfaces)
    @Default(false) bool enablePlaneDetection,

    /// Enable light estimation
    @Default(true) bool enableLightEstimation,

    /// Maximum number of images to track simultaneously
    @Default(1) int maxTrackedImages,

    /// Auto-focus enabled
    @Default(true) bool autoFocus,
  }) = _ARSessionConfig;

  /// Default configuration for image tracking
  factory ARSessionConfig.imageTracking() => const ARSessionConfig(
    enableImageTracking: true,
    enablePlaneDetection: false,
    maxTrackedImages: 1,
  );
}
