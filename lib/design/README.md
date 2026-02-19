# TileStories Design System

A comprehensive, token-based design system for the TileStories application, following Material Design 3 guidelines and 2025 best practices.

## 📐 Architecture

The design system follows a **three-tier token architecture**:

```
Primitives → Semantic → Theme
```

### 1. **Primitive Tokens** (`tokens/primitives/`)
Raw values that form the foundation of the design system.

- **`brand_colors.dart`**: Complete tonal palettes (50-900 scale)
  - Deep Blue (primary): Historical authority
  - Azulejo Blue (secondary): Portuguese heritage
  - Gold (tertiary): Premium storytelling
  - Neutral (utility): Backgrounds and text

### 2. **Semantic Tokens** (`tokens/semantic/`)
Purpose-driven tokens that map primitives to specific use cases.

- **`semantic_colors.dart`**: ThemeExtension for feedback colors
  - Success (green): Confirmations, positive actions
  - Warning (amber): Cautions, alerts
  - Info (blue): Informational messages

### 3. **System Tokens** (`tokens/`)
Structured scales and systems for consistent UI implementation.

| Token File               | Purpose           | Key Features                                          |
| ------------------------ | ----------------- | ----------------------------------------------------- |
| `spacing_tokens.dart`    | Spacing system    | 4px base unit, semantic constants, EdgeInsets presets |
| `typography_tokens.dart` | Typography scale  | Material 3 levels, line heights, letter spacing       |
| `radius_tokens.dart`     | Border radius     | Component-specific shortcuts                          |
| `elevation_tokens.dart`  | Shadow/elevation  | Material 3 levels, interactive state helpers          |
| `breakpoints.dart`       | Responsive layout | Mobile, tablet, desktop, wide breakpoints             |
| `z_index_tokens.dart`    | Layering system   | Six-tier z-index hierarchy                            |

### 4. **Theme Builders** (`theme/`)
Transform tokens into complete Material 3 themes.

- **`color_scheme_builder.dart`**: Tokens → ColorScheme
- **`theme_builder.dart`**: ColorScheme + Tokens → ThemeData
- **`app_theme.dart`**: Simple facade exposing `light()` and `dark()`

### 5. **Utilities** (`theme/`)
Helper extensions and widgets.

- **`theme_extensions.dart`**: Context extensions for easy access
- **`theme_provider.dart`**: Riverpod state management
- **`widgets/theme_switcher.dart`**: UI controls

---

## 🎨 Brand Colors

### Color Philosophy

