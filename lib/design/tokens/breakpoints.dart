import 'package:flutter/material.dart';

/// Design Tokens - Responsive Breakpoints
///
/// Defines screen size categories for responsive layouts.
/// Following Material Design 3 guidelines.
///
/// MATERIAL DESIGN BREAKPOINTS:
/// - Compact (0-599px): Phone portrait
/// - Medium (600-839px): Phone landscape, tablet portrait
/// - Expanded (840-1199px): Tablet landscape, small desktop
/// - Large (1200-1599px): Desktop
/// - Extra Large (1600px+): Large desktop, TV
///
/// WHY BREAKPOINTS?
/// - Adapt layouts to different screen sizes
/// - Optimize information density per device
/// - Provide device-appropriate UI patterns
/// - Ensure usability across all devices
///
/// USAGE GUIDELINES:
/// ✅ DO:
/// ```dart
/// LayoutBuilder(
///   builder: (context, constraints) {
///     if (Breakpoints.isMobile(constraints.maxWidth)) {
///       return MobileLayout();
///     }
///     return DesktopLayout();
///   },
/// )
/// ```
///
/// Or using context extension:
/// ```dart
/// if (context.isMobile) {
///   return MobileLayout();
/// }
/// ```
///
/// ADAPTIVE PATTERNS BY BREAKPOINT:
/// - Mobile: Single column, bottom nav, hamburger menu
/// - Tablet: Two columns (optional), adaptive nav, more spacing
/// - Desktop: Multi-column, side nav, hover states, keyboard focus
class Breakpoints {
  // Prevent instantiation
  Breakpoints._();

  // ==========================================================================
  // MATERIAL DESIGN BREAKPOINTS
  // ==========================================================================
  // Standard breakpoint values following Material Design 3 guidelines

  /// Compact/Mobile breakpoint: 600px
  /// Range: 0-599px
  /// Devices: Phone (portrait), small devices
  /// Layout: Single column, bottom navigation, hamburger menu
  static const double mobile = 600;

  /// Medium/Tablet breakpoint: 840px
  /// Range: 600-839px
  /// Devices: Phone (landscape), tablet (portrait), medium screens
  /// Layout: One or two columns, adaptive navigation
  static const double tablet = 840;

  /// Expanded/Desktop breakpoint: 1200px
  /// Range: 840-1199px
  /// Devices: Tablet (landscape), small desktop, laptop
  /// Layout: Multi-column, side navigation, more density
  static const double desktop = 1200;

  /// Large/Wide breakpoint: 1600px
  /// Range: 1200-1599px
  /// Devices: Large desktop, wide monitors
  /// Layout: Multi-column with sidebars, max content width
  static const double wide = 1600;

  /// Extra large breakpoint: 1920px
  /// Range: 1600+
  /// Devices: Ultra-wide monitors, TV screens
  /// Layout: Multi-column with generous spacing, centered content
  static const double extraWide = 1920;

  // ==========================================================================
  // CUSTOM BREAKPOINTS (Edge Cases)
  // ==========================================================================

  /// Small phone breakpoint: 360px
  /// Devices: Compact phones (e.g., Galaxy Fold closed, iPhone SE)
  /// Note: Ensure UI is usable even at this size
  static const double smallPhone = 360;

  /// Large phone breakpoint: 428px
  /// Devices: Large phones (e.g., iPhone Pro Max, flagship Android)
  static const double largePhone = 428;

  /// Foldable phone (unfolded): 768px
  /// Devices: Foldable phones in tablet mode
  static const double foldable = 768;

  // ==========================================================================
  // BREAKPOINT CHECK METHODS
  // ==========================================================================
  // Helper methods to determine current layout category

  /// Check if current width is mobile (<600px)
  static bool isMobile(double width) => width < mobile;

  /// Check if current width is tablet (600-839px)
  static bool isTablet(double width) => width >= mobile && width < desktop;

  /// Check if current width is desktop (840-1199px)
  static bool isDesktop(double width) => width >= desktop && width < wide;

  /// Check if current width is wide desktop (1200-1599px)
  static bool isWide(double width) => width >= wide && width < extraWide;

  /// Check if current width is extra wide (1600px+)
  static bool isExtraWide(double width) => width >= extraWide;

