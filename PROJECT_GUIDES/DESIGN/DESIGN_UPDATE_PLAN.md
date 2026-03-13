# DESIGN_UPDATE_PLAN.md
# TileStories — Stone & Gold Luxury Redesign
> Agent instruction document. Implement each task in order. No new features, no logic changes — visual/style layer only.

---

## SCOPE — What to Touch and What to Leave Alone

### ✅ IN SCOPE — apply full luxury style

| Area                  | Files                                                                                                                                                                                                  |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Home domain           | `lib/domains/home/pages/home_page.dart`, `lib/domains/home/widgets/*.dart`                                                                                                                             |
| Panorama domain       | `lib/domains/panorama/pages/panorama_ar_page.dart`, `lib/domains/panorama/widgets/*.dart`                                                                                                              |
| Layout widgets        | `lib/layout/widgets/*.dart` (`header.dart`, `footer_app.dart`, `footer_browser.dart`, `back_to_top_button.dart`, `breadcrumbs.dart`, `fab_wrapper.dart`, `icons_group.dart`, `vertical_side_bar.dart`) |
| Layout infrastructure | `lib/layout/layout_manager.dart`, `lib/layout/layout_presets.dart`, `lib/layout/layout_slots.dart`                                                                                                     |
| Navigation widgets    | `lib/navigation/widgets/nav_tabs_row.dart`, `lib/navigation/widgets/hamburger/*.dart`                                                                                                                  |
| Navigation config     | `lib/navigation/navConfig/nav_config.dart`, `lib/navigation/navConfig/router_config.dart`                                                                                                              |
| Design tokens         | All files under `lib/design/tokens/`                                                                                                                                                                   |
| Theme                 | `lib/design/theme/app_theme.dart`, `lib/design/theme/theme_extensions.dart`                                                                                                                            |
| New design components | New files under `lib/design/components/`                                                                                                                                                               |
| New layout wrapper    | `lib/design/layout/luxury_scaffold.dart`                                                                                                                                                               |
| New page transition   | `lib/navigation/transitions/luxury_page_transition.dart`                                                                                                                                               |
| Design system barrel  | `lib/design/design_system.dart`                                                                                                                                                                        |

### ❌ OUT OF SCOPE — do not touch

| Area                                                                                                           | Reason                                               |
| -------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------- |
| `lib/navigation/test/**`                                                                                       | Demo/test nav pages — leave as-is                    |
| `lib/domains/home/test/**`                                                                                     | Domain test files                                    |
| `lib/domains/panorama/test/**`                                                                                 | Domain test files                                    |
| All `test/` and `integration_test/` directories                                                                | Tests must stay green                                |
| AR logic (`lib/domains/panorama/ar/`, `lib/domains/panorama/providers/`, `lib/domains/panorama/repositories/`) | No logic changes                                     |
| `lib/main.dart` (except theme/router wiring)                                                                   | Only update `AppTheme.light()/dark()` call if needed |
| `pubspec.yaml` dependencies section                                                                            | Only fonts section changes                           |

---

## 0. REFERENCE SUMMARY

Two HTML prototypes define the new aesthetic:
- **Dark mode** ("Stone & Gold Luxury"): stone/coal backgrounds, gold accents, parchment text
- **Light mode** ("Stone & Gold · Light"): ivory/cream backgrounds, amber-gold accents, ink text

Both share: `Fraunces` serif + `DM Sans` sans-serif, `cubic-bezier(0.16, 1, 0.3, 1)` motion, gold shimmer effects, dot-texture overlay, staggered reveal animations, gold rule dividers, luxury cards.

---

## 1. TYPOGRAPHY

### 1.1 Font strategy — use `google_fonts` package (already in pubspec)
The project already has `google_fonts: ^6.2.1` in `pubspec.yaml` and fonts are currently served via `GoogleFonts.inter()` / `GoogleFonts.playfairDisplay()` in `typography_tokens.dart`. **Do not add font assets to pubspec.yaml.** Do not attempt to bundle variable font `.ttf` files manually — Flutter's pubspec font asset system does not support variable font bracket-notation filenames, and weight interpolation is only guaranteed through the `google_fonts` package.

**Strategy:** Replace `GoogleFonts.inter(...)` → `GoogleFonts.dmSans(...)` and `GoogleFonts.playfairDisplay(...)` → `GoogleFonts.fraunces(...)` throughout `lib/design/tokens/typography_tokens.dart`. No `pubspec.yaml` changes needed.

### 1.2 Update `lib/design/tokens/typography_tokens.dart`

Update the two font family constants:
```dart
static const String defaultFontFamily = 'DM Sans';
static const String displayFontFamily = 'Fraunces';
```

Replace `uiStyle` helper: use `GoogleFonts.dmSans(...)` instead of `GoogleFonts.inter(...)`.
Replace `displayStyle` helper: use `GoogleFonts.fraunces(...)` instead of `GoogleFonts.playfairDisplay(...)`.

For the `displayStyle` helper, add italic support via a separate `displayItalicStyle` helper:
```dart
TextStyle displayItalicStyle({...}) {
  return GoogleFonts.fraunces(..., fontStyle: FontStyle.italic);
}
```

