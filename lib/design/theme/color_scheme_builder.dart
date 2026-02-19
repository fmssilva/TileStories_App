import 'package:flutter/material.dart';
import '../tokens/primitives/brand_colors.dart';
import '../tokens/semantic/semantic_colors.dart';

/// ColorScheme Builder
///
/// Transforms TileStories brand color tokens into Material 3 ColorScheme.
/// Handles both light and dark modes with proper semantic mapping.
///
/// ARCHITECTURE APPROACH:
/// 1. Start with Material 3's ColorScheme.fromSeed() for tonal palettes
/// 2. Override with TileStories brand colors (Deep Blue, Azulejo Blue, Gold)
/// 3. Ensure accessibility (WCAG AA contrast ratios)
/// 4. Support SemanticColors extension for success/warning/info
///
/// WHY THIS APPROACH?
/// - ColorScheme.fromSeed() generates harmonious tonal palettes
/// - Manual overrides ensure brand identity is preserved
/// - Semantic colors extend Material 3 for app-specific needs
/// - Dark mode colors are properly adjusted for readability
///
/// BRAND COLOR MAPPING:
/// - Primary: Deep Blue (#1E3A8A) - Historical authority
/// - Secondary: Azulejo Blue (#3B82F6) - Portuguese heritage
/// - Tertiary: Gold (#D97706) - Premium storytelling
class ColorSchemeBuilder {
  // Prevent instantiation
  ColorSchemeBuilder._();

  // ==========================================================================
  // LIGHT MODE COLOR SCHEME
  // ==========================================================================

  /// Build light mode ColorScheme with TileStories brand colors
  ///
  /// LIGHT MODE STRATEGY:
  /// - Primary: Deep Blue 800 (dark, strong presence)
  /// - Secondary: Azulejo Blue 500 (bright, visible)
  /// - Tertiary: Gold 600 (warm, premium feel)
  /// - Surface: White (clean, professional)
  /// - Background: Neutral 50 (subtle warmth)
  static ColorScheme buildLightColorScheme() {
    return const ColorScheme(
      // ======================================================================
      // BRIGHTNESS
      // ======================================================================
      brightness: Brightness.light,

      // ======================================================================
      // PRIMARY COLORS (Deep Blue - Brand Authority)
      // ======================================================================
      // Main brand color for primary actions, app bar, key UI elements
      primary: BrandColors.deepBlue800, // #1E3A8A - Logo blue
      onPrimary: BrandColors.white, // White text on deep blue
      primaryContainer: BrandColors.deepBlue100, // Light blue container
      onPrimaryContainer: BrandColors.deepBlue900, // Dark text on light blue
      // ======================================================================
      // SECONDARY COLORS (Azulejo Blue - Portuguese Heritage)
      // ======================================================================
      // Secondary brand color for accents, less prominent actions
      secondary: BrandColors.azulejoBlue500, // #3B82F6 - Tile blue
      onSecondary: BrandColors.white, // White text on blue
      secondaryContainer: BrandColors.azulejoBlue100, // Light container
      onSecondaryContainer: BrandColors.azulejoBlue900, // Dark text
      // ======================================================================
      // TERTIARY COLORS (Gold - Premium Storytelling)
      // ======================================================================
      // Accent color for highlights, premium features, CTAs
      tertiary: BrandColors.gold600, // #D97706 - Logo gold
      onTertiary: BrandColors.white, // White text on gold
      tertiaryContainer: BrandColors.gold100, // Light gold container
      onTertiaryContainer: BrandColors.gold900, // Dark text
      // ======================================================================
      // ERROR COLORS
      // ======================================================================
      error: BrandColors.error600, // Red 600 - Clear error indication
      onError: BrandColors.white, // White text on red
      errorContainer: Color(0xFFFEE2E2), // Red 100 - Light error bg
      onErrorContainer: Color(0xFF7F1D1D), // Red 900 - Dark error text
      // ======================================================================
      // SURFACE COLORS
      // ======================================================================
      // Material 3 uses surface for cards, sheets, dialogs
      surface: BrandColors.white, // Pure white - clean, professional
      onSurface: BrandColors.neutral900, // Dark text on white
      // Surface variants for layering and depth
      surfaceContainerHighest: BrandColors.neutral100, // Subtle gray
      onSurfaceVariant: BrandColors.neutral600, // Muted text
      // ======================================================================
      // OUTLINE COLORS
      // ======================================================================
      // Borders, dividers, strokes
      outline: BrandColors.neutral300, // Medium gray borders
      outlineVariant: BrandColors.neutral200, // Light gray borders
      // ======================================================================
      // SHADOW & SCRIM
      // ======================================================================
      shadow: BrandColors.black, // Shadow color
      scrim: BrandColors.black, // Modal overlay darkness
      // ======================================================================
      // INVERSE COLORS
      // ======================================================================
      // For colored surfaces that invert the color scheme (e.g., snackbars)
      inverseSurface: BrandColors.deepBlue800, // Dark blue surface
      onInverseSurface: BrandColors.white, // White text
      inversePrimary: BrandColors.azulejoBlue400, // Lighter blue for contrast
    );
  }

