/// ARCore / ARKit availability status for the current device.
///
/// Determined at runtime by probing the native AR platform layer.
/// Used to show a graceful fallback UI when the device does not support AR.
enum ArAvailability {
  /// AR is supported and Google Play Services for AR (ARCore) is installed.
  available,

  /// The device hardware is not certified for ARCore, or Google Play
  /// Services for AR is not installed / not installable on this device.
  ///
  /// Example: Redmi Note 14 Pro — hardware not on ARCore supported-device list.
  unavailable,

  /// Availability check has not completed yet (loading state).
  unknown,
}
