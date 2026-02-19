/// Branding Domain - Public API
///
/// This barrel file exports all branding components.
/// Import this single file instead of individual modules.
///
/// USAGE:
/// ```dart
/// import 'package:grande_panorama_ar/design/branding/branding.dart';
///
/// // Now you have access to:
/// // - AppLogo: Just the logo
/// // - AppName: Just the app name ("Tile" blue + "Stories" gold)
/// // - AppBrand: Logo + name combined
/// ```
///
/// COMPONENTS:
/// - AppLogo: Logo widget with size and tap support
/// - AppName: App name with brand colors
/// - AppBrand: Combined logo and name
///
library;

// Logo component
export 'app_logo.dart';

// Name component
export 'app_name.dart';

// Combined brand component
export 'app_brand.dart';