**Updated font size scale** (smaller, more editorial — matches prototypes):
```dart
// Display
static const double displayLarge  = 48.0; // was 57
static const double displayMedium = 38.0; // was 45
static const double displaySmall  = 30.0; // was 36

// Headline
static const double headlineLarge  = 28.0; // was 32
static const double headlineMedium = 24.0; // was 28
static const double headlineSmall  = 20.0; // was 24

// Title — unchanged
static const double titleLarge  = 18.0; // was 22
static const double titleMedium = 16.0; // unchanged
static const double titleSmall  = 14.0; // unchanged

// Body, Label — unchanged
```

**Updated weights per style level:**
```
displayLarge   → Fraunces weight 200 (ultralight)
displayMedium  → Fraunces weight 300 (light)
displaySmall   → Fraunces weight 700 (bold)
headlineLarge  → Fraunces weight 700
headlineMedium → Fraunces weight 700
headlineSmall  → Fraunces weight 300 (light, italic accent via TextSpan)
titleLarge     → Fraunces weight 700
titleMedium    → DM Sans weight 600
titleSmall     → DM Sans weight 500
bodyLarge      → DM Sans weight 400, height: 1.7
bodyMedium     → DM Sans weight 400, height: 1.7
bodySmall      → DM Sans weight 300
labelLarge     → DM Sans weight 500, letterSpacing: 0.06em
labelMedium    → DM Sans weight 500
labelSmall     → DM Sans weight 400, letterSpacing: 0.25em (micro-labels, uppercase)
```

> **Note on existing `context.displayLarge` etc. shortcuts:** These shortcut names in `theme_extensions.dart` stay exactly as-is. They now return Fraunces at new sizes. No renaming needed — just updating the underlying token values.

---

## 2. COLOR TOKENS

### 2.1 Update `lib/design/tokens/primitives/brand_colors.dart`

## 2. COLOR TOKENS

### 2.1 Update `lib/design/tokens/primitives/brand_colors.dart`

**New color role hierarchy (explicit):**
| Role          | Dark theme                    | Light theme            | context.* getter    |
| ------------- | ----------------------------- | ---------------------- | ------------------- |
| **Primary**   | Gold `#F59E0B`                | Amber `#B45309`        | `context.primary`   |
| **Secondary** | Azulejo Blue `#0EA5E9`        | Azulejo Blue `#0EA5E9` | `context.secondary` |
| **Tertiary**  | Deep Blue (demoted) `#1B2D4F` | Deep Blue `#1B2D4F`    | `context.tertiary`  |

Gold is now primary. Azulejo Blue stays secondary. Deep Blue is demoted to tertiary (used for the AR hero card background only — `#1b2d4f → #0d1922` gradient). Keep the `deepBlue` palette in `brand_colors.dart` — do not delete it.

**Add new palettes to `brand_colors.dart`:**

```dart
// Gold (Amber) — THE primary brand color
class GoldColors {
  static const gold50  = Color(0xFFFFFBEB);
  static const gold100 = Color(0xFFFEF3C7);
  static const gold200 = Color(0xFFFDE68A);
  static const gold300 = Color(0xFFFCD34D);
  static const gold400 = Color(0xFFFBBF24);
  static const gold500 = Color(0xFFF59E0B); // dark mode primary
  static const gold600 = Color(0xFFD97706); // light mode accent
  static const gold700 = Color(0xFFB45309); // light mode primary
  static const gold800 = Color(0xFF92400E);
  static const gold900 = Color(0xFF78350F);
}

// Stone (dark surfaces)
class StoneColors {
  static const stone50  = Color(0xFFFAF9F7);
  static const stone100 = Color(0xFFF0E6CC); // parchment text
  static const stone200 = Color(0xFFE8D8B4);
  static const stone700 = Color(0xFF3A2E1A);
  static const stone800 = Color(0xFF1A1510); // dark surface
  static const stone900 = Color(0xFF0E1218); // darkest bg
  static const stone950 = Color(0xFF0A0A0A);
}

// Ivory (light surfaces)
class IvoryColors {
  static const ivory     = Color(0xFFFDFAF4); // main light bg
  static const cream     = Color(0xFFF7F0E0);
  static const warmWhite = Color(0xFFFFFFFF);
  static const goldPale  = Color(0xFFFFFBEB);
  static const goldLight = Color(0xFFFEF3C7);
  static const ink       = Color(0xFF1C1409); // dark text on light
}
```

### 2.2 Update `lib/design/theme/app_theme.dart` — color scheme

**Dark theme (`AppTheme.dark()`):**
```
primary              = GoldColors.gold500   (#F59E0B)
onPrimary            = StoneColors.stone900 (#0E1218)
primaryContainer     = Color(0xFF1A0E00)    // very dark amber tint
onPrimaryContainer   = GoldColors.gold200
secondary            = azulejoBlue500 (#0EA5E9)
onSecondary          = Colors.white
secondaryContainer   = Color(0xFF0B3044)
onSecondaryContainer = azulejoBlue100
tertiary             = deepBlue700 (#1B2D4F)   // deep blue demoted
onTertiary           = Colors.white
surface              = StoneColors.stone800 (#1A1510)
onSurface            = StoneColors.stone100 (#F0E6CC)
surfaceContainerHighest = StoneColors.stone900
onSurfaceVariant     = StoneColors.stone100 @ opacity 0.45
background           = StoneColors.stone900 (#0E1218)
onBackground         = StoneColors.stone100
outline              = GoldColors.gold500 @ opacity 0.15
outlineVariant       = GoldColors.gold500 @ opacity 0.08
shadow               = Colors.black
```

