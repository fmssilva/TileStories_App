import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design Tokens - Typography Scale
///
/// Font sizes and text styles following Material 3 typography system.
/// Defines consistent type hierarchy throughout the application.
///
/// MATERIAL 3 TYPE SCALE:
/// - Display: Extra large text (hero headlines)
/// - Headline: Section headers and page titles
/// - Title: Subsection headers and prominent labels
/// - Body: Main content and reading text
/// - Label: UI labels, buttons, captions
///
/// WHY A TYPOGRAPHY SYSTEM?
/// - Creates clear information hierarchy
/// - Ensures readability and accessibility
/// - Maintains consistency across screens
/// - Scales properly for different devices
/// - Respects user accessibility settings
///
/// USAGE GUIDELINES:
/// ✅ DO:
/// ```dart
/// Text('Headline', style: Theme.of(context).textTheme.headlineMedium)
/// Text('Body', style: context.bodyLarge) // Using extension
/// ```
///
/// ❌ DON'T:
/// ```dart
/// Text('Headline', style: TextStyle(fontSize: 24)) // Hardcoded
/// ```
class TypographyTokens {
  // Prevent instantiation
  TypographyTokens._();

  // ==========================================================================
  // FONT SIZES (Material 3 Scale)
  // ==========================================================================

  // Display - Largest text, hero headlines
  static const double displayLarge = 48.0;
  static const double displayMedium = 38.0;
  static const double displaySmall = 30.0;

  // Headline - Page titles, section headers
  static const double headlineLarge = 28.0;
  static const double headlineMedium = 24.0;
  static const double headlineSmall = 20.0;

  // Title - Card headers, subsection titles
  static const double titleLarge = 18.0;
  static const double titleMedium = 16.0;
  static const double titleSmall = 14.0;

  // Body - Main content text
  static const double bodyLarge = 16.0;
  static const double bodyMedium = 14.0;
  static const double bodySmall = 12.0;

  // Label - Buttons, badges, captions
  static const double labelLarge = 14.0;
  static const double labelMedium = 12.0;
  static const double labelSmall = 11.0;

  // ==========================================================================
  // LINE HEIGHTS
  // ==========================================================================
  // Relative line heights for optimal readability
  // Following Material 3 recommendations

  // Display line heights
  static const double displayLargeHeight = 64.0;
  static const double displayMediumHeight = 52.0;
  static const double displaySmallHeight = 44.0;

  // Headline line heights
  static const double headlineLargeHeight = 40.0;
  static const double headlineMediumHeight = 36.0;
  static const double headlineSmallHeight = 32.0;

  // Title line heights
  static const double titleLargeHeight = 28.0;
  static const double titleMediumHeight = 24.0;
  static const double titleSmallHeight = 20.0;

  // Body line heights
  static const double bodyLargeHeight = 24.0;
  static const double bodyMediumHeight = 20.0;
  static const double bodySmallHeight = 16.0;

  // Label line heights
  static const double labelLargeHeight = 20.0;
  static const double labelMediumHeight = 16.0;
  static const double labelSmallHeight = 16.0;

  // ==========================================================================
  // LETTER SPACING
  // ==========================================================================
  // Tracking adjustments for optical balance
  // Material 3 values

  // Display letter spacing
  static const double displayLargeTracking = -0.25;
  static const double displayMediumTracking = 0.0;
  static const double displaySmallTracking = 0.0;

  // Headline letter spacing
  static const double headlineLargeTracking = 0.0;
  static const double headlineMediumTracking = 0.0;
  static const double headlineSmallTracking = 0.0;

  // Title letter spacing
  static const double titleLargeTracking = 0.0;
  static const double titleMediumTracking = 0.15;
  static const double titleSmallTracking = 0.1;

  // Body letter spacing
  static const double bodyLargeTracking = 0.5;
  static const double bodyMediumTracking = 0.25;
  static const double bodySmallTracking = 0.4;

  // Label letter spacing
  static const double labelLargeTracking = 0.1;
  static const double labelMediumTracking = 0.5;
  static const double labelSmallTracking = 0.5;