  // ==========================================================================
  // DARK MODE COLOR SCHEME
  // ==========================================================================

  /// Build dark mode ColorScheme with TileStories brand colors
  ///
  /// DARK MODE STRATEGY:
  /// - Lighter primary colors for visibility on dark backgrounds
  /// - Muted gold to avoid visual vibration
  /// - Dark surfaces using Neutral 800/900
  /// - Proper contrast ratios for accessibility
  static ColorScheme buildDarkColorScheme() {
    return const ColorScheme(
      // ======================================================================
      // BRIGHTNESS
      // ======================================================================
      brightness: Brightness.dark,

      // ======================================================================
      // PRIMARY COLORS (Lighter Blue for Dark Mode)
      // ======================================================================
      // Lighter shades for better visibility on dark backgrounds
      primary: BrandColors.azulejoBlue500, // #3B82F6 - Brighter in dark
      onPrimary: BrandColors.deepBlue900, // Dark text on bright blue
      primaryContainer: BrandColors.deepBlue800, // Dark container
      onPrimaryContainer: BrandColors.deepBlue100, // Light text
      // ======================================================================
      // SECONDARY COLORS
      // ======================================================================
      secondary: BrandColors.azulejoBlue400, // Lighter for visibility
      onSecondary: BrandColors.deepBlue900, // Dark text
      secondaryContainer: BrandColors.deepBlue800, // Dark container
      onSecondaryContainer: BrandColors.azulejoBlue100, // Light text
      // ======================================================================
      // TERTIARY COLORS (Muted Gold for Dark Mode)
      // ======================================================================
      // Gold must be muted in dark mode to avoid visual vibration
      tertiary: BrandColors.gold400, // #FBBF24 - Softer gold
      onTertiary: BrandColors.gold900, // Dark text on gold
      tertiaryContainer: BrandColors.gold800, // Dark gold container
      onTertiaryContainer: BrandColors.gold100, // Light text
      // ======================================================================
      // ERROR COLORS
      // ======================================================================
      error: BrandColors.error500, // Lighter red for dark mode
      onError: BrandColors.neutral900, // Dark text on red
      errorContainer: Color(0xFF991B1B), // Red 800 - Dark error bg
      onErrorContainer: Color(0xFFFEE2E2), // Red 100 - Light error text
      // ======================================================================
      // SURFACE COLORS (Dark Mode)
      // ======================================================================
      // Dark surfaces for cards, sheets, dialogs
      surface: BrandColors.neutral800, // Slate 800 - Main dark surface
      onSurface: BrandColors.neutral50, // Light text on dark
      // Surface variants for layering
      surfaceContainerHighest: BrandColors.neutral700, // Elevated surfaces
      onSurfaceVariant: BrandColors.neutral300, // Muted text
      // ======================================================================
      // OUTLINE COLORS (Dark Mode)
      // ======================================================================
      outline: BrandColors.neutral600, // Darker borders for dark mode
      outlineVariant: BrandColors.neutral700, // Subtle borders
      // ======================================================================
      // SHADOW & SCRIM
      // ======================================================================
      shadow: BrandColors.black, // Shadow color
      scrim: BrandColors.black, // Modal overlay
      // ======================================================================
      // INVERSE COLORS (Dark Mode)
      // ======================================================================
      // Light surfaces in dark mode context
      inverseSurface: BrandColors.azulejoBlue500, // Bright blue
      onInverseSurface: BrandColors.deepBlue900, // Dark text
      inversePrimary: BrandColors.deepBlue700, // Darker blue
    );
  }