**Light theme (`AppTheme.light()`):**
```
primary              = GoldColors.gold700   (#B45309)
onPrimary            = IvoryColors.warmWhite
primaryContainer     = GoldColors.goldLight (#FEF3C7)
onPrimaryContainer   = IvoryColors.ink
secondary            = azulejoBlue500 (#0EA5E9)
onSecondary          = Colors.white
secondaryContainer   = Color(0xFFDDF4FF)
onSecondaryContainer = Color(0xFF001E2B)
tertiary             = deepBlue700 (#1B2D4F)
onTertiary           = Colors.white
surface              = IvoryColors.ivory    (#FDFAF4)
onSurface            = IvoryColors.ink      (#1C1409)
surfaceContainerHighest = IvoryColors.cream (#F7F0E0)
onSurfaceVariant     = IvoryColors.ink @ opacity 0.45
background           = Color(0xFFFEF9EE)
onBackground         = IvoryColors.ink
outline              = GoldColors.gold700 @ opacity 0.12
outlineVariant       = GoldColors.gold700 @ opacity 0.06
shadow               = IvoryColors.ink
```

### 2.3 Add semantic color context getters to `lib/design/theme/theme_extensions.dart`

Add to the `BuildContext` extension (alongside existing `context.primary`, etc.):
```dart
// Dark/light aware — always use context.isDarkMode (existing getter)
Color get gold       => colorScheme.primary;
Color get goldDim    => colorScheme.primary.withValues(alpha: isDarkMode ? 0.15 : 0.12);
Color get goldGlow   => colorScheme.primary.withValues(alpha: isDarkMode ? 0.08 : 0.06);
Color get goldBorder => colorScheme.primary.withValues(alpha: isDarkMode ? 0.10 : 0.12);
Color get parchment  => isDarkMode ? const Color(0xFFF0E6CC) : const Color(0xFF1C1409);
Color get muted      => (isDarkMode ? const Color(0xFFF0E6CC) : const Color(0xFF1C1409))
                          .withValues(alpha: 0.45);
Color get microLabelColor => colorScheme.primary.withValues(alpha: 0.50);
Color get dotTextureTint  => colorScheme.primary.withValues(alpha: isDarkMode ? 0.035 : 0.025);
Color get cardSurface     => isDarkMode
                               ? Colors.white.withValues(alpha: 0.025)
                               : Colors.white;

// Typography convenience
TextStyle get frauncesDisplay => displaySmall.copyWith(fontStyle: FontStyle.normal);
TextStyle get frauncesItalic  => displaySmall.copyWith(fontStyle: FontStyle.italic);
TextStyle get dmMicroLabel    => labelSmall.copyWith(letterSpacing: 3.5);
```

> `isDarkMode` already exists in `theme_extensions.dart` — use it consistently. Do **not** introduce an `isDark` alias.

---

## 3. BACKGROUNDS & ATMOSPHERE

### 3.1 App-wide background
Handled inside `LuxuryScaffold` (§7 below) — not in `main.dart`. Each screen that uses `LuxuryScaffold` automatically gets the correct gradient per theme.

**Dark:** `RadialGradient(center: Alignment(0.2, -0.6), radius: 1.2, colors: [Color(0xFF1A1208), Color(0xFF0A0A0A)])`
**Light:** `LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFEF9EE), Color(0xFFFDF6E3), Color(0xFFFEF5E0)])`

### 3.2 Add `DotTexture` widget — `lib/design/components/dot_texture.dart`
```dart
// Overlay for all screens — IgnorePointer wrapping CustomPaint
// CustomPainter implementation:
//   override paint(canvas, size):
//     final paint = Paint()..color = color.withValues(alpha: opacity);
//     final spacing = 18.0;
//     for (double x = 0; x < size.width; x += spacing)
//       for (double y = 0; y < size.height; y += spacing)
//         canvas.drawCircle(Offset(x, y), 0.8, paint);
// Parameters: color (Color), opacity (double)
// In usage: DotTexture(color: context.dotTextureTint)
// Note: opacity is already baked into context.dotTextureTint — pass opacity: 1.0
```
Use `const` constructor. Extend `CustomPainter`, implement `shouldRepaint` → `false` (static texture).

### 3.3 Add `GoldAura` widget — `lib/design/components/gold_aura.dart`
```dart
// Bake the glow into a DecoratedBox + IgnorePointer inside a Stack
// DO NOT use BackdropFilter here — aura is a purely additive glow, not a blur
// Implementation:
//   IgnorePointer(
//     child: Align(
//       alignment: alignment,
//       child: SizedBox.square(
//         dimension: size,
//         child: DecoratedBox(
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             gradient: RadialGradient(
//               colors: [context.goldGlow, Colors.transparent],
//             ),
//           ),
//         ),
//       ),
//     ),
//   )
// Parameters: size (double), alignment (Alignment), opacity (double default 1.0)
// Apply opacity via Opacity widget wrapper
```

