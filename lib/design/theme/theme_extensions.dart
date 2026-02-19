import 'package:flutter/material.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing_tokens.dart';
import '../tokens/semantic/semantic_colors.dart';

/// Extensions on BuildContext for convenient theme access
///
/// Provides Tailwind-like developer experience for accessing theme colors,
/// typography, spacing, and responsive breakpoints.
///
/// Usage examples:
/// ```dart
/// // Colors
/// Container(color: context.primary)
/// Text(style: TextStyle(color: context.onSurface))
///
/// // Semantic colors (from extension)
/// Container(color: context.semanticColors.success)
///
/// // Typography
/// Text('Headline', style: context.headlineMedium)
///
/// // Responsive
/// if (context.isMobile) ...
/// padding: EdgeInsets.all(context.isDesktop ? Spacing.xl3 : Spacing.lg)
/// ```
extension ThemeExtensions on BuildContext {
  // ==================== THEME ACCESS ====================

  /// Get the current ThemeData
  ThemeData get theme => Theme.of(this);

  /// Get the current ColorScheme
  ColorScheme get colors => theme.colorScheme;

  /// Get semantic colors extension (success, warning, info)
  SemanticColors get semanticColors =>
      theme.extension<SemanticColors>() ?? SemanticColors.light();

  /// Check if the current theme is dark mode
  bool get isDarkMode => theme.brightness == Brightness.dark;

  /// Check if the current theme is light mode
  bool get isLightMode => theme.brightness == Brightness.light;

  // ==================== COLOR SHORTCUTS ====================

  /// Primary brand color (Deep Blue from logo)
  Color get primary => colors.primary;

  /// Color for text/icons on primary color
  Color get onPrimary => colors.onPrimary;

  /// Secondary brand color (Azulejo Blue from logo)
  Color get secondary => colors.secondary;

  /// Color for text/icons on secondary color
  Color get onSecondary => colors.onSecondary;

  /// Tertiary brand color (Gold from logo)
  Color get tertiary => colors.tertiary;

  /// Color for text/icons on tertiary color
  Color get onTertiary => colors.onTertiary;

  /// Error color
  Color get error => colors.error;

  /// Color for text/icons on error color
  Color get onError => colors.onError;

  /// Background color for the app
  Color get background => colors.surface;

  /// Surface color for cards, sheets, etc.
  Color get surface => colors.surface;

  /// Color for text/icons on surface
  Color get onSurface => colors.onSurface;

  /// Surface container highest (replaces surfaceVariant)
  Color get surfaceContainerHighest => colors.surfaceContainerHighest;

  /// Color for text/icons on surface variant
  Color get onSurfaceVariant => colors.onSurfaceVariant;

  /// Outline color for borders
  Color get outline => colors.outline;

  /// Lighter outline variant
  Color get outlineVariant => colors.outlineVariant;

  // ==================== SEMANTIC COLORS (Shortcuts) ====================

  /// Success color (green) - From SemanticColors extension
  Color get success => semanticColors.success;

  /// Success container color
  Color get successContainer => semanticColors.successContainer;

  /// Text color on success backgrounds
  Color get onSuccess => semanticColors.onSuccess;

  /// Warning color (amber) - From SemanticColors extension
  Color get warning => semanticColors.warning;

  /// Warning container color
  Color get warningContainer => semanticColors.warningContainer;

  /// Text color on warning backgrounds
  Color get onWarning => semanticColors.onWarning;

  /// Info color (blue) - From SemanticColors extension
  Color get info => semanticColors.info;

  /// Info container color
  Color get infoContainer => semanticColors.infoContainer;

  /// Text color on info backgrounds
  Color get onInfo => semanticColors.onInfo;

  // ==================== TEXT STYLES ====================

  /// Display Large (57px) - Largest text style
  TextStyle get displayLarge => theme.textTheme.displayLarge!;

  /// Display Medium (45px)
  TextStyle get displayMedium => theme.textTheme.displayMedium!;

  /// Display Small (36px)
  TextStyle get displaySmall => theme.textTheme.displaySmall!;

  /// Headline Large (32px) - Section headers
  TextStyle get headlineLarge => theme.textTheme.headlineLarge!;

  /// Headline Medium (28px)
  TextStyle get headlineMedium => theme.textTheme.headlineMedium!;

