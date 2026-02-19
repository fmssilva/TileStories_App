import 'package:flutter/material.dart';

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
  static const double displayLarge = 57.0;
  static const double displayMedium = 45.0;
  static const double displaySmall = 36.0;

  // Headline - Page titles, section headers
  static const double headlineLarge = 32.0;
  static const double headlineMedium = 28.0;
  static const double headlineSmall = 24.0;

  // Title - Card headers, subsection titles
  static const double titleLarge = 22.0;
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
  // Define custom fonts here if needed
  // Default: System font (Roboto on Android, SF Pro on iOS)

  /// Default font family
  /// Uses system default for platform consistency
  static const String? defaultFontFamily = null;

  /// Optional display font for hero text
  /// Can be customized for brand personality
  static const String? displayFontFamily = null;

  // TODO: If custom fonts are added to assets/fonts:
  // 1. Register in pubspec.yaml
  // 2. Update these values
  // 3. Example:
  //    static const String defaultFontFamily = 'Inter';
  //    static const String displayFontFamily = 'Playfair Display';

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
    return TextTheme(
      // ========================================================================
      // DISPLAY STYLES
      // ========================================================================
      displayLarge: TextStyle(
        fontSize: displayLarge,
        height: displayLargeHeight / displayLarge,
        letterSpacing: displayLargeTracking,
        fontWeight: regular,
        fontFamily: displayFontFamily ?? fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),
      displayMedium: TextStyle(
        fontSize: displayMedium,
        height: displayMediumHeight / displayMedium,
        letterSpacing: displayMediumTracking,
        fontWeight: regular,
        fontFamily: displayFontFamily ?? fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),
      displaySmall: TextStyle(
        fontSize: displaySmall,
        height: displaySmallHeight / displaySmall,
        letterSpacing: displaySmallTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),

      // ========================================================================
      // HEADLINE STYLES
      // ========================================================================
      headlineLarge: TextStyle(
        fontSize: headlineLarge,
        height: headlineLargeHeight / headlineLarge,
        letterSpacing: headlineLargeTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),
      headlineMedium: TextStyle(
        fontSize: headlineMedium,
        height: headlineMediumHeight / headlineMedium,
        letterSpacing: headlineMediumTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),
      headlineSmall: TextStyle(
        fontSize: headlineSmall,
        height: headlineSmallHeight / headlineSmall,
        letterSpacing: headlineSmallTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),

      // ========================================================================
      // TITLE STYLES
      // ========================================================================
      titleLarge: TextStyle(
        fontSize: titleLarge,
        height: titleLargeHeight / titleLarge,
        letterSpacing: titleLargeTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),
      titleMedium: TextStyle(
        fontSize: titleMedium,
        height: titleMediumHeight / titleMedium,
        letterSpacing: titleMediumTracking,
        fontWeight: medium,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: displayColor,
      ),
      titleSmall: TextStyle(
        fontSize: titleSmall,
        height: titleSmallHeight / titleSmall,
        letterSpacing: titleSmallTracking,
        fontWeight: medium,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: bodyColor,
      ),

      // ========================================================================
      // BODY STYLES
      // ========================================================================
      bodyLarge: TextStyle(
        fontSize: bodyLarge,
        height: bodyLargeHeight / bodyLarge,
        letterSpacing: bodyLargeTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: bodyColor,
      ),
      bodyMedium: TextStyle(
        fontSize: bodyMedium,
        height: bodyMediumHeight / bodyMedium,
        letterSpacing: bodyMediumTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: bodyColor,
      ),
      bodySmall: TextStyle(
        fontSize: bodySmall,
        height: bodySmallHeight / bodySmall,
        letterSpacing: bodySmallTracking,
        fontWeight: regular,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: bodyColor,
      ),

      // ========================================================================
      // LABEL STYLES
      // ========================================================================
      labelLarge: TextStyle(
        fontSize: labelLarge,
        height: labelLargeHeight / labelLarge,
        letterSpacing: labelLargeTracking,
        fontWeight: medium,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: bodyColor,
      ),
      labelMedium: TextStyle(
        fontSize: labelMedium,
        height: labelMediumHeight / labelMedium,
        letterSpacing: labelMediumTracking,
        fontWeight: medium,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: bodyColor,
      ),
      labelSmall: TextStyle(
        fontSize: labelSmall,
        height: labelSmallHeight / labelSmall,
        letterSpacing: labelSmallTracking,
        fontWeight: medium,
        fontFamily: fontFamily ?? defaultFontFamily,
        color: bodyColor,
      ),
    );
  }
}