### 3.4 Screen-level backgrounds
Every screen using `LuxuryScaffold` gets:
```
Stack [
  DecoratedBox(gradient: themeGradient),
  DotTexture(color: context.dotTextureTint),
  GoldAura(size: 320, alignment: Alignment(0.8, -0.8)),    // top-right
  GoldAura(size: 200, alignment: Alignment(-0.8, 0.6), opacity: 0.7), // bottom-left
  // SafeArea > content
]
```

---

## 4. ANIMATION & MOTION TOKENS

### 4.1 Update `lib/design/tokens/animation_tokens.dart`

**Additive changes** — keep all existing tokens (`fast`, `medium`, `slow`, `verySlow`, `easeOut`, `easeIn`, `easeInOut`, `spring`). Add new luxury-specific tokens:

```dart
// Luxury spring curve — matches prototype cubic-bezier(0.16, 1, 0.3, 1)
// Use for: reveal entrances, page transitions, progress bar fill
static const Curve luxurySpring = Cubic(0.16, 1.0, 0.3, 1.0);

// Specific durations for new patterns
static const Duration reveal = Duration(milliseconds: 550); // RevealAnimation
static const Duration page   = Duration(milliseconds: 600); // page transition
static const Duration float  = Duration(seconds: 4);        // SlowFloat
static const Duration bar    = Duration(milliseconds: 1000); // progress bar fill

// Staggered reveal delays (r1–r5)
static const Duration r1 = Duration(milliseconds: 100);
static const Duration r2 = Duration(milliseconds: 200);
static const Duration r3 = Duration(milliseconds: 300);
static const Duration r4 = Duration(milliseconds: 400);
static const Duration r5 = Duration(milliseconds: 500);
```

Do not remove `spring = Curves.elasticOut` — it's still used for AR recognition pulse.

### 4.2 Add `RevealAnimation` widget — `lib/design/components/reveal_animation.dart`
```dart
// StatefulWidget with SingleTickerProviderStateMixin
// On initState: forward AnimationController after delay
// Params: child (Widget), delay (Duration), duration (Duration default AnimationTokens.reveal)
// Animation: SlideTransition(position: Offset(0, 0.045) → Offset.zero)
//            + FadeTransition(opacity: 0→1)
// Both use CurvedAnimation(curve: AnimationTokens.luxurySpring)
// The translate of 0.045 fractional units ≈ 18px on a 400px widget
```

### 4.3 Add `SlowFloat` widget — `lib/design/components/slow_float.dart`
```dart
// StatefulWidget + AnimationController with repeat(reverse: true)
// Duration: AnimationTokens.float (4s), curve: Curves.easeInOut
// Animation: Transform.translate(Offset(0, lerpDouble(0, -8, value)))
// Optional: slight rotation via Transform.rotate (max ±0.035 radians ≈ 2°)
// Used for hero icons on detail/story screens only
```

### 4.4 Screen transition — `lib/navigation/transitions/luxury_page_transition.dart`
Update GoRouter `pageBuilder` for all real routes (not demo/test routes) to use `CustomTransitionPage`.

**Enter animation:** `translateX(+100%) + opacity(0)` → `translateX(0) + opacity(1)`
**Exit animation (outgoing page):** `translateX(0) + scale(1.0)` → `translateX(-30%) + scale(0.94)`

> **⚠️ No blur on exit transition.** `BackdropFilter` during a page transition is a confirmed GPU performance regression on iOS Impeller (frame time ×4). The scale + translate slide is sufficient for the luxury feel. Blur is only acceptable in **static** overlays (modals, bottom sheets, pill buttons — see §5.10).

```dart
// Implementation in LuxuryPageTransition:
// transitionsBuilder: (context, animation, secondaryAnimation, child) {
//   // Enter: slide from right
//   final slide = Tween(begin: const Offset(1.0, 0), end: Offset.zero)
//     .animate(CurvedAnimation(parent: animation, curve: AnimationTokens.luxurySpring));
//   final fade = Tween(begin: 0.0, end: 1.0)
//     .animate(CurvedAnimation(parent: animation, curve: AnimationTokens.luxurySpring));
//   // Exit: scale + slide left (outgoing page shrinks away)
//   final exitSlide = Tween(begin: Offset.zero, end: const Offset(-0.3, 0))
//     .animate(CurvedAnimation(parent: secondaryAnimation, curve: AnimationTokens.luxurySpring));
//   final exitScale = Tween(begin: 1.0, end: 0.94)
//     .animate(CurvedAnimation(parent: secondaryAnimation, curve: AnimationTokens.luxurySpring));
//   return SlideTransition(position: exitSlide,
//     child: ScaleTransition(scale: exitScale,
//       child: FadeTransition(opacity: fade,
//         child: SlideTransition(position: slide, child: child))));
// }
// transitionDuration: AnimationTokens.page (600ms)
```

Apply to: `/` (HomePage) and `/panorama` (PanoramaARPage) route definitions in `router_config.dart`.
Leave all routes under `lib/navigation/test/` using their existing `GoRoute`/`MaterialPage` as-is.

---

## 5. COMPONENT UPDATES

### 5.1 `LuxuryCard` — `lib/design/components/luxury_card.dart`
New base card widget:

