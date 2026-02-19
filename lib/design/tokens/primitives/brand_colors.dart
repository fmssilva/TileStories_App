import 'package:flutter/material.dart';

/// TileStories Brand Color Palettes
///
/// Complete tonal palettes (50-900) for the TileStories brand identity.
/// Based on the logo's three primary colors:
/// - Deep Blue: Historical monuments and authority
/// - Azulejo Blue: Portuguese tile heritage
/// - Gold: Premium storytelling and warmth
///
/// Each palette provides 9 tonal variations to support:
/// - Light and dark mode adaptability
/// - Proper contrast for accessibility
/// - Surface layering and elevation
/// - Hover, active, and disabled states
///
/// USAGE GUIDELINES:
/// - DO NOT use these colors directly in widgets
/// - Use ColorScheme semantic names (primary, secondary, tertiary)
/// - Access through Theme.of(context).colorScheme
///
/// Color Naming Convention:
/// - 50: Lightest tint (backgrounds, subtle surfaces)
/// - 100-300: Light tints (containers, hover states)
/// - 400-600: Mid tones (primary usage, default states)
/// - 700-800: Dark shades (pressed states, emphasis)
/// - 900: Darkest shade (high contrast, text on light)
class BrandColors {
  // Prevent instantiation
  BrandColors._();

  // ============================================================================
  // DEEP BLUE PALETTE
  // ============================================================================
  // Primary brand color representing Lisbon's historical monuments
  // From logo: Castle and "Tile" text color
  // Core value: #1E3A8A (Blue 800)

  /// Deep Blue 50 - Lightest tint
  /// Use for: Subtle backgrounds, surface tints in light mode
  static const Color deepBlue50 = Color(0xFFEFF6FF); // blue-50

  /// Deep Blue 100
  /// Use for: Light containers, hover backgrounds
  static const Color deepBlue100 = Color(0xFFDBEAFE); // blue-100

  /// Deep Blue 200
  /// Use for: Borders, dividers in light mode
  static const Color deepBlue200 = Color(0xFFBFDBFE); // blue-200

  /// Deep Blue 300
  /// Use for: Inactive states, muted elements
  static const Color deepBlue300 = Color(0xFF93C5FD); // blue-300

  /// Deep Blue 400
  /// Use for: Secondary actions, lighter primary in dark mode
  static const Color deepBlue400 = Color(0xFF60A5FA); // blue-400

  /// Deep Blue 500
  /// Use for: Primary actions in light mode, bright accents
  static const Color deepBlue500 = Color(0xFF3B82F6); // blue-500

  /// Deep Blue 600
  /// Use for: Primary hover states, emphasized elements
  static const Color deepBlue600 = Color(0xFF2563EB); // blue-600

  /// Deep Blue 700
  /// Use for: Primary pressed states, strong emphasis
  static const Color deepBlue700 = Color(0xFF1D4ED8); // blue-700

  /// Deep Blue 800 - BRAND CORE COLOR
  /// Use for: Main brand identity, primary dark, logo color
  static const Color deepBlue800 = Color(0xFF1E3A8A); // blue-800 (LOGO)

  /// Deep Blue 900 - Darkest shade
  /// Use for: Text on light backgrounds, maximum contrast
  static const Color deepBlue900 = Color(0xFF1E40AF); // blue-900

  // ============================================================================
  // AZULEJO BLUE PALETTE
  // ============================================================================
  // Secondary brand color representing Portuguese tile heritage
  // From logo: Decorative tile border patterns
  // Core value: #3B82F6 (Blue 500)

  /// Azulejo Blue 50 - Lightest tint
  static const Color azulejoBlue50 = Color(0xFFEFF6FF);

  /// Azulejo Blue 100
  static const Color azulejoBlue100 = Color(0xFFDBEAFE);

  /// Azulejo Blue 200
  static const Color azulejoBlue200 = Color(0xFFBFDBFE);

  /// Azulejo Blue 300
  static const Color azulejoBlue300 = Color(0xFF93C5FD);

  /// Azulejo Blue 400
  static const Color azulejoBlue400 = Color(0xFF60A5FA);

  /// Azulejo Blue 500 - BRAND CORE COLOR
  /// Use for: Secondary brand identity, tile-inspired elements
  static const Color azulejoBlue500 = Color(0xFF3B82F6); // blue-500 (LOGO)

  /// Azulejo Blue 600
  static const Color azulejoBlue600 = Color(0xFF2563EB);

  /// Azulejo Blue 700
  static const Color azulejoBlue700 = Color(0xFF1D4ED8);

  /// Azulejo Blue 800
  static const Color azulejoBlue800 = Color(0xFF1E3A8A);

  /// Azulejo Blue 900 - Darkest shade
  static const Color azulejoBlue900 = Color(0xFF1E40AF);

  // ============================================================================
  // GOLD PALETTE
  // ============================================================================
  // Tertiary brand color representing premium storytelling
  // From logo: "Stories" text color
  // Core value: #D97706 (Amber 600)
  //
  // USAGE NOTE: Gold is high-attention. Use sparingly for:
  // - Premium badges and highlights
  // - Call-to-action accents
  // - Selected/active state indicators
  // - Small decorative elements
  //
  // AVOID using gold for:
  // - Large background areas
  // - Body text
  // - Saturated usage in dark mode (can vibrate visually)