  // ==========================================================================
  // FONT WEIGHTS
  // ==========================================================================
  // Standard font weights for emphasis hierarchy

  /// Regular weight (400)
  /// Use for: Body text, default UI text
  static const FontWeight regular = FontWeight.w400;

  /// Medium weight (500)
  /// Use for: Subtle emphasis, secondary headings
  static const FontWeight medium = FontWeight.w500;

  /// Semi-bold weight (600)
  /// Use for: Card titles, button labels, emphasized text
  static const FontWeight semiBold = FontWeight.w600;

  /// Bold weight (700)
  /// Use for: Headlines, strong emphasis, primary headings
  static const FontWeight bold = FontWeight.w700;

  /// Extra bold weight (800)
  /// Use for: Display text, hero headlines (optional)
  static const FontWeight extraBold = FontWeight.w800;

  // ==========================================================================
  // FONT FAMILIES
  // ==========================================================================
  // TileStories uses a two-font system:
  //
  // 1. DM Sans — modern, geometric grotesque for all UI text (body, labels, titles).
  //    Highly legible at small sizes, clean and professional, wide language support.
  //    Matches the contemporary feel of the "Tile" lettering.
  //
  // 2. Fraunces — optical-size-aware serif with ink-trap details for display text.
  //    Conveys warmth, editorial gravitas, and luxury tactility.
  //    Used for headings, display, and the emotional "magic word" in italic.
  //
  // Both are served via google_fonts — no font asset bundling needed.

  /// Default font family — DM Sans for all UI text
  static const String defaultFontFamily = 'DM Sans';

  /// Display font family — Fraunces for hero headlines
  static const String displayFontFamily = 'Fraunces';

  // ==========================================================================
  // TEXT THEME BUILDER
  // ==========================================================================
  // Constructs complete Material TextTheme from tokens
  // Used by ThemeBuilder to create ThemeData

