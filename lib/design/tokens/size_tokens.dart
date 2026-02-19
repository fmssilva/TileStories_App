/// Design Tokens - Size Constants
///
/// Standard sizes for UI components following Material Design 3 guidelines.
/// Use these instead of hardcoded pixel values for consistency.
///
/// USAGE GUIDELINES:
/// ✅ DO:
/// ```dart
/// Icon(Icons.home, size: SizeTokens.iconMd)
/// Container(width: SizeTokens.sidebarWidth)
/// SizedBox(height: SizeTokens.tapTarget)
/// ```
///
/// ❌ DON'T:
/// ```dart
/// Icon(Icons.home, size: 24) // Hardcoded
/// Container(width: 280) // Hardcoded
/// ```
library;

/// Size constants for UI components
class SizeTokens {
  SizeTokens._(); // Prevent instantiation

  // ==========================================================================
  // ICON SIZES
  // ==========================================================================

  /// Extra small icon: 16px
  /// Use for: Inline icons in text, small indicators
  static const double iconXs = 16.0;

  /// Small icon: 20px
  /// Use for: Compact UI, list item icons
  static const double iconSm = 20.0;

  /// Medium icon: 24px (Material Design standard)
  /// Use for: Default icon size, buttons, app bars
  static const double iconMd = 24.0;

  /// Large icon: 32px
  /// Use for: Prominent icons, navigation items, headers
  static const double iconLg = 32.0;

  /// Extra large icon: 48px
  /// Use for: Feature icons, large buttons, hero sections
  static const double iconXl = 48.0;

  /// 2X Extra large icon: 64px
  /// Use for: Landing pages, splash screens, empty states
  static const double iconXl2 = 64.0;

  // ==========================================================================
  // LOGO SIZES
  // ==========================================================================

  /// Small logo: 32px
  /// Use for: Compact headers, mobile navigation
  static const double logoSm = 32.0;

  /// Medium logo: 40px (default for app bar)
  /// Use for: Standard app bar logo
  static const double logoMd = 40.0;

  /// Large logo: 48px
  /// Use for: Desktop headers, prominent branding
  static const double logoLg = 48.0;

  /// Extra large logo: 64px
  /// Use for: Landing pages, auth screens
  static const double logoXl = 64.0;

  /// 2X Extra large logo: 80px
  /// Use for: Hero sections, splash screens
  static const double logoXl2 = 80.0;

  // ==========================================================================
  // COMPONENT SIZES
  // ==========================================================================

  /// Minimum tap target size: 48px (Material Design accessibility guideline)
  /// Use for: Interactive elements to ensure easy tapping
  static const double tapTarget = 48.0;

  /// Small tap target: 40px
  /// Use for: Compact interactive elements (use sparingly)
  static const double tapTargetSm = 40.0;

  /// Large tap target: 56px
  /// Use for: Prominent buttons, important actions
  static const double tapTargetLg = 56.0;

  /// FAB size: 56px (Material Design standard)
  /// Floating Action Button standard size
  static const double fabSize = 56.0;

  /// Small FAB size: 40px
  /// Use for: Secondary floating actions
  static const double fabSizeSm = 40.0;

  /// Large FAB size: 96px
  /// Use for: Extended FAB with text
  static const double fabSizeLg = 96.0;

  // ==========================================================================
  // NAVIGATION SIZES
  // ==========================================================================

  /// Mobile drawer width: 304px (Material Design guideline)
  /// Standard width for navigation drawer on mobile
  static const double drawerWidth = 304.0;

  /// Desktop sidebar width: 280px
  /// Fixed width for persistent navigation sidebar
  static const double sidebarWidth = 280.0;

  /// Compact sidebar width: 72px
  /// Collapsed sidebar with icons only (future feature)
  static const double sidebarWidthCompact = 72.0;

  /// Rail width: 80px (Material Design NavigationRail)
  /// Alternative to sidebar for tablet/desktop
  static const double railWidth = 80.0;

  /// App bar height mobile: 56px
  /// Standard app bar height on mobile (Material Design)
  static const double appBarHeightMobile = 56.0;

  /// App bar height desktop: 64px
  /// Standard app bar height on desktop (Material Design)
  static const double appBarHeightDesktop = 64.0;

  /// Bottom nav bar height: 56px
  /// Standard height for bottom navigation (Material Design)
  static const double bottomNavHeight = 56.0;

  /// Tab bar height: 48px
  /// Standard height for tab bars (Material Design)
  static const double tabBarHeight = 48.0;

  // ==========================================================================
  // CARD & CONTAINER SIZES
  // ==========================================================================

  /// Small card height: 120px
  /// Use for: Compact cards, list items
  static const double cardHeightSm = 120.0;

  /// Medium card height: 200px
  /// Use for: Standard cards with image and text
  static const double cardHeightMd = 200.0;

  /// Large card height: 300px
  /// Use for: Feature cards, hero cards
  static const double cardHeightLg = 300.0;

  /// Avatar size small: 32px
  /// Use for: List items, compact UI
  static const double avatarSm = 32.0;

  /// Avatar size medium: 40px
  /// Use for: Standard avatars, profile icons
  static const double avatarMd = 40.0;

  /// Avatar size large: 56px
  /// Use for: Profile pages, prominent avatars
  static const double avatarLg = 56.0;

  /// Avatar size extra large: 96px
  /// Use for: Profile headers, account pages
  static const double avatarXl = 96.0;

  // ==========================================================================
  // BORDER RADIUS (for reference, also in radius_tokens.dart)
  // ==========================================================================

  /// Border radius for rounded corners: 24px
  /// Use for: Rounded sheets, modals
  static const double radiusRounded = 24.0;
}
