/// Design Tokens - Elevation Scale
///
/// Consistent elevation (shadow depth) system for layering UI elements.
/// Creates visual hierarchy through depth and shadows.
///
/// MATERIAL 3 ELEVATION LEVELS:
/// Material 3 uses 6 elevation levels (0-5) instead of arbitrary values.
/// Each level represents a specific UI layer in the hierarchy.
///
/// WHY AN ELEVATION SYSTEM?
/// - Creates clear depth hierarchy
/// - Prevents shadow inconsistency
/// - Follows Material Design standards
/// - Improves visual clarity and focus
/// - Reduces cognitive load on developers
///
/// USAGE GUIDELINES:
/// ✅ DO:
/// ```dart
/// Card(elevation: ElevationTokens.level1)
/// Material(elevation: ElevationTokens.level2)
/// ```
///
/// ❌ DON'T:
/// ```dart
/// Card(elevation: 3.5) // Arbitrary values
/// Material(elevation: 17) // Non-standard
/// ```
///
/// ELEVATION REFERENCE:
/// level0 = 0dp  | Flat surface, no shadow
/// level1 = 1dp  | Subtle elevation, resting cards
/// level2 = 3dp  | Raised elements, app bars
/// level3 = 6dp  | Floating elements, FABs
/// level4 = 8dp  | Dialogs, bottom sheets
/// level5 = 12dp | Navigation drawer, modal sheets
///
/// WHEN TO USE EACH LEVEL:
/// - Level 0: Background, flat cards, surfaces flush with background
/// - Level 1: Resting cards, switches, contained buttons
/// - Level 2: Scrolled app bars, search bars, raised cards
/// - Level 3: FABs, snackbars, dropdowns, tooltips
/// - Level 4: Modal dialogs, pickers, bottom sheets
/// - Level 5: Navigation drawer, modal side sheets, large modals
class ElevationTokens {
  // Prevent instantiation
  ElevationTokens._();

  // ==========================================================================
  // MATERIAL 3 ELEVATION LEVELS
  // ==========================================================================
  // Standard elevation values following Material Design 3 specifications

  /// Level 0: No elevation (0dp)
  /// Use for:
  /// - Background surfaces
  /// - Flat cards without shadow
  /// - Elements flush with surface
  /// - Disabled states
  static const double level0 = 0.0;

  /// Level 1: Subtle elevation (1dp)
  /// Use for:
  /// - Resting cards
  /// - Contained buttons (default state)
  /// - Switches
  /// - Chips
  /// - Standard interactive elements
  static const double level1 = 1.0;

  /// Level 2: Raised elevation (3dp)
  /// Use for:
  /// - Scrolled app bars
  /// - Search bars
  /// - Raised cards (hover state)
  /// - Tabs
  /// - Segmented buttons (selected)
  static const double level2 = 3.0;

  /// Level 3: Floating elevation (6dp)
  /// Use for:
  /// - FABs (Floating Action Buttons)
  /// - Extended FABs
  /// - Dropdowns
  /// - Menus
  /// - Tooltips
  /// - Snackbars
  static const double level3 = 6.0;

  /// Level 4: Modal elevation (8dp)
  /// Use for:
  /// - Dialogs
  /// - Pickers (date, time)
  /// - Bottom sheets (modal)
  /// - Standard modals
  static const double level4 = 8.0;

  /// Level 5: High elevation (12dp)
  /// Use for:
  /// - Navigation drawer
  /// - Modal side sheets
  /// - Large modals
  /// - Top-level overlays
  static const double level5 = 12.0;

  // ==========================================================================
  // COMPONENT-SPECIFIC ELEVATIONS
  // ==========================================================================
  // Semantic elevation names for common components
  // Makes code more readable and intention-clear

  /// Card elevation (default resting state)
  /// Value: 1dp (level1)
  static const double card = level1;

  /// Card elevation (hover state)
  /// Value: 3dp (level2)
  static const double cardHover = level2;

  /// Navigation bar elevation
  /// Value: 0dp (level0) — visual depth handled by gradient, not shadow
  static const double navBar = level0;

  /// App bar elevation (default)
  /// Value: 0dp (level0) - Material 3 prefers flat app bars
  static const double appBar = level0;

  /// App bar elevation (scrolled/elevated state)
  /// Value: 3dp (level2)
  static const double appBarScrolled = level2;