**Dark:**
```
background: Colors.white @ 0.025
border: 1px solid gold500@0.10
borderRadius: 16px
hover/press: background → gold500@0.05, border → gold500@0.20
pressable: scale(0.98) on tap, duration 120ms
```
**Light (`IvoryCard`):**
```
background: Colors.white
border: 1px solid gold700@0.12
borderRadius: 16px
shadow: [BoxShadow(0,2,8, ink@0.06), BoxShadow(0,1,2, ink@0.03)]
hover: shadow elevated, border → gold700@0.22, translateY(-2px)
```

### 5.2 `GoldRule` / `GoldDivider` — `lib/design/components/gold_divider.dart`
```dart
// 1px height
// gradient: transparent → goldPrimary@0.3 → transparent (horizontal)
// Use in place of standard Divider()
```

### 5.3 `FilterPill` — `lib/design/components/filter_pill.dart`
```dart
// Inactive dark:   border gold500@0.12, color parchment@0.45, bg transparent
// Active dark:     bg gold500@0.12, border gold500@0.3, color gold500
// Inactive light:  border ink@0.10, color muted, bg white
// Active light:    bg gold500(#F59E0B), border gold500, color white, weight 700
// All: borderRadius 100px, padding 7–8px × 16–18px, font 12px DM Sans 500
// Transition: 200ms ease
```

### 5.4 `GoldShimmerText` — `lib/design/components/gold_shimmer_text.dart`
```dart
// StatefulWidget + SingleTickerProviderStateMixin
// AnimationController(duration: Duration(milliseconds: 3000), vsync: this)..repeat()
// ShaderMask with LinearGradient.createShader(bounds):
//   Animate via begin/end Alignment driven by controller:
//   begin = Alignment(lerpDouble(-2, 2, value), 0)
//   end   = Alignment(lerpDouble(-1, 3, value), 0)
//   stops: [0.0, 0.4, 0.6, 1.0]
//   dark colors:  [gold500, Color(0xFFFCD34D), gold500, gold500]
//   light colors: [gold700, gold500, gold700, gold600]
// Wrap child Text with ShaderMask using above shader
// Typically wraps an italic Fraunces TextSpan — NOT body text
```

### 5.5 `GoldProgressBar` — `lib/design/components/gold_progress_bar.dart`
```dart
// StatefulWidget — animates fill width from 0→value on mount
// AnimationController(duration: AnimationTokens.bar), delayed by 600ms
// CurvedAnimation(curve: AnimationTokens.luxurySpring)
// Rendered as Stack:
//   Container(height: 3, decoration: BoxDecoration(
//     color: isDarkMode ? Colors.white.withValues(alpha:0.06)
//                       : Colors.black.withValues(alpha:0.08),
//     borderRadius: BorderRadius.circular(2)))
//   Positioned fill Container with LinearGradient([context.gold, context.gold.withValues(alpha:0.4)])
//     width = totalWidth * animation.value * targetValue
// Params: value (double 0–1), delay (Duration default 600ms)
```

### 5.6 Update `lib/layout/widgets/footer_app.dart` — luxury bottom nav
Replace the placeholder `BottomNavigationBar` with the new luxury style.

**Dark:**
```
Container height: 80px
background: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [transparent, Color(0xF50E0C08)])
Active nav item:  icon with shadow (color: context.gold, blurRadius: 6),
                  label color: context.gold, DM Sans weight 500, 10px
Inactive nav item: Opacity(0.35), label color: context.parchment, 10px
```
**Light:**
```
Container height: 80px
background: context.surface (ivory) with opacity 0.96
border-top: BorderSide(color: context.goldBorder, width: 1)
Active nav item:  label color: context.gold (gold600 in light), weight 600
Inactive nav item: Opacity(0.35), label color: context.muted
```

**Nav items (4 items):** Home (🏠), Map (🗺️), Saved (📚), Profile (👤)

**Theme switcher:** Do NOT remove the existing `ThemeSwitcher` from the app. Move it to the icons area in the header (`lib/layout/widgets/header.dart` / `icons_group.dart`) and/or keep it accessible via the Profile nav item's screen. The bottom nav itself should not contain the theme switcher — it clutters the mobile nav space.

### 5.7 `GoldAccentLine` — `lib/design/components/gold_accent_line.dart`
```dart
// StatefulWidget — animated width expansion on mount
// AnimationController(duration: Duration(milliseconds: 800))
//   delayed 300ms, curve: AnimationTokens.luxurySpring
// Rendered as AnimatedBuilder > SizedBox(height: 2)
//   width: lerpDouble(0, targetWidth, animation.value) where targetWidth defaults to 56
//   decoration: BoxDecoration(
//     gradient: LinearGradient(colors: [context.gold, context.gold.withValues(alpha:0.2)]),
//     borderRadius: BorderRadius.circular(1))
// Params: targetWidth (double, default 56)
// Used directly under page headings in home and collection screens
```

### 5.8 `MicroLabel` — use `context.dmMicroLabel` text style, not a separate widget
Use `Text('LABEL', style: context.dmMicroLabel.copyWith(color: context.microLabelColor))` directly.
Do **not** create a `MicroLabel` widget class — this is a style application, not a widget abstraction.

