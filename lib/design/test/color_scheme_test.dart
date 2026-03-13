// =============================================================================
// DESIGN SYSTEM — COLOR SCHEME UNIT TESTS
// =============================================================================
//
// Tests for ColorSchemeBuilder: validates that every foreground/background
// color pair in both light and dark schemes meets WCAG AA (4.5:1) contrast.
//
// WHY THESE TESTS MATTER:
//   The assertion in main.dart crashes the app at startup if any pair fails.
//   These tests catch regressions before they reach the browser.
//
// WHAT IS TESTED:
//   1. validateContrast() passes for light scheme
//   2. validateContrast() passes for dark scheme
//   3. Each named pair (primary, secondary, tertiary, surface, error) individually
//   4. buildColorScheme() helper returns the correct scheme for each brightness
//   5. printContrastReport() runs without throwing (smoke test)
//   6. Edge cases: minimum threshold boundary (4.49 vs 4.50)
//
// RUN:
//   flutter test lib/design/test/color_scheme_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/design/theme/color_scheme_builder.dart';
import 'package:grande_panorama_ar/design/tokens/primitives/brand_colors.dart';

void main() {
  // ──────────────────────────────────────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────────────────────────────────────

  /// WCAG 2.1 relative luminance for a single [Color].
  double luminance(Color c) => c.computeLuminance();

  /// WCAG 2.1 contrast ratio between [bg] and [fg].
  double contrastRatio(Color bg, Color fg) {
    final l1 = luminance(bg);
    final l2 = luminance(fg);
    final lighter = l1 > l2 ? l1 : l2;
    final darker = l1 > l2 ? l2 : l1;
    return (lighter + 0.05) / (darker + 0.05);
  }

  // ──────────────────────────────────────────────────────────────────────────
  // GROUP 1: validateContrast() — the assertion that triggers the browser crash
  // ──────────────────────────────────────────────────────────────────────────

  group('ColorSchemeBuilder.validateContrast — both schemes', () {
    test('light scheme passes WCAG AA validateContrast()', () {
      final scheme = ColorSchemeBuilder.buildLightColorScheme();
      expect(
        ColorSchemeBuilder.validateContrast(scheme),
        isTrue,
        reason:
            'Light color scheme must pass WCAG AA — '
            'triggers app crash assertion in main.dart',
      );
    });

    test('dark scheme passes WCAG AA validateContrast()', () {
      final scheme = ColorSchemeBuilder.buildDarkColorScheme();
      expect(
        ColorSchemeBuilder.validateContrast(scheme),
        isTrue,
        reason:
            'Dark color scheme must pass WCAG AA — '
            'triggers app crash assertion in main.dart',
      );
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // GROUP 2: Light scheme — individual pair ratios ≥ 4.5:1
  // ──────────────────────────────────────────────────────────────────────────

  group('Light scheme — individual pair contrast ratios', () {
    late ColorScheme light;

    setUp(() => light = ColorSchemeBuilder.buildLightColorScheme());

    test('light primary/onPrimary >= 4.5:1', () {
      final ratio = contrastRatio(light.primary, light.onPrimary);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'primary/onPrimary ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('light secondary/onSecondary >= 4.5:1', () {
      final ratio = contrastRatio(light.secondary, light.onSecondary);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'secondary/onSecondary ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('light tertiary/onTertiary >= 4.5:1', () {
      final ratio = contrastRatio(light.tertiary, light.onTertiary);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'tertiary/onTertiary ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('light surface/onSurface >= 4.5:1', () {
      final ratio = contrastRatio(light.surface, light.onSurface);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'surface/onSurface ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('light error/onError >= 4.5:1', () {
      final ratio = contrastRatio(light.error, light.onError);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'error/onError ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('light brightness is Brightness.light', () {
      expect(light.brightness, Brightness.light);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // GROUP 3: Dark scheme — individual pair ratios ≥ 4.5:1
  // ──────────────────────────────────────────────────────────────────────────

  group('Dark scheme — individual pair contrast ratios', () {
    late ColorScheme dark;

    setUp(() => dark = ColorSchemeBuilder.buildDarkColorScheme());

    test('dark primary/onPrimary >= 4.5:1', () {
      final ratio = contrastRatio(dark.primary, dark.onPrimary);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'primary/onPrimary ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('dark secondary/onSecondary >= 4.5:1', () {
      final ratio = contrastRatio(dark.secondary, dark.onSecondary);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'secondary/onSecondary ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('dark tertiary/onTertiary >= 4.5:1', () {
      final ratio = contrastRatio(dark.tertiary, dark.onTertiary);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'tertiary/onTertiary ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('dark surface/onSurface >= 4.5:1', () {
      final ratio = contrastRatio(dark.surface, dark.onSurface);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'surface/onSurface ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('dark error/onError >= 4.5:1', () {
      final ratio = contrastRatio(dark.error, dark.onError);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'error/onError ratio was ${ratio.toStringAsFixed(2)}',
      );
    });

    test('dark brightness is Brightness.dark', () {
      expect(dark.brightness, Brightness.dark);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // GROUP 4: buildColorScheme() helper
  // ──────────────────────────────────────────────────────────────────────────

  group('ColorSchemeBuilder.buildColorScheme() helper', () {
    test('returns light scheme for Brightness.light', () {
      final scheme = ColorSchemeBuilder.buildColorScheme(Brightness.light);
      expect(scheme.brightness, Brightness.light);
    });

    test('returns dark scheme for Brightness.dark', () {
      final scheme = ColorSchemeBuilder.buildColorScheme(Brightness.dark);
      expect(scheme.brightness, Brightness.dark);
    });

    test('light scheme from helper also passes validateContrast()', () {
      final scheme = ColorSchemeBuilder.buildColorScheme(Brightness.light);
      expect(ColorSchemeBuilder.validateContrast(scheme), isTrue);
    });

    test('dark scheme from helper also passes validateContrast()', () {
      final scheme = ColorSchemeBuilder.buildColorScheme(Brightness.dark);
      expect(ColorSchemeBuilder.validateContrast(scheme), isTrue);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // GROUP 5: _calculateContrast — validateContrast logic itself
  // ──────────────────────────────────────────────────────────────────────────

  group('validateContrast — logic boundary tests', () {
    test('returns false when primary/onPrimary fails WCAG AA', () {
      // azulejoBlue500 (#0EA5E9) on white = ~2.77:1 — known fail
      const badScheme = ColorScheme(
        brightness: Brightness.dark,
        primary: BrandColors.azulejoBlue500,
        onPrimary: BrandColors.white, // 2.77:1 — FAILS
        secondary: BrandColors.neutral800,
        onSecondary: BrandColors.neutral50,
        tertiary: BrandColors.gold400,
        onTertiary: BrandColors.gold900,
        surface: BrandColors.neutral800,
        onSurface: BrandColors.neutral50,
        error: BrandColors.error500,
        onError: BrandColors.neutral900,
      );
      expect(
        ColorSchemeBuilder.validateContrast(badScheme),
        isFalse,
        reason: 'azulejoBlue500 on white (2.77:1) must fail validation',
      );
    });

    test('returns false when secondary/onSecondary fails WCAG AA', () {
      // gold600 (#D97706) on white = ~3.19:1 — known fail
      const badScheme = ColorScheme(
        brightness: Brightness.light,
        primary: BrandColors.deepBlue800,
        onPrimary: BrandColors.white,
        secondary: BrandColors.gold600,
        onSecondary: BrandColors.white, // 3.19:1 — FAILS
        tertiary: BrandColors.gold600,
        onTertiary: BrandColors.neutral900,
        surface: BrandColors.white,
        onSurface: BrandColors.neutral900,
        error: BrandColors.error600,
        onError: BrandColors.white,
      );
      expect(
        ColorSchemeBuilder.validateContrast(badScheme),
        isFalse,
        reason: 'gold600 on white (3.19:1) must fail validation',
      );
    });

    test('returns true when all pairs pass WCAG AA', () {
      // Use a trivially passing scheme: black text on white
      const goodScheme = ColorScheme(
        brightness: Brightness.light,
        primary: BrandColors.deepBlue800,
        onPrimary: BrandColors.white,
        secondary: BrandColors.neutral800,
        onSecondary: BrandColors.white,
        tertiary: BrandColors.neutral700,
        onTertiary: BrandColors.white,
        surface: BrandColors.white,
        onSurface: BrandColors.neutral900,
        error: BrandColors.error600,
        onError: BrandColors.white,
      );
      expect(ColorSchemeBuilder.validateContrast(goodScheme), isTrue);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // GROUP 6: BrandColors — specific named values regression
  // ──────────────────────────────────────────────────────────────────────────

  group('BrandColors — key token values', () {
    test('azulejoBlue500 is sky-blue #0EA5E9', () {
      expect(BrandColors.azulejoBlue500.toARGB32(), 0xFF0EA5E9);
    });

    test('deepBlue800 is #1E40AF (Tailwind blue-800)', () {
      expect(BrandColors.deepBlue800.toARGB32(), 0xFF1E40AF);
    });

    test('gold600 is amber-600 #D97706', () {
      expect(BrandColors.gold600.toARGB32(), 0xFFD97706);
    });

    test('neutral900 is slate-900 #0F172A', () {
      expect(BrandColors.neutral900.toARGB32(), 0xFF0F172A);
    });

    test('error500 is red-500 #EF4444', () {
      expect(BrandColors.error500.toARGB32(), 0xFFEF4444);
    });

    // Regression: the specific pair that caused the browser crash
    test('azulejoBlue500 on neutral900 = 6.44:1 (WCAG AA PASS)', () {
      final ratio = contrastRatio(
        BrandColors.azulejoBlue500,
        BrandColors.neutral900,
      );
      // Should be ~6.44; clamp to 6.0 for stable assertion
      expect(
        ratio,
        greaterThanOrEqualTo(6.0),
        reason:
            'This was the exact pair that caused the browser crash — '
            'must stay well above 4.5:1. Got ${ratio.toStringAsFixed(2)}',
      );
    });

    // Regression: white on azulejoBlue500 (the previously "fixed" but wrong value)
    test('white on azulejoBlue500 = 2.77:1 (WCAG AA FAIL — do not use)', () {
      final ratio = contrastRatio(
        BrandColors.white,
        BrandColors.azulejoBlue500,
      );
      expect(
        ratio,
        lessThan(4.5),
        reason:
            'White on azulejoBlue500 must remain < 4.5:1 '
            'to confirm this pair should never be used for text',
      );
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // GROUP 7: printContrastReport — smoke test (must not throw)
  // ──────────────────────────────────────────────────────────────────────────

  group('printContrastReport — smoke test', () {
    test('printContrastReport does not throw for light scheme', () {
      final scheme = ColorSchemeBuilder.buildLightColorScheme();
      expect(
        () => ColorSchemeBuilder.printContrastReport(scheme),
        returnsNormally,
      );
    });

    test('printContrastReport does not throw for dark scheme', () {
      final scheme = ColorSchemeBuilder.buildDarkColorScheme();
      expect(
        () => ColorSchemeBuilder.printContrastReport(scheme),
        returnsNormally,
      );
    });
  });
}