  /// Gold 50 - Lightest tint
  /// Use for: Subtle premium backgrounds, gold-tinted surfaces
  static const Color gold50 = Color(0xFFFFFBEB); // amber-50

  /// Gold 100
  /// Use for: Light containers, premium feature highlights
  static const Color gold100 = Color(0xFFFEF3C7); // amber-100

  /// Gold 200
  /// Use for: Borders, subtle gold accents
  static const Color gold200 = Color(0xFFFDE68A); // amber-200

  /// Gold 300
  /// Use for: Muted gold states, inactive premium elements
  static const Color gold300 = Color(0xFFFCD34D); // amber-300

  /// Gold 400
  /// Use for: Medium gold accents, badges
  static const Color gold400 = Color(0xFFFBBF24); // amber-400

  /// Gold 500
  /// Use for: Bright gold in dark mode, strong accents
  static const Color gold500 = Color(0xFFF59E0B); // amber-500

  /// Gold 600 - BRAND CORE COLOR
  /// Use for: Main gold identity, "Stories" text, premium CTAs
  static const Color gold600 = Color(0xFFD97706); // amber-600 (LOGO)

  /// Gold 700
  /// Use for: Gold hover states, emphasized premium elements
  static const Color gold700 = Color(0xFFB45309); // amber-700

  /// Gold 800
  /// Use for: Pressed states, strong gold emphasis
  static const Color gold800 = Color(0xFF92400E); // amber-800

  /// Gold 900 - Darkest shade
  /// Use for: Text on light backgrounds, maximum gold contrast
  static const Color gold900 = Color(0xFF78350F); // amber-900

  // ============================================================================
  // NEUTRAL PALETTE
  // ============================================================================
  // Grayscale for backgrounds, text, borders, and surfaces
  // Based on Tailwind's Slate palette for professional feel
  //
  // USAGE NOTE: Neutrals dominate good UI design (70-80% of colors)
  // Brand colors provide identity, neutrals provide clarity

  /// Pure white - Light mode backgrounds
  static const Color white = Color(0xFFFFFFFF);

  /// Pure black - Text, dark mode surfaces
  static const Color black = Color(0xFF000000);

  /// Neutral 50 - Near white
  /// Use for: Subtle backgrounds, very light surfaces
  static const Color neutral50 = Color(0xFFF8FAFC); // slate-50

  /// Neutral 100
  /// Use for: Background alternative, subtle containers
  static const Color neutral100 = Color(0xFFF1F5F9); // slate-100

  /// Neutral 200
  /// Use for: Borders, dividers in light mode
  static const Color neutral200 = Color(0xFFE2E8F0); // slate-200

  /// Neutral 300
  /// Use for: Borders, disabled backgrounds
  static const Color neutral300 = Color(0xFFCBD5E1); // slate-300

  /// Neutral 400
  /// Use for: Placeholder text, disabled states
  static const Color neutral400 = Color(0xFF94A3B8); // slate-400

  /// Neutral 500
  /// Use for: Secondary text, muted elements
  static const Color neutral500 = Color(0xFF64748B); // slate-500

  /// Neutral 600
  /// Use for: Body text in light mode, primary text on light
  static const Color neutral600 = Color(0xFF475569); // slate-600

  /// Neutral 700
  /// Use for: Headings, emphasized text in light mode
  static const Color neutral700 = Color(0xFF334155); // slate-700

  /// Neutral 800
  /// Use for: Dark backgrounds, cards in dark mode
  static const Color neutral800 = Color(0xFF1E293B); // slate-800

  /// Neutral 900
  /// Use for: Maximum contrast text, dark surfaces
  static const Color neutral900 = Color(0xFF0F172A); // slate-900

  // ============================================================================
  // SEMANTIC STATUS COLORS
  // ============================================================================
  // Colors for success, warning, error, and info states
  // Separate from brand identity but harmonized with palette

  /// Success 500 - Light mode
  /// Use for: Success messages, positive confirmations, completed states
  static const Color success500 = Color(0xFF10B981); // green-500

  /// Success 600 - Dark mode
  static const Color success600 = Color(0xFF059669); // green-600

  /// Success 700 - Pressed states
  static const Color success700 = Color(0xFF047857); // green-700

  /// Warning 400 - Light backgrounds
  /// Use for: Warning messages, caution states, pending actions
  static const Color warning400 = Color(0xFFFBBF24); // amber-400

  /// Warning 500
  static const Color warning500 = Color(0xFFF59E0B); // amber-500

  /// Warning 600 - Primary warning
  static const Color warning600 = Color(0xFFD97706); // amber-600

  /// Error 500 - Light mode
  /// Use for: Error messages, destructive actions, alerts
  static const Color error500 = Color(0xFFEF4444); // red-500

  /// Error 600
  static const Color error600 = Color(0xFFDC2626); // red-600

  /// Error 700 - Dark mode, pressed states
  static const Color error700 = Color(0xFFB91C1C); // red-700

  /// Info 400 - Light backgrounds
  /// Use for: Info messages, help tooltips, general information
  static const Color info400 = Color(0xFF38BDF8); // sky-400

  /// Info 500
  static const Color info500 = Color(0xFF0EA5E9); // sky-500

  /// Info 600 - Primary info
  static const Color info600 = Color(0xFF0284C7); // sky-600
}