### 5.9 Update Primary `FilledButton` style in `app_theme.dart`
```dart
// In ThemeBuilder, update filledButtonTheme:
FilledButtonThemeData(style: FilledButton.styleFrom(
  backgroundColor: colorScheme.primary, // gold500/gold700
  foregroundColor: colorScheme.onPrimary,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
  elevation: 0,
  // pressed feedback handled via AnimatedScale(scale: 0.98) in individual widgets
))
```
Light mode: add `BoxShadow(0, 6, 20, gold700@0.25)` via `shadowColor` + `elevation: 2`.

### 5.10 `PillButton` — for detail screen back/action buttons
```dart
// Used in panorama AR overlay and story detail headers
// ClipRRect(borderRadius: RadiusTokens.radiusFull)
//   BackdropFilter(filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8))  // OK for STATIC overlays
//   Container(
//     padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//     decoration: BoxDecoration(
//       color: isDarkMode ? Color(0x990E0C08)       // rgba(14,12,8,0.6)
//                        : Color(0x26FDFAF4),        // ivory@0.15
//       border: Border.all(color: context.parchment.withValues(alpha: isDarkMode ? 0.10 : 0.20)),
//       borderRadius: RadiusTokens.radiusFull))
//   Text(label, style: context.bodySmall.copyWith(color: context.parchment.withValues(alpha: 0.7)))
// Note: BackdropFilter blur IS acceptable here — PillButton is a static overlay, not an animated widget
```

---

## 6. SCREEN-SPECIFIC UPDATES

**Scope:** Home (`home_page.dart`) and Panorama AR (`panorama_ar_page.dart`) get full content redesign. All other screens in scope get `LuxuryScaffold` wrapper applied (background atmosphere, dot texture, gold aura) without content structure changes — the `LuxuryScaffold` makes even unchanged screens feel on-brand immediately.

### 6.1 `LuxuryScaffold` — `lib/design/layout/luxury_scaffold.dart`
```dart
// ConsumerWidget that wraps any screen body
// Params: child (Widget), showAura (bool default true)
// Builds:
//   Scaffold(
//     backgroundColor: Colors.transparent,
//     body: Stack([
//       _ThemeBackground(),  // RadialGradient dark / LinearGradient light
//       DotTexture(color: context.dotTextureTint),
//       if (showAura) ...[
//         GoldAura(size: 320, alignment: Alignment(0.8, -0.8)),
//         GoldAura(size: 200, alignment: Alignment(-0.8, 0.6), opacity: 0.7),
//       ],
//       SafeArea(child: child),
//     ]))
// _ThemeBackground is a private widget using DecoratedBox with theme-aware gradient
// Context: use this as the top-level wrapper for all in-scope pages
```

### 6.2 Home Screen (`lib/domains/home/pages/home_page.dart`)
Wrap in `LuxuryScaffold`. Replace existing body content:

**Header row (top of screen):**
- Left: `MicroLabel` text `"GOOD AFTERNOON"` (uppercase, DM Sans, `context.dmMicroLabel`, color `context.microLabelColor`) + below it: `RichText` with Fraunces weight 300 28px → `"Explore "` + italic gold `"History"` (use `context.frauncesItalic`) + bold Fraunces 700 block `"Around You"`
- Right: 44×44 circular avatar button (`Container` with `BoxDecoration(shape: BoxShape.circle, color: context.goldDim, border: Border.all(color: context.goldBorder))`) → tapping navigates to profile/settings

**Hero AR CTA card:**
- Replace current hero/feature area
- `GestureDetector` with `AnimatedScale(scale: _pressed ? 0.98 : 1.0)` wrapping:
  - Container: width = full − 40px, height = 180px, `RadiusTokens.heroCardRadius` (20px)
  - Background: `LinearGradient([Color(0xFF1B2D4F), Color(0xFF0D1922)])` — always dark regardless of theme
  - Radial overlay: two `RadialGradient` blended via `Stack` — azure@0.15 at left, gold@0.08 at top-right
  - Decorative tile grid: `GridView` 4-col, 14×14 containers with `Color(context.secondary.withValues(alpha:0.5))`, top-right absolute, opacity 0.35
  - Icon (📷): left center, fontSize 48, opacity 0.3
  - Bottom gradient overlay + text: `"Tap to Activate"` micro-label + `"Scan Azulejo Tiles"` Fraunces 700 22px + `"Point your camera at any tile panel"` DM Sans 12px all in parchment tones
  - On tap: `context.push('/panorama')`

**Gold divider:** `GoldDivider()` between hero card and list section

**Section header:** Row with Fraunces 700 16px `"Recent Discoveries"` + `TextButton` `"View All →"` in `context.gold`

**Discovery cards:** 2 cards using `LuxuryCard`, each row: icon container (52×52 rounded-12, dark gradient bg) + Fraunces title + DM Sans subtitle + gold `›` arrow

**Apply `RevealAnimation`** staggered `r1`–`r5` to: header, hero card, divider+section header, each card row.

**Remove:** Current `IncrementFab` / `increment_fab.dart` widget — replace with `GoldProgressBar` demo widget (progress = 0.73, 6/8 tiles) OR simply remove if not meaningful for Phase 1. Do not add new business logic.

### 6.3 Panorama AR Screen (`lib/domains/panorama/pages/panorama_ar_page.dart`)
Wrap in `LuxuryScaffold(showAura: false)` — no aura behind a live camera feed.

