import 'package:flutter/material.dart';

/// Design Tokens - Border Radius Scale
///
/// Consistent border radius system for rounded corners.
/// Creates visual cohesion and brand personality through shape.
///
/// WHY A RADIUS SYSTEM?
/// - Prevents arbitrary radius values (BorderRadius.circular(17))
/// - Creates visual rhythm through consistent shapes
/// - Defines brand personality (sharp vs. friendly)
/// - Makes design decisions easier for developers
///
/// USAGE GUIDELINES:
/// ✅ DO:
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     borderRadius: RadiusTokens.medium,
///   ),
/// )
/// ```
///
/// ❌ DON'T:
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     borderRadius: BorderRadius.circular(13.5), // Arbitrary
///   ),
/// )
/// ```
///
/// SCALE REFERENCE:
/// none = 0px   | Sharp corners, no rounding
/// xs   = 4px   | Subtle rounding, small elements
/// sm   = 8px   | Chips, tags, small cards
/// md   = 12px  | Default cards, buttons, inputs
/// lg   = 16px  | Large cards, modals
/// xl   = 20px  | Prominent cards, feature areas
/// xl2  = 24px  | Hero cards, large containers
/// full = 9999px| Fully rounded (pills, badges)
class RadiusTokens {
  // Prevent instantiation
  RadiusTokens._();

  // ==========================================================================
  // RADIUS VALUES (px)
  // ==========================================================================

  /// No radius: 0px
  /// Use for: Sharp corners, strict layouts, data tables
  static const double none = 0.0;

  /// Extra small: 4px
  /// Use for: Tiny elements, badges, compact chips
  static const double xs = 4.0;

  /// Small: 8px
  /// Use for: Chips, tags, small cards, list items
  static const double sm = 8.0;

  /// Medium: 12px
  /// Use for: Default cards, buttons, input fields, standard containers
  static const double md = 12.0;

  /// Large: 16px
  /// Use for: Large cards, modals, bottom sheets
  static const double lg = 16.0;

  /// Extra large: 20px
  /// Use for: Prominent cards, feature sections, dialogs
  static const double xl = 20.0;

  /// 2X Extra large: 24px
  /// Use for: Hero cards, large feature areas
  static const double xl2 = 24.0;

  /// Full radius: 9999px
  /// Use for: Pills, fully rounded buttons, circular badges
  static const double full = 9999.0;

  // ==========================================================================
  // BORDER RADIUS OBJECTS
  // ==========================================================================
  // Pre-built BorderRadius objects for convenience

  /// No border radius (sharp corners)
  static const BorderRadius radiusNone = BorderRadius.zero;

  /// All corners: 4px
  static BorderRadius get radiusXs => BorderRadius.circular(xs);

  /// All corners: 8px
  static BorderRadius get radiusSm => BorderRadius.circular(sm);

  /// All corners: 12px
  static BorderRadius get radiusMd => BorderRadius.circular(md);

  /// All corners: 16px
  static BorderRadius get radiusLg => BorderRadius.circular(lg);

  /// All corners: 20px
  static BorderRadius get radiusXl => BorderRadius.circular(xl);

  /// All corners: 24px
  static BorderRadius get radiusXl2 => BorderRadius.circular(xl2);

  /// Fully rounded (pill shape)
  static BorderRadius get radiusFull => BorderRadius.circular(full);

  // ==========================================================================
  // COMPONENT-SPECIFIC RADIUS
  // ==========================================================================
  // Standardized radius for common UI components
  // Ensures consistent shape language across the app

  /// Button border radius
  /// Value: 8px (sm) - Friendly, approachable
  static BorderRadius get buttonRadius => radiusSm;

  /// Small button border radius
  /// Value: 8px (sm)
  static BorderRadius get buttonSmallRadius => radiusSm;

  /// Card border radius
  /// Value: 12px (md) - Professional, modern
  static BorderRadius get cardRadius => radiusMd;

  /// Small card border radius
  /// Value: 8px (sm)
  static BorderRadius get cardSmallRadius => radiusSm;

