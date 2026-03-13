# Branding Domain

Reusable branding components for the TileStories app.

## Components

### AppLogo
Displays just the TileStories logo.

```dart
// Default size (48x48)
const AppLogo()

// Custom size
AppLogo(size: 64)

// With tap handler
AppLogo(
  size: 48,
  onTap: () => context.go('/'),
)
```

### AppName
Displays "TileStories" with "Tile" in brand blue and "Stories" in brand gold.

```dart
// Default style
const AppName()

// Custom style
AppName(style: theme.textTheme.headlineLarge)

// With tap handler
AppName(onTap: () => context.go('/'))
```

### AppBrand
Displays logo and name together.

```dart
// Default horizontal layout
const AppBrand()

// Vertical layout
AppBrand(direction: Axis.vertical)

// Custom sizes and spacing
AppBrand(
  logoSize: 64,
  spacing: 16,
  direction: Axis.vertical,
)

// With tap handler
AppBrand(onTap: () => context.go('/'))
```

## Usage

Use the central design system import (recommended):
```dart
import 'package:grande_panorama_ar/design/design_system.dart';
```

Or import the branding barrel directly:
```dart
import 'package:grande_panorama_ar/design/branding/branding.dart';
```

## Design System Integration

- **Colors**: Uses `colorScheme.primary` (Deep Blue) and `colorScheme.tertiary` (Gold) — theme-aware, dark mode correct
- **Logo**: Loads from `assets/branding/Logo.png`
- **Typography**: Respects theme text styles
- **Accessibility**: Includes `Semantics(button: true)` when `onTap` is provided

## Examples

### Header with Logo
```dart
AppBar(
  title: const AppBrand(logoSize: 32),
)
```

### Login Screen
```dart
Column(
  children: [
    const AppLogo(size: 80),
    const SizedBox(height: 16),
    const AppName(style: TextStyle(fontSize: 24)),
  ],
)
```

### Footer
```dart
Row(
  children: [
    const AppBrand(logoSize: 24, spacing: 8),
    const Spacer(),
    // Other footer content
  ],
)
```