  /// Button elevation (default contained button)
  /// Value: 0dp (level0) - Material 3 uses flat buttons by default
  static const double button = level0;

  /// Button elevation (hover state)
  /// Value: 1dp (level1)
  static const double buttonHover = level1;

  /// Button elevation (pressed state)
  /// Value: 0dp (level0)
  static const double buttonPressed = level0;

  /// FAB (Floating Action Button) elevation
  /// Value: 6dp (level3)
  static const double fab = level3;

  /// FAB elevation (hover state)
  /// Value: 8dp (level4)
  static const double fabHover = level4;

  /// FAB elevation (pressed state)
  /// Value: 6dp (level3)
  static const double fabPressed = level3;

  /// Dialog elevation
  /// Value: 8dp (level4)
  static const double dialog = level4;

  /// Bottom sheet elevation (modal)
  /// Value: 8dp (level4)
  static const double bottomSheet = level4;

  /// Bottom sheet elevation (persistent/standard)
  /// Value: 1dp (level1)
  static const double bottomSheetPersistent = level1;

  /// Navigation drawer elevation
  /// Value: 12dp (level5)
  static const double navigationDrawer = level5;

  /// Dropdown menu elevation
  /// Value: 6dp (level3)
  static const double dropdown = level3;

  /// Tooltip elevation
  /// Value: 6dp (level3)
  static const double tooltip = level3;

  /// Snackbar elevation
  /// Value: 6dp (level3)
  static const double snackbar = level3;

  /// Search bar elevation (default)
  /// Value: 3dp (level2)
  static const double searchBar = level2;

  /// Modal scrim overlay (not elevation, but z-index layering)
  /// Value: 8dp (level4)
  static const double modalOverlay = level4;

  /// Navigation rail elevation
  /// Value: 0dp (level0)
  static const double navigationRail = level0;

  /// Bottom navigation bar elevation
  /// Value: 3dp (level2)
  static const double bottomNavigation = level2;

  /// Top app bar (fixed)
  /// Value: 0dp (level0) - Modern flat design
  static const double topAppBar = level0;

  /// Banner elevation
  /// Value: 0dp (level0)
  static const double banner = level0;

  /// Chip elevation
  /// Value: 0dp (level0)
  static const double chip = level0;

  /// List item elevation (default)
  /// Value: 0dp (level0)
  static const double listItem = level0;

  /// List item elevation (hover)
  /// Value: 1dp (level1)
  static const double listItemHover = level1;

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  /// Get elevation for interactive state
  ///
  /// Intended for use in [StatefulWidget]s that track hover/press state via
  /// [MouseRegion] + [GestureDetector] or [InkWell.onHover].
  ///
  /// Both [isHovered] and [isPressed] are `required` so the call site is
  /// explicit about the component's current state — no silent defaults.
  ///
  /// Example:
  /// ```dart
  /// elevation: ElevationTokens.getInteractiveElevation(
  ///   isHovered: _hovered,
  ///   isPressed: _pressed,
  /// ),
  /// ```
  static double getInteractiveElevation({
    required bool isHovered,
    required bool isPressed,
    double defaultElevation = level1,
    double hoverElevation = level2,
    double pressedElevation = level0,
  }) {
    if (isPressed) return pressedElevation;
    if (isHovered) return hoverElevation;
    return defaultElevation;
  }

  /// Get FAB elevation for state
  static double getFabElevation({
    required bool isHovered,
    required bool isPressed,
  }) {
    return getInteractiveElevation(
      isHovered: isHovered,
      isPressed: isPressed,
      defaultElevation: fab,
      hoverElevation: fabHover,
      pressedElevation: fabPressed,
    );
  }

  /// Get card elevation for state
  static double getCardElevation({
    required bool isHovered,
    required bool isPressed,
  }) {
    return getInteractiveElevation(
      isHovered: isHovered,
      isPressed: isPressed,
      defaultElevation: card,
      hoverElevation: cardHover,
      pressedElevation: card,
    );
  }

  /// Get button elevation for state
  static double getButtonElevation({
    required bool isHovered,
    required bool isPressed,
  }) {
    return getInteractiveElevation(
      isHovered: isHovered,
      isPressed: isPressed,
      defaultElevation: button,
      hoverElevation: buttonHover,
      pressedElevation: buttonPressed,
    );
  }
}