**UI overlay layer** (above the AR camera view, not replacing it):
- Top-left: `PillButton("← Back")` navigating back
- Top-right: `PillButton("🔖")` for save action placeholder
- Bottom panel (discovery card slides up on AR recognition, or placeholder state):
  - Container: `RadiusTokens.radiusTopXl`, `context.cardSurface`, `context.goldBorder` top border 1px
  - Title: Fraunces 700 20px `context.onSurface`
  - Subtitle: DM Sans 11px `context.muted`
  - CTA button: `FilledButton` with gold style per §5.9
- Status/instruction text overlay: DM Sans 12px parchment centered, fades in via `RevealAnimation(delay: r1)`

**Do not touch:** AR detection logic, camera widget, POI providers, POI marker widget internals. Only wrap the screen and restyle the overlay UI layer.

### 6.4 Layout widgets (`lib/layout/widgets/`)

**`header.dart`:** Update styling — apply `context.surface` (or transparent with gold blur) background; nav tabs and app name should use updated theme typography (DM Sans/Fraunces via context shortcuts — no manual font names in widget code).

**`footer_app.dart`:** Full replacement per §5.6 (luxury bottom nav).

**`footer_browser.dart`:** Apply `context.surface`, `context.outline` border, `context.onSurface` / `context.muted` text — no structural changes.

**`back_to_top_button.dart`:** Update to gold-tinted style: `context.gold` icon color, `context.goldDim` background, `context.goldBorder` border, `RadiusTokens.buttonRadius`.

**`breadcrumbs.dart`:** Active crumb: `context.gold` weight 600. Separator: `context.muted`. Inactive: `context.muted`.

**`icons_group.dart`:** Theme switcher button: Keep it here. Style the icon buttons with `context.onSurface` inactive / `context.gold` when toggling.

**`vertical_side_bar.dart`:** Active item: `context.primary` (gold) background dim + gold label. Inactive: `context.muted`.

### 6.5 Navigation widgets (`lib/navigation/widgets/`)

**`nav_tabs_row.dart`:** Active tab: gold underline or gold label color (`context.gold`). Inactive: `context.muted`. Hover: `context.goldDim` background. Dropdown accordions: `context.surface`, `context.goldBorder` border.

**`hamburger/`:** Menu panel: `LuxuryScaffold`-style background or `context.surface` with gold border. Menu items follow same active/inactive pattern as `nav_tabs_row`.

> **`lib/navigation/test/` — zero changes.** The demo pages in this folder must remain untouched.

---

## 7. DESIGN TOKEN FILE CHANGES

### 7.1 `lib/design/tokens/radius_tokens.dart`
**DO NOT change the raw scale values** (`xs=4`, `sm=8`, `md=12`, `lg=16`, etc.) — those are used by many existing components.

**Only update the component aliases** (these are the semantic layer):
```dart
// Update existing alias — remap to lg (16px) instead of md (12px)
// This is a breaking change for any component using RadiusTokens.cardRadius
// Audit all usages before applying — see §10 step 5
static const BorderRadius cardRadius = radiusLg;  // was radiusMd (12) → now radiusLg (16)

// Add new aliases (additive — no breakage)
static const BorderRadius heroCardRadius    = radiusXl;   // 20px — AR scan CTA card
static const BorderRadius gridCellRadius   = radiusSm;   // 8px — icon cells in cards
static const BorderRadius pillButtonRadius = radiusFull; // 100px — pill buttons (already full)
```

> `cardRadius` alias change is a **breaking change**. Before applying: run `grep -r "RadiusTokens.cardRadius"` to find all usages and visually verify each is appropriate at 16px. Components like `snackbarRadius`, `inputRadius`, `chipRadius` use their own aliases and are not affected.

### 7.2 `lib/design/tokens/spacing_tokens.dart`
**Add new semantic aliases** (additive — no breakage):
```dart
static const double headerPaddingH = xl2;  // 24.0 — screen header horizontal padding
static const double itemGap        = xl;   // 10.0... actually use sm (8) or specific value
static const double sectionGap     = 14.0; // between section header & list — add raw value if 14 not in scale
```

> `Spacing.pageHorizontal` **stays at its current value** (= `lg` = 16). Do NOT change or rename it — it's a defined token used in the barrel. The new `headerPaddingH = 24` and screen content padding of 20px are **additional** tokens alongside it. The home page uses `Spacing.headerPaddingH` (24px) for the header and `Spacing.xl` (20px) for content — both are already in the scale.
> `Spacing.cardPadding = 16` already exists — do not redefine it.

### 7.3 `lib/design/tokens/animation_tokens.dart`
Additive additions as described in §4.1. Do not remove any existing tokens.

### 7.4 `lib/design/tokens/elevation_tokens.dart`
Update existing `ElevationTokens.card` alias comment; add:
```dart
// navBar uses 0 elevation — visual depth handled by gradient, not shadow
static const double navBar = 0.0;
```

---

