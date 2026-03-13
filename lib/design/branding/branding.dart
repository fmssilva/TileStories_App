/// Branding Domain - Public API
///
/// This barrel file exports all branding components.
/// Prefer the central import (which includes branding) over importing this directly.
///
/// USAGE (preferred — single import for entire design system):
/// ```dart
/// import 'package:grande_panorama_ar/design/design_system.dart';
/// ```
///
/// USAGE (direct branding barrel, if needed):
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
/// - AppName: App name with brand colors (theme-aware)
/// - AppBrand: Combined logo and name
///
library;

// Logo component
export 'app_logo.dart';

// Name component
export 'app_name.dart';

// Combined brand component
export 'app_brand.dart';

// Asset path constants
export 'app_assets.dart';