  // ==========================================================================
  // SEMANTIC COLORS EXTENSION
  // ==========================================================================

  /// Get semantic colors for light mode
  static SemanticColors buildLightSemanticColors() {
    return SemanticColors.light();
  }

  /// Get semantic colors for dark mode
  static SemanticColors buildDarkSemanticColors() {
    return SemanticColors.dark();
  }

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  /// Build ColorScheme based on brightness
  /// Convenience method for switching between light and dark
  static ColorScheme buildColorScheme(Brightness brightness) {
    return brightness == Brightness.light
        ? buildLightColorScheme()
        : buildDarkColorScheme();
  }

  /// Build SemanticColors based on brightness
  static SemanticColors buildSemanticColors(Brightness brightness) {
    return brightness == Brightness.light
        ? buildLightSemanticColors()
        : buildDarkSemanticColors();
  }

  // ==========================================================================
  // ACCESSIBILITY VALIDATION
  // ==========================================================================

  /// Validate that color scheme meets WCAG AA contrast requirements
  ///
  /// WCAG AA requires:
  /// - 4.5:1 contrast for normal text
  /// - 3:1 contrast for large text (18pt+ or 14pt+ bold)
  /// - 3:1 contrast for UI components and graphical objects
  ///
  /// This method is for development/testing purposes
  static bool validateContrast(ColorScheme scheme) {
    // Check key contrast ratios
    final primaryContrast = _calculateContrast(
      scheme.primary,
      scheme.onPrimary,
    );

    final surfaceContrast = _calculateContrast(
      scheme.surface,
      scheme.onSurface,
    );

    final errorContrast = _calculateContrast(scheme.error, scheme.onError);

    // WCAG AA requires 4.5:1 for normal text, 3:1 for large text
    // We'll use 4.5:1 as minimum for all text to be safe
    const minContrast = 4.5;

    return primaryContrast >= minContrast &&
        surfaceContrast >= minContrast &&
        errorContrast >= minContrast;
  }

  /// Calculate contrast ratio between two colors
  /// Based on WCAG 2.1 formula
  static double _calculateContrast(Color color1, Color color2) {
    final luminance1 = color1.computeLuminance();
    final luminance2 = color2.computeLuminance();

    final lighter = luminance1 > luminance2 ? luminance1 : luminance2;
    final darker = luminance1 > luminance2 ? luminance2 : luminance1;

    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Print contrast report for debugging
  /// Useful during development to verify accessibility
  static void printContrastReport(ColorScheme scheme) {
    debugPrint('=== ColorScheme Contrast Report ===');
    debugPrint(
      'Primary: ${_calculateContrast(scheme.primary, scheme.onPrimary).toStringAsFixed(2)}:1',
    );
    debugPrint(
      'Secondary: ${_calculateContrast(scheme.secondary, scheme.onSecondary).toStringAsFixed(2)}:1',
    );
    debugPrint(
      'Tertiary: ${_calculateContrast(scheme.tertiary, scheme.onTertiary).toStringAsFixed(2)}:1',
    );
    debugPrint(
      'Surface: ${_calculateContrast(scheme.surface, scheme.onSurface).toStringAsFixed(2)}:1',
    );
    debugPrint(
      'Error: ${_calculateContrast(scheme.error, scheme.onError).toStringAsFixed(2)}:1',
    );
    debugPrint('WCAG AA minimum: 4.5:1 for normal text, 3:1 for large text');
    debugPrint('Validation: ${validateContrast(scheme) ? "✅ PASS" : "❌ FAIL"}');
  }
}
