// ================================================================
// Design System - Central Export File
// ================================================================
//
// This file provides a single import point for the entire TileStories
// design system. Import this file to access all tokens, theme builders,
// and utility extensions.
//
// Usage:
//   import 'package:grande_panorama_ar/design/design_system.dart';
//
// Then access via:
//   - BrandColors.deepBlue500
//   - Spacing.lg
//   - Typography.bodyLarge
//   - RadiusTokens.medium
//   - ElevationTokens.level2
//   - Breakpoints.tablet
//   - ZIndexTokens.modal
//   - AppTheme.light() / AppTheme.dark()
//   - context.primary / context.textTheme.bodyLarge
//   - context.isMobile / context.isTablet
//
// ================================================================

// -------------------- Primitive Tokens --------------------
// Core brand color palettes (tonal scales 50-900)
export 'tokens/primitives/brand_colors.dart';

// -------------------- Semantic Tokens --------------------
// Semantic feedback colors (success, warning, info)
export 'tokens/semantic/semantic_colors.dart';

// -------------------- Design Tokens --------------------
// Spacing system (4px base unit)
export 'tokens/spacing_tokens.dart';

// Typography scale (Material 3)
export 'tokens/typography_tokens.dart';

// Border radius scale
export 'tokens/radius_tokens.dart';

// Elevation/shadow system
export 'tokens/elevation_tokens.dart';

// Responsive breakpoints
export 'tokens/breakpoints.dart';

// Z-index layering system
export 'tokens/z_index_tokens.dart';

// Layout max-width constants
export 'tokens/layout_tokens.dart';

// Component size constants (icons, navigation, tap targets)
export 'tokens/size_tokens.dart';

// -------------------- Theme System --------------------
// ColorScheme builder for light/dark modes
export 'theme/color_scheme_builder.dart';

// Complete ThemeData builder
export 'theme/theme_builder.dart';

// App theme facade (light() and dark() methods)
export 'theme/app_theme.dart';

// Theme extensions for convenient context access
export 'theme/theme_extensions.dart';

// Theme mode state management (Riverpod)
export 'theme/theme_provider.dart';

// Theme switcher UI widgets
export 'theme/widgets/theme_switcher.dart';

// -------------------- Design Components --------------------
// Zoom components for hybrid zoom strategy
export 'zoom/pinch_zoom_wrapper.dart'; // Full-page transform zoom
export 'zoom/zoomable_image.dart'; // PhotoView wrapper for images

// Layout components for responsive constraints
export 'layout/max_width_box.dart'; // Atomic: width constraint
export 'layout/centered_content.dart'; // Atomic: centering
export 'layout/responsive_padding.dart'; // Atomic: responsive padding
export 'layout/responsive_container.dart'; // Convenience wrapper

// ================================================================
// Design System Architecture
// ================================================================
//
// Tokens (Primitive Layer)
//   └── brand_colors.dart      → Core brand color palettes
//
// Tokens (Semantic Layer)
//   └── semantic_colors.dart   → ThemeExtension for feedback colors
//
// Tokens (System Layer)
//   ├── spacing_tokens.dart    → Consistent spacing system
//   ├── typography_tokens.dart → Font sizes, weights, line heights
//   ├── radius_tokens.dart     → Border radius scale
//   ├── elevation_tokens.dart  → Shadow/elevation system
//   ├── breakpoints.dart       → Responsive breakpoints
//   └── z_index_tokens.dart    → Z-index layering
//
// Theme Builders
//   ├── color_scheme_builder.dart → Tokens → Material 3 ColorScheme
//   └── theme_builder.dart         → ColorScheme + Tokens → ThemeData
//
// Theme Interface
//   ├── app_theme.dart         → Clean facade (light/dark)
//   ├── theme_extensions.dart  → Context utilities
//   ├── theme_provider.dart    → State management
//   └── widgets/
//       └── theme_switcher.dart → UI controls
//
// ================================================================
