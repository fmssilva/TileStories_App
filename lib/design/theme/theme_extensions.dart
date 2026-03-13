import 'package:flutter/material.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing_tokens.dart';
import '../tokens/radius_tokens.dart';
import '../tokens/semantic/semantic_colors.dart';
import '../layout/responsive_padding.dart';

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

  // ==================== LUXURY GOLD SHORTCUTS ====================
  // Stone & Gold Luxury redesign — context-aware gold palette shortcuts.
  // Always resolve via isDarkMode (existing getter) — never hardcode hex.

  /// Primary gold color — resolves to gold500 (dark) or gold700 (light)
  /// Use for: active tab labels, section headings, CTA text, icons
  Color get gold => colors.primary;

  /// Muted gold for backgrounds and surface highlights
  /// Dark: gold@15%  |  Light: gold@12%
  Color get goldDim =>
      colors.primary.withValues(alpha: isDarkMode ? 0.15 : 0.12);

  /// Very subtle gold glow — for decorative aura/radial effects
  /// Dark: gold@8%  |  Light: gold@6%
  Color get goldGlow =>
      colors.primary.withValues(alpha: isDarkMode ? 0.08 : 0.06);

  /// Gold-tinted border color
  /// Dark: gold@10%  |  Light: gold@12%
  Color get goldBorder =>
      colors.primary.withValues(alpha: isDarkMode ? 0.10 : 0.12);

  /// Parchment text color — adapts to theme
  /// Dark: warm cream #F0E6CC  |  Light: ink #1C1409
  Color get parchment =>
      isDarkMode ? const Color(0xFFF0E6CC) : const Color(0xFF1C1409);

  /// Muted text — parchment at 45% opacity
  Color get muted => parchment.withValues(alpha: 0.45);

  /// Micro-label color — gold at 50% opacity
  /// Use with dmMicroLabel style for UPPERCASE category labels
  Color get microLabelColor => colors.primary.withValues(alpha: 0.50);

  /// Dot texture tint — extremely subtle gold for background texture overlay
  /// Dark: gold@3.5%  |  Light: gold@2.5%
  Color get dotTextureTint =>
      colors.primary.withValues(alpha: isDarkMode ? 0.035 : 0.025);

  /// Card surface color for LuxuryCard
  /// Dark: stone800 at 92%  |  Light: pure white
  Color get cardSurface => isDarkMode
      ? const Color(0xFF1A1510).withValues(alpha: 0.92)
      : Colors.white;

  // ==================== LUXURY TYPOGRAPHY SHORTCUTS ====================
  // These return existing text styles (from buildTextTheme) with modifications.
  // The underlying font (Fraunces / DM Sans) is set in TypographyTokens.

  /// Fraunces display style (normal weight — same as displaySmall)
  TextStyle get frauncesDisplay => displaySmall;

  /// Fraunces italic — for the one "magic word" per heading
  /// Example: "Explore " + italic gold "History" + " Around You"
  TextStyle get frauncesItalic =>
      displaySmall.copyWith(fontStyle: FontStyle.italic);

  /// DM Sans micro-label — UPPERCASE category labels with wide tracking
  /// Usage: Text('LABEL', style: context.dmMicroLabel.copyWith(color: context.microLabelColor))
  TextStyle get dmMicroLabel =>
      labelSmall.copyWith(letterSpacing: 3.5, fontWeight: FontWeight.w500);

  // ==================== TEXT STYLES ====================
  // All text styles fall back to const TextStyle() if the theme
  // unexpectedly returns null (never happens with a properly built TextTheme,
  // but this avoids force-unwrap crashes in tests or unusual configurations).

  /// Display Large (57px) - Largest text style
  TextStyle get displayLarge =>
      theme.textTheme.displayLarge ?? const TextStyle();

  /// Display Medium (45px)
  TextStyle get displayMedium =>
      theme.textTheme.displayMedium ?? const TextStyle();

  /// Display Small (36px)
  TextStyle get displaySmall =>
      theme.textTheme.displaySmall ?? const TextStyle();

  /// Headline Large (32px) - Section headers
  TextStyle get headlineLarge =>
      theme.textTheme.headlineLarge ?? const TextStyle();

  /// Headline Medium (28px)
  TextStyle get headlineMedium =>
      theme.textTheme.headlineMedium ?? const TextStyle();

  /// Headline Small (24px)
  TextStyle get headlineSmall =>
      theme.textTheme.headlineSmall ?? const TextStyle();

  /// Title Large (22px) - Card headers, dialog titles
  TextStyle get titleLarge => theme.textTheme.titleLarge ?? const TextStyle();

  /// Title Medium (16px) - List item titles
  TextStyle get titleMedium => theme.textTheme.titleMedium ?? const TextStyle();

  /// Title Small (14px)
  TextStyle get titleSmall => theme.textTheme.titleSmall ?? const TextStyle();

  /// Body Large (16px) - Main body text
  TextStyle get bodyLarge => theme.textTheme.bodyLarge ?? const TextStyle();

  /// Body Medium (14px) - Secondary text
  TextStyle get bodyMedium => theme.textTheme.bodyMedium ?? const TextStyle();

  /// Body Small (12px) - Captions
  TextStyle get bodySmall => theme.textTheme.bodySmall ?? const TextStyle();

  /// Label Large (14px) - Buttons, tabs
  TextStyle get labelLarge => theme.textTheme.labelLarge ?? const TextStyle();

  /// Label Medium (12px) - Chips, small buttons
  TextStyle get labelMedium => theme.textTheme.labelMedium ?? const TextStyle();

  /// Label Small (11px) - Overlines, badges
  TextStyle get labelSmall => theme.textTheme.labelSmall ?? const TextStyle();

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

  /// Get responsive padding based on screen size.
  /// Delegates to [LayoutConfig.getPaddingForWidth] — single source of truth.
  /// - Mobile (< 600px):   Spacing.lg  (16px)
  /// - Tablet (600-840px): Spacing.xl2 (24px)
  /// - Desktop (840-1600px): Spacing.xl3 (32px)
  /// - Ultra-wide (> 1600px): Spacing.xl5 (48px)
  double get responsivePadding => LayoutConfig.getPaddingForWidth(screenWidth);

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
        borderRadius: RadiusTokens.bottomSheetRadius,
      ),
      builder: (context) => child,
    );
  }
}