  /// Headline Small (24px)
  TextStyle get headlineSmall => theme.textTheme.headlineSmall!;

  /// Title Large (22px) - Card headers, dialog titles
  TextStyle get titleLarge => theme.textTheme.titleLarge!;

  /// Title Medium (16px) - List item titles
  TextStyle get titleMedium => theme.textTheme.titleMedium!;

  /// Title Small (14px)
  TextStyle get titleSmall => theme.textTheme.titleSmall!;

  /// Body Large (16px) - Main body text
  TextStyle get bodyLarge => theme.textTheme.bodyLarge!;

  /// Body Medium (14px) - Secondary text
  TextStyle get bodyMedium => theme.textTheme.bodyMedium!;

  /// Body Small (12px) - Captions
  TextStyle get bodySmall => theme.textTheme.bodySmall!;

  /// Label Large (14px) - Buttons, tabs
  TextStyle get labelLarge => theme.textTheme.labelLarge!;

  /// Label Medium (12px) - Chips, small buttons
  TextStyle get labelMedium => theme.textTheme.labelMedium!;

  /// Label Small (11px) - Overlines, badges
  TextStyle get labelSmall => theme.textTheme.labelSmall!;

  // ==================== TEXT STYLE UTILITIES ====================

  /// Get text style with muted color (60% opacity)
  /// Useful for secondary/helper text
  TextStyle textMuted(TextStyle baseStyle) {
    return baseStyle.copyWith(
      color: (baseStyle.color ?? onSurface).withAlpha((255 * 0.6).round()),
    );
  }

  /// Get text style with disabled color (38% opacity)
  TextStyle textDisabled(TextStyle baseStyle) {
    return baseStyle.copyWith(
      color: (baseStyle.color ?? onSurface).withAlpha((255 * 0.38).round()),
    );
  }

  // ==================== RESPONSIVE BREAKPOINTS ====================

  /// Get the current screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get the current screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if screen width is mobile (<600px)
  bool get isMobile => Breakpoints.isMobile(screenWidth);

  /// Check if screen width is tablet (600-840px)
  bool get isTablet => Breakpoints.isTablet(screenWidth);

  /// Check if screen width is desktop (840-1200px)
  bool get isDesktop => Breakpoints.isDesktop(screenWidth);

  /// Check if screen width is wide desktop (1200-1600px)
  bool get isWide => Breakpoints.isWide(screenWidth);

  /// Check if screen width is extra wide (>1600px)
  bool get isExtraWide => Breakpoints.isExtraWide(screenWidth);

  /// Get the current layout type
  LayoutType get layoutType => Breakpoints.getLayoutType(screenWidth);

  // ==================== SPACING UTILITIES ====================

  /// Get responsive padding based on screen size
  /// - Mobile: Spacing.lg (16px)
  /// - Tablet: Spacing.xl (20px)
  /// - Desktop: Spacing.xl2 (24px)
  double get responsivePadding {
    if (isMobile) return Spacing.lg;
    if (isTablet) return Spacing.xl;
    return Spacing.xl2;
  }

  /// Get responsive gap based on screen size
  /// - Mobile: Spacing.md (12px)
  /// - Tablet: Spacing.lg (16px)
  /// - Desktop: Spacing.xl (20px)
  double get responsiveGap {
    if (isMobile) return Spacing.md;
    if (isTablet) return Spacing.lg;
    return Spacing.xl;
  }

  /// Get responsive section spacing based on screen size
  /// - Mobile: Spacing.xl3 (32px)
  /// - Tablet: Spacing.xl4 (40px)
  /// - Desktop: Spacing.xl5 (48px)
  double get responsiveSection {
    if (isMobile) return Spacing.xl3;
    if (isTablet) return Spacing.xl4;
    return Spacing.xl5;
  }

  // ==================== UTILITY METHODS ====================

  /// Get border color (outline with opacity)
  Color get borderColor => outline;

  /// Get divider color
  Color get dividerColor => outlineVariant;

  /// Show a snackbar with the app's theme
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    return ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show a themed dialog
  Future<T?> showThemedDialog<T>({
    required Widget child,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: this,
      barrierDismissible: barrierDismissible,
      builder: (context) => child,
    );
  }

  /// Show a themed bottom sheet
  Future<T?> showThemedBottomSheet<T>({
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: this,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Spacing.lg),
        ),
      ),
      builder: (context) => child,
    );
  }
}