TileStories brand colors are inspired by:
- **Deep Blue (#1E3A8A)**: Lisbon's monuments and historical authority
- **Gold (#D97706)**: Premium storytelling and warmth
- **Azulejo Blue (#3B82F6)**: Traditional Portuguese ceramic tiles

### Tonal Palettes

Each brand color has a **complete 9-tone palette** (50-900):

```dart
// Deep Blue
BrandColors.deepBlue50   // Lightest (backgrounds)
BrandColors.deepBlue100
...
BrandColors.deepBlue600  // Base brand color
...
BrandColors.deepBlue900  // Darkest (emphasis)

// Gold
BrandColors.gold50       // Lightest
...
BrandColors.gold600      // Base brand color
...
BrandColors.gold900      // Darkest

// Azulejo Blue
BrandColors.azulejoBlue50
...
BrandColors.azulejoBlue500  // Base brand color
...
BrandColors.azulejoBlue900
```

### Semantic Feedback Colors

```dart
// Access via Theme extension
final semanticColors = Theme.of(context).extension<SemanticColors>()!;

// Success (green)
semanticColors.success         // Base
semanticColors.onSuccess       // Foreground
semanticColors.successContainer

// Warning (amber)
semanticColors.warning
semanticColors.onWarning
semanticColors.warningContainer

// Info (blue)
semanticColors.info
semanticColors.onInfo
semanticColors.infoContainer
```

---

## 📏 Spacing System

### Base Unit: 4px

All spacing values are multiples of 4px for visual harmony.

### Spacing Scale

```dart
Spacing.xs   =  4.0   // Extra small (tight gaps)
Spacing.sm   =  8.0   // Small
Spacing.md   = 12.0   // Medium (default)
Spacing.lg   = 16.0   // Large
Spacing.xl   = 20.0   // Extra large
Spacing.xl2  = 24.0   // 2x extra large
Spacing.xl3  = 32.0   // 3x extra large
Spacing.xl4  = 40.0   // 4x extra large
Spacing.xl5  = 48.0   // 5x extra large
Spacing.xl6  = 64.0   // 6x extra large
Spacing.xl7  = 80.0   // 7x extra large
```

### Semantic Constants

```dart
// Named spacing for clarity
Spacing.padding  = 16.0   // Standard padding
Spacing.margin   = 16.0   // Standard margin
Spacing.gap      = 12.0   // Gap between items
```

### EdgeInsets Presets

```dart
// Quick access to common insets
Spacing.insetsButton    // Optimized button padding
Spacing.insetsCard      // Card padding
Spacing.insetsListTile  // List item padding
Spacing.insetsScreen    // Screen/page padding
```

**Usage:**
```dart
Padding(
  padding: Spacing.insetsCard,
  child: YourWidget(),
)
```

---

## ✍️ Typography

### Material 3 Scale

```dart
Typography.displayLarge      // 57px, headline hero
Typography.displayMedium     // 45px
Typography.displaySmall      // 36px

Typography.headlineLarge     // 32px, page titles
Typography.headlineMedium    // 28px
Typography.headlineSmall     // 24px

Typography.titleLarge        // 22px, section headers
Typography.titleMedium       // 16px, card titles
Typography.titleSmall        // 14px, dense titles

Typography.bodyLarge         // 16px, main body text
Typography.bodyMedium        // 14px, secondary text
Typography.bodySmall         // 12px, captions

Typography.labelLarge        // 14px, buttons
Typography.labelMedium       // 12px, chips/tabs
Typography.labelSmall        // 11px, overlines
```

### Building Text Theme

```dart
final textTheme = Typography.buildTextTheme(
  fontFamily: 'Roboto',
  colorScheme: myColorScheme,
);
```

### Font Weights

```dart
Typography.fontWeightLight    = FontWeight.w300
Typography.fontWeightRegular  = FontWeight.w400
Typography.fontWeightMedium   = FontWeight.w500
Typography.fontWeightBold     = FontWeight.w700
```

---

## 🔲 Border Radius

### Radius Scale

```dart
RadiusTokens.none    =  0.0
RadiusTokens.xs      =  4.0
RadiusTokens.sm      =  8.0
RadiusTokens.md      = 12.0   // Default
RadiusTokens.lg      = 16.0
RadiusTokens.xl      = 20.0
RadiusTokens.xl2     = 24.0
RadiusTokens.full    = 9999.0  // Pill shape
```

### Component Shortcuts

```dart
RadiusTokens.buttonRadius      // Optimized for buttons
RadiusTokens.cardRadius        // Cards and containers
RadiusTokens.dialogRadius      // Dialogs and sheets
RadiusTokens.inputRadius       // Text fields
RadiusTokens.chipRadius        // Chips and tags
```

### BorderRadius Getters

```dart
RadiusTokens.mediumBorderRadius     // BorderRadius.circular(md)
RadiusTokens.largeBorderRadius      // BorderRadius.circular(lg)
RadiusTokens.fullBorderRadius       // Pill shape

// Directional
RadiusTokens.topMedium              // Only top corners
RadiusTokens.bottomMedium           // Only bottom corners
RadiusTokens.leftMedium             // Only left corners
RadiusTokens.rightMedium            // Only right corners
```

---

## 🔺 Elevation

### Material 3 Levels

```dart
ElevationTokens.level0  = 0.0    // No elevation
ElevationTokens.level1  = 1.0    // Subtle
ElevationTokens.level2  = 3.0    // Default cards
ElevationTokens.level3  = 6.0    // Raised elements
ElevationTokens.level4  = 8.0    // Dialogs
ElevationTokens.level5  = 12.0   // Navigation drawer
```

### Component Elevations

```dart
ElevationTokens.card         // Default card elevation
ElevationTokens.appBar       // AppBar elevation
ElevationTokens.fab          // Floating action button
ElevationTokens.dialog       // Modal dialogs
ElevationTokens.bottomSheet  // Bottom sheets
ElevationTokens.navDrawer    // Navigation drawer
```

### Interactive States

```dart
// Get elevation for button states
ElevationTokens.getInteractiveElevation(
  isPressed: true,
  isHovered: false,
  isFocused: false,
)
// Returns elevated value when pressed/hovered/focused
```

---

## 📱 Responsive Breakpoints

### Breakpoint Values

```dart
Breakpoints.mobile     =  600   // < 600: Mobile phones
Breakpoints.tablet     =  840   // 600-840: Tablets
Breakpoints.desktop    = 1200   // 840-1200: Small desktops
Breakpoints.wide       = 1600   // 1200-1600: Large desktops
Breakpoints.extraWide  = 1920   // > 1920: Ultra-wide
Breakpoints.foldable   =  360   // Folded devices
```

### Layout Type Enum

```dart
enum LayoutType {
  mobile,     // < 600
  tablet,     // 600-840
  desktop,    // 840-1200
  wide,       // 1200-1600
  extraWide,  // > 1920
}
```

### Helper Methods

```dart
Breakpoints.isMobile(context)      // width < 600
Breakpoints.isTablet(context)      // 600 ≤ width < 840
Breakpoints.isDesktop(context)     // width ≥ 840
Breakpoints.isWide(context)        // width ≥ 1200
Breakpoints.isExtraWide(context)   // width ≥ 1920

// Get current layout type
Breakpoints.getLayoutType(context)  // Returns LayoutType enum

// Column count for grid layouts
Breakpoints.getColumnCount(context) // 1-6 columns based on width
```

---

## 🗂️ Z-Index Layering

### Six-Tier System

```dart
// Base (z=0): Default page content
ZIndexTokens.base         = 0
ZIndexTokens.pageContent  = 0

// Content (z=10-19): Elevated content
ZIndexTokens.content      = 10
ZIndexTokens.card         = 10
ZIndexTokens.tooltip      = 15

// Header (z=20-29): Fixed headers/navigation
ZIndexTokens.header       = 20
ZIndexTokens.appBar       = 20
ZIndexTokens.tabs         = 25

// Floating (z=30-39): Floating elements
ZIndexTokens.floating     = 30
ZIndexTokens.fab          = 30
ZIndexTokens.speedDial    = 35

// Modal (z=40-49): Overlays and dialogs
ZIndexTokens.modal        = 40
ZIndexTokens.dialog       = 40
ZIndexTokens.bottomSheet  = 42
ZIndexTokens.drawer       = 45

// System (z=50+): Critical system UI
ZIndexTokens.system       = 50
ZIndexTokens.snackbar     = 50
ZIndexTokens.notification = 55
```

### Helper Methods

```dart
// Get tier for a component
ZIndexTokens.getTier('dialog')  // Returns LayerTier.modal

enum LayerTier {
  base,     // 0
  content,  // 10
  header,   // 20
  floating, // 30
  modal,    // 40
  system,   // 50
}
```

---

## 🚀 Usage Guide

### Single Import

Import everything from one file:

```dart
import 'package:grande_panorama_ar/design/design_system.dart';
```

### Accessing Tokens

```dart
// Spacing
SizedBox(height: Spacing.lg)
Padding(padding: Spacing.insetsCard)

// Colors
Container(color: BrandColors.deepBlue600)

// Typography
Text('Hello', style: TextStyle(fontSize: Typography.bodyLarge))

// Radius
BorderRadius.circular(RadiusTokens.md)

// Elevation
elevation: ElevationTokens.card

// Breakpoints
if (Breakpoints.isMobile(context)) { ... }

// Z-Index
zIndex: ZIndexTokens.dialog
```

### Accessing Theme

```dart
// Via context (recommended)
context.primary              // ColorScheme.primary
context.textTheme.bodyLarge  // TextStyle
context.success              // Semantic color (green)
context.isMobile             // Responsive helper

// Via Theme.of(context)
final theme = Theme.of(context);
theme.colorScheme.primary
theme.textTheme.bodyLarge

// Via extension
final semantic = Theme.of(context).extension<SemanticColors>()!;
semantic.success
```

### Building Themes

```dart
// In main.dart
MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ThemeMode.system,
)
```

### State Management

```dart
// With Riverpod
final themeMode = ref.watch(themeModeProvider);

// Toggle theme
ref.read(themeModeProvider.notifier).toggle();

// Cycle through modes
ref.read(themeModeProvider.notifier).cycle();
```

---

## 🎯 Best Practices

### ✅ Do

- **Use tokens consistently**: Always reference `Spacing.lg`, never hardcode `16.0`
- **Use semantic colors**: Prefer `context.success` over `Colors.green`
- **Use context extensions**: `context.primary` is cleaner than `Theme.of(context).colorScheme.primary`
- **Use component shortcuts**: `RadiusTokens.cardRadius` over `BorderRadius.circular(12)`
- **Import design_system.dart**: Single import for all design tokens

### ❌ Don't

- **Don't hardcode values**: Never use `16.0`, `Colors.blue`, or `FontSize(14)`
- **Don't use Colors.X directly**: Use theme colors or brand colors instead
- **Don't inline styles**: Create reusable component themes instead
- **Don't skip accessibility**: Ensure proper contrast ratios (use ColorSchemeBuilder validation)
- **Don't break the hierarchy**: Primitives → Semantic → Theme (never skip levels)

---

## 📂 File Structure

```
lib/design/
├── design_system.dart                    # Central export file
├── README.md                              # This file
│
├── tokens/
│   ├── primitives/
│   │   └── brand_colors.dart              # Tonal palettes (50-900)
│   ├── semantic/
│   │   └── semantic_colors.dart           # ThemeExtension (success/warning/info)
│   ├── spacing_tokens.dart                # 4px spacing system
│   ├── typography_tokens.dart             # Material 3 typography
│   ├── radius_tokens.dart                 # Border radius scale
│   ├── elevation_tokens.dart              # Shadow/elevation system
│   ├── breakpoints.dart                   # Responsive breakpoints
│   └── z_index_tokens.dart                # Z-index layering
│
└── theme/
    ├── color_scheme_builder.dart          # Tokens → ColorScheme
    ├── theme_builder.dart                 # ColorScheme → ThemeData
    ├── app_theme.dart                     # Facade (light/dark)
    ├── theme_extensions.dart              # Context utilities
    ├── theme_provider.dart                # Riverpod state
    └── widgets/
        └── theme_switcher.dart            # UI controls
```

---

## 🔧 Maintenance

### Adding a New Color

1. Add to appropriate tonal palette in `brand_colors.dart`
2. Update `color_scheme_builder.dart` if needed
3. Document usage in this README
4. Test in light and dark modes

### Adding a New Token

1. Create in appropriate token file (or create new file)
2. Export from `design_system.dart`
3. Document in this README
4. Update component themes in `theme_builder.dart` if applicable

### Updating Brand Colors

1. Update tonal palettes in `brand_colors.dart`
2. Verify contrast ratios in `color_scheme_builder.dart`
3. Test all screens in light/dark modes
4. Update brand color hex codes in this README

---

## 📚 References

- [Material Design 3 Specification](https://m3.material.io/)
- [Flutter Material 3 Guide](https://docs.flutter.dev/ui/design/material)
- [Design Tokens Specification](https://design-tokens.github.io/community-group/format/)
- [Accessible Color Contrast](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum.html)

---

## 📝 Version History

### v2.0.0 (Current)
- ✅ Complete token-based architecture
- ✅ Tonal color palettes (50-900 scale)
- ✅ Semantic color system
- ✅ Comprehensive component theming
- ✅ Material 3 compliance
- ✅ Full dark mode support
- ✅ Responsive breakpoint system
- ✅ Single import design_system.dart

### v1.0.0 (Deprecated)
- ❌ Mixed color/theme logic
- ❌ No tonal palettes
- ❌ Inline component styling
- ❌ Inconsistent spacing

---

## 🤝 Contributing

When contributing to the design system:

1. **Follow the token hierarchy**: Primitives → Semantic → Theme
2. **Maintain 4px spacing**: All spacing values must be multiples of 4
3. **Test both themes**: Verify in light AND dark modes
4. **Document changes**: Update this README
5. **Use professor-level quality**: Clean, well-commented, idiomatic code

---

**Design System Owner**: TileStories Development Team  
**Last Updated**: 2025  
**Status**: Production Ready ✅
