import 'package:flutter/material.dart';
import '../primitives/brand_colors.dart';

/// Semantic Colors Theme Extension
///
/// Provides meaning-based colors beyond Material 3's ColorScheme.
/// These colors represent specific UI states and feedback:
/// - Success: Positive outcomes, confirmations, completed actions
/// - Warning: Caution states, important notices, pending actions
/// - Info: Informational messages, help content, neutral notifications
///
/// WHY USE THEMEEXTENSION?
/// - Enables semantic color access through Theme.of(context)
/// - Supports light/dark mode transitions with proper lerp()
/// - Keeps color meaning separate from raw color values
/// - Scales across design system without hardcoding
///
/// USAGE:
/// ```dart
/// final semanticColors = Theme.of(context).extension<SemanticColors>()!;
/// Container(color: semanticColors.success); // ✅ Semantic
/// Container(color: Colors.green);           // ❌ Avoid raw colors
/// ```
///
/// INTEGRATION:
/// Add to ThemeData.extensions in theme_builder.dart:
/// ```dart
/// ThemeData(
///   extensions: [
///     SemanticColors.light(), // or SemanticColors.dark()
///   ],
/// )
/// ```
class SemanticColors extends ThemeExtension<SemanticColors> {
  /// Success color - Positive feedback
  /// Use for: Checkmarks, success toasts, completed states, positive badges
  final Color success;

  /// Success container - Background for success messages
  /// Use for: Success alert backgrounds, positive state containers
  final Color successContainer;

  /// Text color on success backgrounds
  final Color onSuccess;

  /// Warning color - Cautionary feedback
  /// Use for: Warning icons, important notices, pending states
  final Color warning;

  /// Warning container - Background for warning messages
  final Color warningContainer;

  /// Text color on warning backgrounds
  final Color onWarning;

  /// Info color - Informational feedback
  /// Use for: Help tooltips, info icons, general notifications
  final Color info;

  /// Info container - Background for info messages
  final Color infoContainer;

  /// Text color on info backgrounds
  final Color onInfo;

  /// Error color - mirrors ColorScheme.error for convenience in helper methods
  /// Use for: Error toasts, destructive states, validation failures
  final Color error;

  /// Error container - Background for error messages
  final Color errorContainer;

  /// Text color on error backgrounds
  final Color onError;

  const SemanticColors({
    required this.success,
    required this.successContainer,
    required this.onSuccess,
    required this.warning,
    required this.warningContainer,
    required this.onWarning,
    required this.info,
    required this.infoContainer,
    required this.onInfo,
    required this.error,
    required this.errorContainer,
    required this.onError,
  });

  // ==========================================================================
  // LIGHT MODE SEMANTIC COLORS
  // ==========================================================================

  /// Light mode semantic colors with proper contrast for accessibility
  factory SemanticColors.light() {
    return const SemanticColors(
      // Success (Green)
      success: BrandColors.success600, // Green 600 - Strong on white
      successContainer: Color(0xFFD1FAE5), // Green 100 - Light bg
      onSuccess: BrandColors.white, // White text on green
      // Warning (Amber)
      warning: BrandColors.warning600, // Amber 600 - Visible on white
      warningContainer: Color(0xFFFEF3C7), // Amber 100 - Light bg
      onWarning: BrandColors.neutral900, // Dark text on amber
      // Info (Sky Blue)
      info: BrandColors.info600, // Sky 600 - Clear on white
      infoContainer: Color(0xFFE0F2FE), // Sky 100 - Light bg
      onInfo: BrandColors.white, // White text on blue
      // Error (Red) — mirrors Material 3 ColorScheme.error for light mode
      error: BrandColors.error600, // Red 600 - Clear error indication
      errorContainer: Color(0xFFFEE2E2), // Red 100 - Light error bg
      onError: BrandColors.white, // White text on red
    );
  }

  // ==========================================================================
  // DARK MODE SEMANTIC COLORS
  // ==========================================================================

  /// Dark mode semantic colors with adjusted brightness for dark backgrounds
  factory SemanticColors.dark() {
    return const SemanticColors(
      // Success (Green) - Lighter for dark mode visibility
      success: Color(0xFF34D399), // Green 400 - Bright on dark
      successContainer: Color(0xFF064E3B), // Green 900 - Dark container
      onSuccess: BrandColors.neutral900, // Dark text on bright green
      // Warning (Amber) - Muted to avoid vibration on dark
      warning: BrandColors.warning400, // Amber 400 - Softer on dark
      warningContainer: Color(0xFF78350F), // Amber 900 - Dark container
      onWarning: BrandColors.neutral900, // Dark text on amber
      // Info (Sky Blue) - Lighter for dark mode
      info: BrandColors.info400, // Sky 400 - Bright on dark
      infoContainer: Color(0xFF0C4A6E), // Sky 900 - Dark container
      onInfo: BrandColors.neutral900, // Dark text on bright blue
      // Error (Red) — mirrors Material 3 ColorScheme.error for dark mode
      error: BrandColors.error500, // Red 500 - Lighter red for dark mode
      errorContainer: Color(0xFF991B1B), // Red 800 - Dark error bg
      onError: BrandColors.neutral900, // Dark text on red
    );
  }

  // ==========================================================================
  // THEMEEXTENSION REQUIRED METHODS
  // ==========================================================================

  /// Create a copy with optional overrides
  /// Used when theme switching or customizing specific values
  @override
  SemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccess,
    Color? warning,
    Color? warningContainer,
    Color? onWarning,
    Color? info,
    Color? infoContainer,
    Color? onInfo,
    Color? error,
    Color? errorContainer,
    Color? onError,
  }) {
    return SemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarning: onWarning ?? this.onWarning,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfo: onInfo ?? this.onInfo,
      error: error ?? this.error,
      errorContainer: errorContainer ?? this.errorContainer,
      onError: onError ?? this.onError,
    );
  }

  /// Linearly interpolate between two SemanticColors
  /// Required for smooth theme transitions and animations
  ///
  /// Example: When switching from light to dark mode, Flutter
  /// animates the transition using this lerp function
  @override
  SemanticColors lerp(
    covariant ThemeExtension<SemanticColors>? other,
    double t,
  ) {
    if (other is! SemanticColors) {
      return this;
    }

    return SemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
    );
  }

  // ==========================================================================
  // HELPER METHODS FOR COMMON USE CASES
  // ==========================================================================

  /// Get the appropriate color for a given severity level
  /// Useful for dynamic status displays
  Color colorForSeverity(MessageSeverity severity) {
    switch (severity) {
      case MessageSeverity.success:
        return success;
      case MessageSeverity.warning:
        return warning;
      case MessageSeverity.info:
        return info;
      case MessageSeverity.error:
        return error;
    }
  }

  /// Get the appropriate container color for a given severity
  Color containerForSeverity(MessageSeverity severity) {
    switch (severity) {
      case MessageSeverity.success:
        return successContainer;
      case MessageSeverity.warning:
        return warningContainer;
      case MessageSeverity.info:
        return infoContainer;
      case MessageSeverity.error:
        return errorContainer;
    }
  }

  /// Get the appropriate on-color for a given severity
  Color onColorForSeverity(MessageSeverity severity) {
    switch (severity) {
      case MessageSeverity.success:
        return onSuccess;
      case MessageSeverity.warning:
        return onWarning;
      case MessageSeverity.info:
        return onInfo;
      case MessageSeverity.error:
        return onError;
    }
  }
}

/// Message severity levels for semantic color mapping
/// Used to programmatically select appropriate colors for feedback
enum MessageSeverity { success, warning, info, error }