  /// Build complete TextTheme with all styles
  /// Includes proper sizing, weights, heights, and tracking
  static TextTheme buildTextTheme({
    Color? displayColor,
    Color? bodyColor,
    String? fontFamily,
  }) {
    // Helper: build a TextStyle using DM Sans for UI text
    TextStyle uiStyle({
      required double fontSize,
      required double height,
      required double letterSpacing,
      required FontWeight fontWeight,
      Color? color,
    }) {
      return GoogleFonts.dmSans(
        fontSize: fontSize,
        height: height,
        letterSpacing: letterSpacing,
        fontWeight: fontWeight,
        color: color,
      );
    }

    // Helper: build a TextStyle using Fraunces for display/headline text
    TextStyle displayStyle({
      required double fontSize,
      required double height,
      required double letterSpacing,
      required FontWeight fontWeight,
      Color? color,
    }) {
      return GoogleFonts.fraunces(
        fontSize: fontSize,
        height: height,
        letterSpacing: letterSpacing,
        fontWeight: fontWeight,
        color: color,
      );
    }

    // Helper: Fraunces italic — for the emotional "magic word" in headings
    // ignore: unused_element
    TextStyle displayItalicStyle({
      required double fontSize,
      required double height,
      required double letterSpacing,
      required FontWeight fontWeight,
      Color? color,
    }) {
      return GoogleFonts.fraunces(
        fontSize: fontSize,
        height: height,
        letterSpacing: letterSpacing,
        fontWeight: fontWeight,
        fontStyle: FontStyle.italic,
        color: color,
      );
    }

    return TextTheme(
      // ========================================================================
      // DISPLAY STYLES — Fraunces (artistic hero text)
      // ========================================================================
      displayLarge: displayStyle(
        fontSize: displayLarge,
        height: displayLargeHeight / displayLarge,
        letterSpacing: displayLargeTracking,
        fontWeight: FontWeight.w200, // ultralight — editorial gravitas
        color: displayColor,
      ),
      displayMedium: displayStyle(
        fontSize: displayMedium,
        height: displayMediumHeight / displayMedium,
        letterSpacing: displayMediumTracking,
        fontWeight: FontWeight.w300, // light — refined
        color: displayColor,
      ),
      displaySmall: displayStyle(
        fontSize: displaySmall,
        height: displaySmallHeight / displaySmall,
        letterSpacing: displaySmallTracking,
        fontWeight: bold, // bold — prominent section hero
        color: displayColor,
      ),

      // ========================================================================
      // HEADLINE STYLES — Fraunces for all headline levels
      // ========================================================================
      headlineLarge: displayStyle(
        fontSize: headlineLarge,
        height: headlineLargeHeight / headlineLarge,
        letterSpacing: headlineLargeTracking,
        fontWeight: bold, // Fraunces 700
        color: displayColor,
      ),
      headlineMedium: displayStyle(
        fontSize: headlineMedium,
        height: headlineMediumHeight / headlineMedium,
        letterSpacing: headlineMediumTracking,
        fontWeight: bold, // Fraunces 700
        color: displayColor,
      ),
      headlineSmall: displayStyle(
        fontSize: headlineSmall,
        height: headlineSmallHeight / headlineSmall,
        letterSpacing: headlineSmallTracking,
        fontWeight:
            FontWeight.w300, // Fraunces light — italic accent via TextSpan
        color: displayColor,
      ),

      // ========================================================================
      // TITLE STYLES — DM Sans
      // ========================================================================
      titleLarge: displayStyle(
        fontSize: titleLarge,
        height: titleLargeHeight / titleLarge,
        letterSpacing: titleLargeTracking,
        fontWeight: bold, // Fraunces 700
        color: displayColor,
      ),
      titleMedium: uiStyle(
        fontSize: titleMedium,
        height: titleMediumHeight / titleMedium,
        letterSpacing: titleMediumTracking,
        fontWeight: semiBold, // DM Sans 600
        color: displayColor,
      ),
      titleSmall: uiStyle(
        fontSize: titleSmall,
        height: titleSmallHeight / titleSmall,
        letterSpacing: titleSmallTracking,
        fontWeight: medium, // DM Sans 500
        color: bodyColor,
      ),

      // ========================================================================
      // BODY STYLES — DM Sans, height: 1.7 for comfortable reading
      // ========================================================================
      bodyLarge: uiStyle(
        fontSize: bodyLarge,
        height: 1.7, // editorial reading rhythm
        letterSpacing: bodyLargeTracking,
        fontWeight: regular, // DM Sans 400
        color: bodyColor,
      ),
      bodyMedium: uiStyle(
        fontSize: bodyMedium,
        height: 1.7, // editorial reading rhythm
        letterSpacing: bodyMediumTracking,
        fontWeight: regular, // DM Sans 400
        color: bodyColor,
      ),
      bodySmall: uiStyle(
        fontSize: bodySmall,
        height: bodySmallHeight / bodySmall,
        letterSpacing: bodySmallTracking,
        fontWeight: FontWeight.w300, // DM Sans 300 — caption / secondary
        color: bodyColor,
      ),

      // ========================================================================
      // LABEL STYLES — DM Sans
      // ========================================================================
      labelLarge: uiStyle(
        fontSize: labelLarge,
        height: labelLargeHeight / labelLarge,
        letterSpacing: labelLargeTracking,
        fontWeight: medium, // DM Sans 500, letterSpacing 0.06em (approx)
        color: bodyColor,
      ),
      labelMedium: uiStyle(
        fontSize: labelMedium,
        height: labelMediumHeight / labelMedium,
        letterSpacing: labelMediumTracking,
        fontWeight: medium, // DM Sans 500
        color: bodyColor,
      ),
      labelSmall: uiStyle(
        fontSize: labelSmall,
        height: labelSmallHeight / labelSmall,
        letterSpacing: 0.25, // micro-labels, uppercase — 0.25em
        fontWeight: regular, // DM Sans 400
        color: bodyColor,
      ),
    );
  }
}