  /// Check if current width is mobile or tablet (<840px)
  static bool isMobileOrTablet(double width) => width < desktop;

  /// Check if current width is desktop or wider (840px+)
  static bool isDesktopOrWider(double width) => width >= desktop;

  /// Check if current width is tablet or wider (600px+)
  static bool isTabletOrWider(double width) => width >= mobile;

  /// Check if current width is small phone (<360px)
  static bool isSmallPhone(double width) => width < smallPhone;

  /// Check if current width is large phone (428px+)
  static bool isLargePhone(double width) => width >= largePhone;

  // ==========================================================================
  // LAYOUT TYPE
  // ==========================================================================

  /// Get layout type from width
  /// Returns the most appropriate layout category
  static LayoutType getLayoutType(double width) {
    if (width < mobile) return LayoutType.mobile;
    if (width < desktop) return LayoutType.tablet;
    if (width < wide) return LayoutType.desktop;
    if (width < extraWide) return LayoutType.wide;
    return LayoutType.extraWide;
  }

  /// Get simplified layout type (mobile/tablet/desktop only)
  static LayoutType getSimpleLayoutType(double width) {
    if (width < mobile) return LayoutType.mobile;
    if (width < desktop) return LayoutType.tablet;
    return LayoutType.desktop;
  }

  // ==========================================================================
  // COLUMN COUNT HELPERS
  // ==========================================================================
  // Responsive column count based on screen width

  /// Get recommended column count for grid layouts
  /// Returns appropriate number of columns based on screen width
  static int getColumnCount(double width, {int min = 1, int max = 4}) {
    if (width < mobile) return 1; // Mobile: 1 column
    if (width < tablet) return 2; // Small tablet: 2 columns
    if (width < desktop) return 2; // Large tablet: 2-3 columns
    if (width < wide) return 3; // Desktop: 3 columns
    return 4.clamp(min, max); // Wide: 4 columns (respecting max)
  }

  /// Get responsive grid column count for card layouts
  static int getCardColumns(double width) {
    if (width < mobile) return 1;
    if (width < tablet) return 2;
    if (width < desktop) return 2;
    if (width < wide) return 3;
    return 4;
  }
}

/// Layout type categories for responsive design
///
/// Use this enum to switch between different layouts
/// based on screen size.
enum LayoutType {
  /// Mobile layout (< 600px)
  /// Single column, bottom navigation, minimal density
  mobile,

  /// Tablet layout (600-839px)
  /// One or two columns, adaptive navigation
  tablet,

  /// Desktop layout (840-1199px)
  /// Multi-column, side navigation, higher density
  desktop,

  /// Wide desktop layout (1200-1599px)
  /// Multi-column with sidebars, max content width
  wide,

  /// Extra wide layout (1600px+)
  /// Multi-column with generous spacing
  extraWide,
}

/// Extension on LayoutType for convenience methods
extension LayoutTypeExtension on LayoutType {
  /// Check if layout is mobile
  bool get isMobile => this == LayoutType.mobile;

  /// Check if layout is tablet
  bool get isTablet => this == LayoutType.tablet;

  /// Check if layout is desktop or wider
  bool get isDesktop =>
      this == LayoutType.desktop ||
      this == LayoutType.wide ||
      this == LayoutType.extraWide;

  /// Check if layout is wide or extra wide
  bool get isWide => this == LayoutType.wide || this == LayoutType.extraWide;

  /// Get a human-readable name
  String get displayName {
    switch (this) {
      case LayoutType.mobile:
        return 'Mobile';
      case LayoutType.tablet:
        return 'Tablet';
      case LayoutType.desktop:
        return 'Desktop';
      case LayoutType.wide:
        return 'Wide Desktop';
      case LayoutType.extraWide:
        return 'Extra Wide';
    }
  }
}

/// BuildContext extension for breakpoint queries
extension BreakpointContext on BuildContext {
  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if mobile (< 600px)
  bool get isMobile => Breakpoints.isMobile(screenWidth);

  /// Check if tablet (600-839px)
  bool get isTablet => Breakpoints.isTablet(screenWidth);

  /// Check if desktop (≥ 840px)
  bool get isDesktop => Breakpoints.isDesktopOrWider(screenWidth);

  /// Get layout type
  LayoutType get layoutType => Breakpoints.getLayoutType(screenWidth);
}
