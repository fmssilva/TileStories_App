import 'package:flutter/material.dart';

/// Design Tokens - Spacing Scale
///
/// Consistent spacing system based on 4px base unit.
/// Following Material Design and modern design system principles.
///
/// WHY A SPACING SYSTEM?
/// - Creates visual rhythm and consistency
/// - Makes layouts feel cohesive across screens
/// - Easier to maintain than arbitrary values
/// - Improves developer speed (no guessing spacing)
///
/// USAGE GUIDELINES:
/// ✅ DO:
/// ```dart
/// Padding(padding: EdgeInsets.all(Spacing.md))
/// SizedBox(height: Spacing.lg)
/// Gap(Spacing.sm) // Using gap package
/// ```
///
/// ❌ DON'T:
/// ```dart
/// Padding(padding: EdgeInsets.all(13)) // Arbitrary values
/// SizedBox(height: 17.5) // Non-standard spacing
/// ```
///
/// SCALE REFERENCE:
/// xs   = 4px   | Tiny gaps, icon padding
/// sm   = 8px   | Compact spacing, list items
/// md   = 12px  | Default gaps between elements
/// lg   = 16px  | Standard padding, comfortable spacing
/// xl   = 20px  | Section spacing
/// xl2  = 24px  | Card padding, larger sections
/// xl3  = 32px  | Major section breaks
/// xl4  = 40px  | Large section spacing
/// xl5  = 48px  | Hero section spacing
/// xl6  = 64px  | Extra large sections
/// xl7  = 80px  | Massive spacing (rare)
class Spacing {
  // Prevent instantiation
  Spacing._();

  // ==========================================================================
  // BASE UNIT
  // ==========================================================================

  /// Base spacing unit: 4px
  /// All spacing values are multiples of this unit
  static const double unit = 4.0;

  /// Zero: 0px
  /// Use for: Removing spacing explicitly or as a named no-op
  static const double zero = 0.0;

  // ==========================================================================
  // CORE SPACING SCALE
  // ==========================================================================

  /// Extra small: 4px
  /// Use for: Tiny gaps, icon padding, compact lists, tight layouts
  static const double xs = unit; // 4px

  /// Small: 8px
  /// Use for: Compact spacing, list item gaps, chip padding, small buttons
  static const double sm = unit * 2; // 8px

  /// Medium: 12px
  /// Use for: Default gaps between elements, form field spacing
  static const double md = unit * 3; // 12px

  /// Large: 16px
  /// Use for: Standard padding, comfortable spacing, card content padding
  static const double lg = unit * 4; // 16px

  /// Extra large: 20px
  /// Use for: Section spacing, larger gaps between groups
  static const double xl = unit * 5; // 20px

  /// 2X Extra large: 24px
  /// Use for: Card padding, larger sections, prominent spacing
  static const double xl2 = unit * 6; // 24px

  /// 3X Extra large: 32px
  /// Use for: Major section breaks, page padding on desktop
  static const double xl3 = unit * 8; // 32px

  /// 4X Extra large: 40px
  /// Use for: Large section spacing, hero areas
  static const double xl4 = unit * 10; // 40px

  /// 5X Extra large: 48px
  /// Use for: Hero section spacing, major layout breaks
  static const double xl5 = unit * 12; // 48px

  /// 6X Extra large: 64px
  /// Use for: Extra large sections, landing page spacing
  static const double xl6 = unit * 16; // 64px

  /// 7X Extra large: 80px
  /// Use for: Massive spacing (rarely needed)
  static const double xl7 = unit * 20; // 80px

  // ==========================================================================
  // SEMANTIC SPACING (High-Level Usage)
  // ==========================================================================
  // These provide meaningful names for common spacing scenarios
  // Use these when possible for better code readability

  /// Default horizontal/vertical padding for most containers
  /// Value: 16px (lg)
  static const double padding = lg;

  /// Default margin between components
  /// Value: 16px (lg)
  static const double margin = lg;

  /// Default gap between adjacent elements (within a component)
  /// Value: 12px (md)
  static const double gap = md;

  /// Spacing between major sections of a page
  /// Value: 32px (xl3)
  static const double section = xl3;

  /// Page-level horizontal padding (left/right screen edges)
  /// Value: 16px (lg)
  static const double pageHorizontal = lg;

  /// Page-level vertical padding (top/bottom screen edges)
  /// Value: 24px (xl2)
  static const double pageVertical = xl2;

  /// Screen header horizontal padding — wider than pageHorizontal
  /// Value: 24px (xl2) — used by LuxuryScaffold header rows
  static const double headerPaddingH = xl2;

  /// Section header-to-list gap
  /// Value: 14px — between section title and first list item
  static const double sectionGap = 14.0;

  // ==========================================================================
  // COMPONENT-SPECIFIC SPACING
  // ==========================================================================
  // Standardized spacing for common UI components
  // Ensures consistency across the app

