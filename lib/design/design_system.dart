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

// Animation durations and curves
export 'tokens/animation_tokens.dart';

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

// -------------------- Branding Components --------------------
// App logo, app name, and combined brand widget
export 'branding/branding.dart';

// -------------------- Design Components --------------------
// Zoom system — moved to lib/utils/zoom. Re-exported here for backwards
// compatibility so existing imports like `design_system.dart` still work.
export '../utils/zoom/zoom_state.dart';
export '../utils/zoom/zoom_controller.dart';
export '../utils/zoom/zoom_gesture_detector.dart';
export '../utils/zoom/zoomable_view.dart';
// Legacy shim (kept for backwards compatibility — delegates to ZoomableView)
export '../utils/zoom/zoomable_image.dart';

// Layout components for responsive constraints
export 'layout/max_width_box.dart'; // Atomic: width constraint
export 'layout/centered_content.dart'; // Atomic: centering
export 'layout/responsive_padding.dart'; // Atomic: responsive padding
export 'layout/responsive_container.dart'; // Convenience wrapper

// -------------------- Luxury Components --------------------
// Subtle dot-grid texture overlay (IgnorePointer + CustomPaint)
export 'components/dot_texture.dart';

// Radial gradient gold aura glow (decorative, pointer-transparent)
export 'components/gold_aura.dart';

// Staggered reveal animation (fade + slide, respects disableAnimations)
export 'components/reveal_animation.dart';

// Gentle vertical float loop (4s repeat, used for hero icons)
export 'components/slow_float.dart';

// Interactive card with hover/press states (dark/light variants)
export 'components/luxury_card.dart';

// 1px horizontal gold gradient divider
export 'components/gold_divider.dart';

// Active/inactive filter pill (radiusFull, gold/muted colors)
export 'components/filter_pill.dart';

// Animated shimmer sweep on text (Fraunces headings)
export 'components/gold_shimmer_text.dart';

// Animated gold progress bar with luxurySpring curve
export 'components/gold_progress_bar.dart';

// Expanding gold accent line (section title underline)
export 'components/gold_accent_line.dart';

// Frosted-glass pill button (static overlay use only)
export 'components/pill_button.dart';

// -------------------- Luxury Layout --------------------
// Full-page scaffold: gradient bg + dot texture + gold aura
export 'layout/luxury_scaffold.dart';

// -------------------- Page Transitions --------------------
// go_router CustomTransitionPage: slide + fade enter, scale + slide exit
export '../navigation/transitions/luxury_page_transition.dart';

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
//   ├── animation_tokens.dart  → Standard durations and curves
//   └── z_index_tokens.dart    → Z-index layering (ZLayering constants)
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
