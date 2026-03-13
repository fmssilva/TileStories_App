# Design System — Roadmap

Future enhancements for the TileStories design system.
Items are grouped by theme and prioritized by value vs. effort.

---

## 1. Adaptive Layout

- **AdaptiveScaffold**: Scaffold that switches navigation pattern based on breakpoints
  - Mobile (< 600px): BottomNavigationBar
  - Tablet (600–1199px): NavigationRail
  - Desktop (≥ 1200px): NavigationDrawer (persistent)
- **Breakpoint-aware layout**: Centralized scaffold logic using `LayoutType` enum already defined in `breakpoints.dart`

## 2. Density Scaling

- **DensityProvider** (Riverpod): compact / comfortable / spacious presets
  - Multiplies `Spacing.*` tokens by a factor (0.75 / 1.0 / 1.25)
  - Integrates with Material `VisualDensity` for component density
  - Typography density: scale font sizes with density factor

## 3. Design System Adoption

- Replace hardcoded icon sizes (`size: 32`) with `SizeTokens.iconLg`
- Replace hardcoded avatar sizes with `SizeTokens.avatarMd`, etc.
- Start using `ResponsiveContainer` from `layout/responsive_container.dart` across pages

## 4. Animated Theme Switching

- Use `AnimatedTheme` for smooth light ↔ dark cross-fade transitions
- Or: Riverpod + `AnimationController` for a custom cross-fade overlay

## 5. Design System Components (design/components/)

When enough common patterns emerge, consider:
- `AppCard` — token-based padding, radius, elevation
- `AppButton` — primary/secondary/ghost with loading state
- `StatusChip` — success/warning/error/info chip using semantic colors

---

*Items are tracked here because they require design decisions beyond the current scope.*
*The current design system is production-ready — these are enhancements for future sprints.*
