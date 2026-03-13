import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import '../tokens/primitives/brand_colors.dart';
import '../tokens/semantic/semantic_colors.dart';

/// ColorScheme Builder
///
/// Transforms TileStories brand color tokens into Material 3 ColorScheme.
/// Handles both light and dark modes with proper semantic mapping.
///
/// BRAND COLOR HIERARCHY (Stone & Gold Luxury redesign):
/// - Primary:   Gold — premium luxury identity
/// - Secondary: Azulejo Blue — Portuguese tile heritage
/// - Tertiary:  Deep Blue (demoted) — AR card background accent only
///
/// SURFACE PALETTE:
/// - Dark mode:  Stone/coal surfaces (StoneColors.stone800/900)
/// - Light mode: Ivory/cream surfaces (IvoryColors.ivory/cream)
class ColorSchemeBuilder {
  // Prevent instantiation
  ColorSchemeBuilder._();

  // ==========================================================================
  // LIGHT MODE COLOR SCHEME
  // ==========================================================================

  /// Build light mode ColorScheme — Stone & Gold Luxury (light variant)
  ///
  /// Primary: Gold 700 (#B45309) — amber on ivory surfaces
  /// Secondary: Azulejo Blue 500 (#0EA5E9)
  /// Tertiary: Deep Blue 700 (#1B2D4F) — demoted, AR card use only
  /// Surface: IvoryColors.ivory (#FDFAF4)
  static ColorScheme buildLightColorScheme() {
    return ColorScheme(
      brightness: Brightness.light,

      // ======================================================================
      // PRIMARY COLORS — Gold (primary brand identity, light mode)
      // ======================================================================
      primary: GoldColors.gold700, // #B45309 — amber on ivory
      onPrimary: IvoryColors.warmWhite,
      primaryContainer: GoldColors.goldLight, // #FEF3C7 — pale amber container
      onPrimaryContainer: IvoryColors.ink,

      // ======================================================================
      // SECONDARY COLORS — Azulejo Blue (Portuguese tile heritage)
      // azulejoBlue700 (#0369A1) used as the M3 secondary role because it
      // achieves 5.93:1 contrast with white (WCAG AA). The lighter
      // azulejoBlue500 (#0EA5E9) is only used for decorative accents and icons,
      // never as an M3 color role with text rendered on top of it.
      // ======================================================================
      secondary: BrandColors
          .azulejoBlue700, // #0369A1 — 5.93:1 on white (WCAG AA pass)
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDDF4FF),
      onSecondaryContainer: const Color(0xFF001E2B),

      // ======================================================================
      // TERTIARY COLORS — Deep Blue (demoted, AR hero card only)
      // ======================================================================
      tertiary: BrandColors.deepBlue700, // #1B2D4F
      onTertiary: Colors.white,
      tertiaryContainer: BrandColors.deepBlue100,
      onTertiaryContainer: BrandColors.deepBlue900,

      // ======================================================================
      // ERROR COLORS
      // ======================================================================
      error: BrandColors.error600,
      onError: Colors.white,
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: const Color(0xFF7F1D1D),

      // ======================================================================
      // SURFACE COLORS — Ivory warmth
      // ======================================================================
      surface: IvoryColors.ivory, // #FDFAF4
      onSurface: IvoryColors.ink, // #1C1409
      surfaceContainerHighest: IvoryColors.cream, // #F7F0E0
      onSurfaceVariant: Color.fromRGBO(
        0x1C,
        0x14,
        0x09,
        0.45,
      ), // ink @ 45% opacity
      // ======================================================================
      // OUTLINE COLORS — Gold-tinted borders
      // ======================================================================
      outline: Color.fromRGBO(0xB4, 0x53, 0x09, 0.12), // gold700 @ 12%
      outlineVariant: Color.fromRGBO(0xB4, 0x53, 0x09, 0.06), // gold700 @ 6%
      // ======================================================================
      // SHADOW & SCRIM
      // ======================================================================
      shadow: IvoryColors.ink, // warm ink shadow
      scrim: Colors.black,

      // ======================================================================
      // INVERSE COLORS
      // ======================================================================
      inverseSurface: StoneColors.stone800,
      onInverseSurface: StoneColors.stone100,
      inversePrimary: GoldColors.gold500,

      // ======================================================================
      // BACKGROUND (deprecated in M3 but needed for legacy widgets)
      // ======================================================================
      // ignore: deprecated_member_use
      background: const Color(0xFFFEF9EE),
      // ignore: deprecated_member_use
      onBackground: IvoryColors.ink,
    );
  }

  // ==========================================================================
  // DARK MODE COLOR SCHEME
  // ==========================================================================

  /// Build dark mode ColorScheme — Stone & Gold Luxury (dark variant)
  ///
  /// Primary: Gold 500 (#F59E0B) — bright gold on coal/stone surfaces
  /// Secondary: Azulejo Blue 500 (#0EA5E9)
  /// Tertiary: Deep Blue 700 (#1B2D4F) — demoted, AR card accent only
  /// Surface: StoneColors.stone800 (#1A1510)
  static ColorScheme buildDarkColorScheme() {
    return ColorScheme(
      brightness: Brightness.dark,

      // ======================================================================
      // PRIMARY COLORS — Gold (primary brand identity, dark mode)
      // ======================================================================
      primary: GoldColors.gold500, // #F59E0B — bright gold on stone
      onPrimary: StoneColors.stone900, // near-black text on gold
      primaryContainer: const Color(0xFF1A0E00), // very dark amber tint
      onPrimaryContainer: GoldColors.gold200,

      // ======================================================================
      // SECONDARY COLORS — Azulejo Blue (Portuguese tile heritage)
      // azulejoBlue700 (#0369A1) is the M3 role; azulejoBlue500 (#0EA5E9)
      // is the decorative/icon accent (not used as a text background).
      // ======================================================================
      secondary: BrandColors
          .azulejoBlue700, // #0369A1 — 5.93:1 on white (WCAG AA pass)
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFF0B3044),
      onSecondaryContainer: BrandColors.azulejoBlue100,

      // ======================================================================
      // TERTIARY COLORS — Deep Blue (demoted, AR hero card only)
      // ======================================================================
      tertiary: BrandColors.deepBlue700, // #1B2D4F
      onTertiary: Colors.white,
      tertiaryContainer: BrandColors.deepBlue900,
      onTertiaryContainer: BrandColors.deepBlue100,

      // ======================================================================
      // ERROR COLORS
      // ======================================================================
      error: BrandColors.error500,
      onError: BrandColors.neutral900,
      errorContainer: const Color(0xFF991B1B),
      onErrorContainer: const Color(0xFFFEE2E2),

      // ======================================================================
      // SURFACE COLORS — Stone/coal warmth
      // ======================================================================
      surface: StoneColors.stone800, // #1A1510 — warm dark surface
      onSurface: StoneColors.stone100, // #F0E6CC — parchment text
      surfaceContainerHighest: StoneColors.stone900, // #0E1218
      onSurfaceVariant: Color.fromRGBO(
        0xF0,
        0xE6,
        0xCC,
        0.45,
      ), // stone100 @ 45%
      // ======================================================================
      // OUTLINE COLORS — Gold-tinted borders (subtle on dark bg)
      // ======================================================================
      outline: Color.fromRGBO(0xF5, 0x9E, 0x0B, 0.15), // gold500 @ 15%
      outlineVariant: Color.fromRGBO(0xF5, 0x9E, 0x0B, 0.08), // gold500 @ 8%
      // ======================================================================
      // SHADOW & SCRIM
      // ======================================================================
      shadow: Colors.black,
      scrim: Colors.black,

      // ======================================================================
      // INVERSE COLORS
      // ======================================================================
      inverseSurface: IvoryColors.ivory,
      onInverseSurface: IvoryColors.ink,
      inversePrimary: GoldColors.gold700,

      // ======================================================================
      // BACKGROUND (deprecated in M3 but needed for legacy widgets)
      // ======================================================================
      // ignore: deprecated_member_use
      background: StoneColors.stone900,
      // ignore: deprecated_member_use
      onBackground: StoneColors.stone100,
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
    // WCAG AA requires 4.5:1 for normal text
    const minContrast = 4.5;

    // All foreground/background pairs used for text rendering
    final pairs = [
      (scheme.primary, scheme.onPrimary, 'primary/onPrimary'),
      (scheme.secondary, scheme.onSecondary, 'secondary/onSecondary'),
      (scheme.tertiary, scheme.onTertiary, 'tertiary/onTertiary'),
      (scheme.surface, scheme.onSurface, 'surface/onSurface'),
      (scheme.error, scheme.onError, 'error/onError'),
    ];

    for (final (bg, fg, name) in pairs) {
      final ratio = _calculateContrast(bg, fg);
      if (ratio < minContrast) {
        if (kDebugMode) {
          debugPrint(
            '[COLOR] CONTRAST FAIL: $name = ${ratio.toStringAsFixed(2)}:1 '
            '(min $minContrast:1)',
          );
        }
        return false;
      }
    }
    return true;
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

  /// Print contrast report for debugging — only runs in debug builds.
  /// Call this during development to verify accessibility compliance.
  static void printContrastReport(ColorScheme scheme) {
    if (!kDebugMode) return;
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
    debugPrint('Validation: ${validateContrast(scheme) ? "PASS" : "FAIL"}');
  }
}
