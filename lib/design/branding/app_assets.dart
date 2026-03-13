/// App Asset Paths
///
/// Central registry of all asset paths used in the app.
/// Prevents typos from hardcoded strings scattered across the codebase.
///
/// USAGE:
/// ```dart
/// Image.asset(AppAssets.logo)
/// Image.asset(AppAssets.logoLight)
/// ```
abstract final class AppAssets {
  AppAssets._(); // Prevent instantiation

  // ==========================================================================
  // BRANDING
  // ==========================================================================

  /// Main app logo (works on both light and dark backgrounds)
  static const String logo = 'assets/branding/Logo.png';

  // ==========================================================================
  // IMAGES (add as needed)
  // ==========================================================================
  // static const String heroBackground = 'assets/images/hero_bg.jpg';
}
