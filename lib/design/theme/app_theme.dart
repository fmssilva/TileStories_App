import 'package:flutter/material.dart';
import 'theme_builder.dart';

/// TileStories App Theme
///
/// Clean facade providing light and dark theme configurations.
/// All theme logic is centralized in ThemeBuilder.
///
/// USAGE:
/// ```dart
/// MaterialApp(
///   theme: AppTheme.light(),
///   darkTheme: AppTheme.dark(),
///   themeMode: ThemeMode.system,
/// )
/// ```
///
/// ARCHITECTURE:
/// - AppTheme: Simple facade (this file)
/// - ThemeBuilder: Constructs complete ThemeData
/// - ColorSchemeBuilder: Builds color schemes
/// - Design Tokens: Raw values (spacing, colors, typography, etc.)
///
/// WHY THIS STRUCTURE?
/// - Clear separation of concerns
/// - Single source of truth (ThemeBuilder)
/// - Easy to understand and maintain
/// - Scalable for future theme variants
class AppTheme {
  // Prevent instantiation
  AppTheme._();

  // ==========================================================================
  // PUBLIC API
  // ==========================================================================

  /// Light theme with TileStories branding
  ///
  /// Colors:
  /// - Primary: Deep Blue (#1E3A8A)
  /// - Secondary: Azulejo Blue (#3B82F6)
  /// - Tertiary: Gold (#D97706)
  ///
  /// Optimized for light backgrounds with proper contrast ratios
  static ThemeData light() {
    return ThemeBuilder.buildLight();
  }

  /// Dark theme with TileStories branding
  ///
  /// Colors adjusted for dark mode:
  /// - Primary: Lighter Azulejo Blue for visibility
  /// - Tertiary: Muted Gold to avoid vibration
  /// - Surfaces: Dark slate tones
  ///
  /// Maintains brand identity while ensuring readability
  static ThemeData dark() {
    return ThemeBuilder.buildDark();
  }
}