  /// Button horizontal padding
  /// Value: 24px (xl2)
  static const double buttonHorizontal = xl2;

  /// Button vertical padding
  /// Value: 16px (lg)
  static const double buttonVertical = lg;

  /// Small button horizontal padding
  /// Value: 16px (lg)
  static const double buttonSmallHorizontal = lg;

  /// Small button vertical padding
  /// Value: 8px (sm)
  static const double buttonSmallVertical = sm;

  /// Card content padding
  /// Value: 16px (lg)
  static const double cardPadding = lg;

  /// Card spacing between cards in a list
  /// Value: 12px (md)
  static const double cardGap = md;

  /// List item vertical padding
  /// Value: 12px (md)
  static const double listItemVertical = md;

  /// List item horizontal padding
  /// Value: 16px (lg)
  static const double listItemHorizontal = lg;

  /// Form field vertical spacing (between fields)
  /// Value: 16px (lg)
  static const double formFieldGap = lg;

  /// Dialog content padding
  /// Value: 24px (xl2)
  static const double dialogPadding = xl2;

  /// Bottom sheet content padding
  /// Value: 24px (xl2)
  static const double bottomSheetPadding = xl2;

  /// App bar horizontal padding
  /// Value: 16px (lg)
  static const double appBarHorizontal = lg;

  /// Navigation rail padding
  /// Value: 8px (sm)
  static const double navRailPadding = sm;

  /// Bottom nav bar vertical padding
  /// Value: 8px (sm)
  static const double bottomNavPadding = sm;

  /// Icon button padding
  /// Value: 8px (sm)
  static const double iconButtonPadding = sm;

  /// Chip horizontal padding
  /// Value: 12px (md)
  static const double chipHorizontal = md;

  /// Chip vertical padding
  /// Value: 8px (sm)
  static const double chipVertical = sm;

  /// Badge padding
  /// Value: 4px (xs)
  static const double badgePadding = xs;

  /// Tooltip padding
  /// Value: 8px (sm)
  static const double tooltipPadding = sm;

  // ==========================================================================
  // INSETS (EdgeInsets shortcuts)
  // ==========================================================================
  // Pre-defined EdgeInsets for common use cases
  // Saves typing and ensures consistency

  /// Zero insets (no padding)
  static const EdgeInsets insetsZero = EdgeInsets.zero;

  /// All sides: 4px (xs)
  static const EdgeInsets insetsXs = EdgeInsets.all(xs);

  /// All sides: 8px (sm)
  static const EdgeInsets insetsSm = EdgeInsets.all(sm);

  /// All sides: 12px (md)
  static const EdgeInsets insetsMd = EdgeInsets.all(md);

  /// All sides: 16px (lg)
  static const EdgeInsets insetsLg = EdgeInsets.all(lg);

  /// All sides: 24px (xl2)
  static const EdgeInsets insetsXl2 = EdgeInsets.all(xl2);

  /// All sides: 32px (xl3)
  static const EdgeInsets insetsXl3 = EdgeInsets.all(xl3);

  /// Horizontal only: 16px (lg)
  static const EdgeInsets insetsHorizontalLg = EdgeInsets.symmetric(
    horizontal: lg,
  );

  /// Vertical only: 16px (lg)
  static const EdgeInsets insetsVerticalLg = EdgeInsets.symmetric(vertical: lg);

  /// Horizontal only: 24px (xl2)
  static const EdgeInsets insetsHorizontalXl2 = EdgeInsets.symmetric(
    horizontal: xl2,
  );

  /// Vertical only: 24px (xl2)
  static const EdgeInsets insetsVerticalXl2 = EdgeInsets.symmetric(
    vertical: xl2,
  );

  /// Button padding: horizontal 24px, vertical 16px
  static const EdgeInsets insetsButton = EdgeInsets.symmetric(
    horizontal: buttonHorizontal,
    vertical: buttonVertical,
  );

  /// Small button padding: horizontal 16px, vertical 8px
  static const EdgeInsets insetsButtonSmall = EdgeInsets.symmetric(
    horizontal: buttonSmallHorizontal,
    vertical: buttonSmallVertical,
  );

  /// Page padding: horizontal 16px, vertical 24px
  static const EdgeInsets insetsPage = EdgeInsets.symmetric(
    horizontal: pageHorizontal,
    vertical: pageVertical,
  );

  /// Card padding: all 16px
  static const EdgeInsets insetsCard = EdgeInsets.all(cardPadding);

  /// Dialog padding: all 24px
  static const EdgeInsets insetsDialog = EdgeInsets.all(dialogPadding);

  /// List item padding: horizontal 16px, vertical 12px
  static const EdgeInsets insetsListItem = EdgeInsets.symmetric(
    horizontal: listItemHorizontal,
    vertical: listItemVertical,
  );
}