  /// Input field border radius
  /// Value: 8px (sm) - Clean, standard form look
  static BorderRadius get inputRadius => radiusSm;

  /// Dialog border radius
  /// Value: 20px (xl) - Prominent, friendly
  static BorderRadius get dialogRadius => radiusXl;

  /// Bottom sheet border radius (top corners only)
  /// Value: 20px (xl) on top corners
  static BorderRadius get bottomSheetRadius => const BorderRadius.vertical(
        top: Radius.circular(xl),
      );

  /// Modal border radius
  /// Value: 16px (lg)
  static BorderRadius get modalRadius => radiusLg;

  /// Chip border radius
  /// Value: 8px (sm)
  static BorderRadius get chipRadius => radiusSm;

  /// Badge border radius (fully rounded)
  /// Value: 9999px (full)
  static BorderRadius get badgeRadius => radiusFull;

  /// Avatar border radius (fully rounded)
  /// Value: 9999px (full)
  static BorderRadius get avatarRadius => radiusFull;

  /// Image thumbnail radius
  /// Value: 8px (sm)
  static BorderRadius get thumbnailRadius => radiusSm;

  /// Tooltip border radius
  /// Value: 8px (sm)
  static BorderRadius get tooltipRadius => radiusSm;

  /// App bar bottom radius (when elevated/floating)
  /// Value: 0px (none) - Typically flush with edges
  static BorderRadius get appBarRadius => radiusNone;

  /// Navigation rail radius
  /// Value: 12px (md)
  static BorderRadius get navRailRadius => radiusMd;

  /// FAB (Floating Action Button) radius
  /// Value: 16px (lg) - Material 3 standard
  static BorderRadius get fabRadius => radiusLg;

  /// Snackbar radius
  /// Value: 8px (sm)
  static BorderRadius get snackbarRadius => radiusSm;

  // ==========================================================================
  // RADIUS OBJECTS (Directional)
  // ==========================================================================
  // Border radius for specific corners only

  /// Top corners only - 12px
  /// Use for: Bottom sheets, modals appearing from bottom
  static BorderRadius get radiusTopMd => const BorderRadius.vertical(
        top: Radius.circular(md),
      );

  /// Top corners only - 16px
  static BorderRadius get radiusTopLg => const BorderRadius.vertical(
        top: Radius.circular(lg),
      );

  /// Top corners only - 20px
  static BorderRadius get radiusTopXl => const BorderRadius.vertical(
        top: Radius.circular(xl),
      );

  /// Bottom corners only - 12px
  /// Use for: Dropdowns, menus appearing from top
  static BorderRadius get radiusBottomMd => const BorderRadius.vertical(
        bottom: Radius.circular(md),
      );

  /// Bottom corners only - 16px
  static BorderRadius get radiusBottomLg => const BorderRadius.vertical(
        bottom: Radius.circular(lg),
      );

  /// Left corners only - 12px
  /// Use for: Side panels, drawers from right
  static BorderRadius get radiusLeftMd => const BorderRadius.horizontal(
        left: Radius.circular(md),
      );

  /// Right corners only - 12px
  /// Use for: Side panels, drawers from left
  static BorderRadius get radiusRightMd => const BorderRadius.horizontal(
        right: Radius.circular(md),
      );

  // ==========================================================================
  // RADIUS OBJECTS (Asymmetric)
  // ==========================================================================
  // Custom radius for specific design needs

  /// Top-left only - 12px
  /// Use for: Special layouts, card variations
  static BorderRadius get radiusTopLeftMd => const BorderRadius.only(
        topLeft: Radius.circular(md),
      );

  /// Top-right only - 12px
  static BorderRadius get radiusTopRightMd => const BorderRadius.only(
        topRight: Radius.circular(md),
      );

  /// Bottom-left only - 12px
  static BorderRadius get radiusBottomLeftMd => const BorderRadius.only(
        bottomLeft: Radius.circular(md),
      );

  /// Bottom-right only - 12px
  static BorderRadius get radiusBottomRightMd => const BorderRadius.only(
        bottomRight: Radius.circular(md),
      );
}