## 8. DESIGN SYSTEM BARREL (`lib/design/design_system.dart`)
Add exports for all new files (create `lib/design/components/` directory first):
```dart
export 'components/dot_texture.dart';
export 'components/gold_aura.dart';
export 'components/reveal_animation.dart';
export 'components/slow_float.dart';
export 'components/luxury_card.dart';
export 'components/gold_divider.dart';
export 'components/filter_pill.dart';
export 'components/gold_shimmer_text.dart';
export 'components/gold_progress_bar.dart';
export 'components/gold_accent_line.dart';
export 'layout/luxury_scaffold.dart';
export 'navigation/transitions/luxury_page_transition.dart';
```
The `luxury_page_transition.dart` export goes here even though the file lives under `lib/navigation/` — add it to the barrel so screens only need `design_system.dart`.

---

## 9. THEME EXTENSIONS — `lib/design/theme/theme_extensions.dart`
Add new getters to the existing `BuildContext` extension. Use `isDarkMode` consistently (already defined):

```dart
// Gold context shortcuts
Color get gold            => colorScheme.primary;
Color get goldDim         => colorScheme.primary.withValues(alpha: isDarkMode ? 0.15 : 0.12);
Color get goldGlow        => colorScheme.primary.withValues(alpha: isDarkMode ? 0.08 : 0.06);
Color get goldBorder      => colorScheme.primary.withValues(alpha: isDarkMode ? 0.10 : 0.12);
Color get parchment       => isDarkMode ? const Color(0xFFF0E6CC) : const Color(0xFF1C1409);
Color get muted           => parchment.withValues(alpha: 0.45);
Color get microLabelColor => colorScheme.primary.withValues(alpha: 0.50);
Color get dotTextureTint  => colorScheme.primary.withValues(alpha: isDarkMode ? 0.035 : 0.025);
Color get cardSurface     => isDarkMode
                               ? Colors.white.withValues(alpha: 0.025)
                               : Colors.white;

// Typography convenience — font family comes from theme (GoogleFonts.fraunces/dmSans)
// These are just shortcuts to existing context.displaySmall etc. with style modifications
TextStyle get frauncesDisplay => displaySmall;
TextStyle get frauncesItalic  => displaySmall.copyWith(fontStyle: FontStyle.italic);
TextStyle get dmMicroLabel    => labelSmall.copyWith(
  letterSpacing: 3.5, fontWeight: FontWeight.w500);
```

> **Do NOT use `.withOpacity()`** — use `.withValues(alpha: x)` which is the correct non-deprecated Flutter API.
> **Do NOT introduce `isDark`** — `isDarkMode` is the existing getter; use it everywhere.

---

## 10. IMPLEMENTATION ORDER

Execute in this exact sequence to avoid broken intermediate states:

1. **Brand colors** — add `GoldColors`, `StoneColors`, `IvoryColors` to `brand_colors.dart` (additive — no breakage)
2. **Animation tokens** — add new tokens to `animation_tokens.dart` (additive)
3. **Typography tokens** — update `typography_tokens.dart` (font swap + size changes)
4. **App theme** — update `app_theme.dart` color scheme + FilledButton style
5. **Radius alias audit** — `grep -r "RadiusTokens.cardRadius"`, review all hits, then update alias in `radius_tokens.dart`
6. **Spacing tokens** — add new aliases (additive)
7. **Theme extensions** — add new context getters
8. **Create `lib/design/components/`** and implement all new files:
   - `dot_texture.dart`
   - `gold_aura.dart`
   - `reveal_animation.dart`
   - `slow_float.dart`
   - `luxury_card.dart`
   - `gold_divider.dart`
   - `filter_pill.dart`
   - `gold_shimmer_text.dart`
   - `gold_progress_bar.dart`
   - `gold_accent_line.dart`
9. **`LuxuryScaffold`** — `lib/design/layout/luxury_scaffold.dart`
10. **Page transition** — `lib/navigation/transitions/luxury_page_transition.dart`; wire into `router_config.dart`
11. **Update barrel** — `design_system.dart` exports
12. **Layout widgets** — update `footer_app.dart`, `header.dart`, `breadcrumbs.dart`, etc. (§6.4)
13. **Navigation widgets** — update `nav_tabs_row.dart`, hamburger (§6.5)
14. **`home_page.dart`** — full redesign per §6.2
15. **`panorama_ar_page.dart`** — wrap + overlay restyle per §6.3
16. **`flutter analyze`** — resolve all issues; run existing tests, confirm zero regressions

---

## 11. CONSTRAINTS (do not violate)

- All color values go through `context.*` getters — never hardcode hex values in widgets
- Use `context.isDarkMode` (never `isDark` alias — it doesn't exist)
- Use `.withValues(alpha: x)` not `.withOpacity(x)` — the latter is deprecated in Flutter 3.x
- All spacing from `SpacingTokens` — no magic numbers in layout code
- All border radii from `RadiusTokens` — no `BorderRadius.circular(13)` style calls
- All animations use tokens from `AnimationTokens` — no `Duration(milliseconds: 237)`
- Every new widget must have `const` constructor where possible
- `BackdropFilter` blur is only permitted in **static** overlays (modals, bottom sheets, pill buttons) — never in animated route transitions or animated list items
- `GoldShimmerText` — used only for the one emotionally charged italic word in a title (e.g. "History", "Galleon") and for rarity/badge indicators. Never on body text
- Fraunces italic — used sparingly: one "magic word" per heading only
- No logic or provider changes — visual layer only
- `lib/navigation/test/` — zero changes
- Existing test suite must remain green after all changes
