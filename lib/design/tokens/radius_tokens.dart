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
  // Pre-built BorderRadius objects for convenience.
  // Uses BorderRadius.all(Radius.circular(x)) which IS a const constructor,
  // avoiding a new allocation on every call.

  /// No border radius (sharp corners)
  static const BorderRadius radiusNone = BorderRadius.zero;

  /// All corners: 4px
  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(xs));

  /// All corners: 8px
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));

  /// All corners: 12px
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(md));

  /// All corners: 16px
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(lg));

  /// All corners: 20px
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(xl));

  /// All corners: 24px
  static const BorderRadius radiusXl2 = BorderRadius.all(Radius.circular(xl2));

  /// Fully rounded (pill shape)
  static const BorderRadius radiusFull = BorderRadius.all(
    Radius.circular(full),
  );

  // ==========================================================================
  // COMPONENT-SPECIFIC RADIUS
  // ==========================================================================
  // Standardized radius for common UI components
  // Ensures consistent shape language across the app

  /// Button border radius
  /// Value: 8px (sm) - Friendly, approachable
  static const BorderRadius buttonRadius = radiusSm;

  /// Small button border radius
  /// Value: 8px (sm)
  static const BorderRadius buttonSmallRadius = radiusSm;

  /// Card border radius
  /// Value: 16px (lg) — refined, luxury-appropriate card shape
  /// NOTE: Updated from md=12 → lg=16 in Stone & Gold redesign.
  static const BorderRadius cardRadius = radiusLg;

  /// Small card border radius
  /// Value: 8px (sm)
  static const BorderRadius cardSmallRadius = radiusSm;

  /// Hero card border radius — AR scan CTA card
  /// Value: 20px (xl) — prominent, feature-area card
  static const BorderRadius heroCardRadius = radiusXl;

  /// Grid cell border radius — icon cells inside feature cards
  /// Value: 8px (sm)
  static const BorderRadius gridCellRadius = radiusSm;

  /// Pill button border radius — fully rounded (back/action overlays)
  /// Value: 9999px (full)
  static const BorderRadius pillButtonRadius = radiusFull;

  /// Input field border radius
  /// Value: 8px (sm) - Clean, standard form look
  static const BorderRadius inputRadius = radiusSm;

  /// Dialog border radius
  /// Value: 20px (xl) - Prominent, friendly
  static const BorderRadius dialogRadius = radiusXl;

  /// Bottom sheet border radius (top corners only)
  /// Value: 20px (xl) on top corners
  static const BorderRadius bottomSheetRadius = BorderRadius.vertical(
    top: Radius.circular(xl),
  );

  /// Modal border radius
  /// Value: 16px (lg)
  static const BorderRadius modalRadius = radiusLg;

  /// Chip border radius
  /// Value: 8px (sm)
  static const BorderRadius chipRadius = radiusSm;

  /// Badge border radius (fully rounded)
  /// Value: 9999px (full)
  static const BorderRadius badgeRadius = radiusFull;

  /// Avatar border radius (fully rounded)
  /// Value: 9999px (full)
  static const BorderRadius avatarRadius = radiusFull;

  /// Image thumbnail radius
  /// Value: 8px (sm)
  static const BorderRadius thumbnailRadius = radiusSm;

  /// Tooltip border radius
  /// Value: 8px (sm)
  static const BorderRadius tooltipRadius = radiusSm;

  /// App bar bottom radius (when elevated/floating)
  /// Value: 0px (none) - Typically flush with edges
  static const BorderRadius appBarRadius = radiusNone;

  /// Navigation rail radius
  /// Value: 12px (md)
  static const BorderRadius navRailRadius = radiusMd;

  /// FAB (Floating Action Button) radius
  /// Value: 16px (lg) - Material 3 standard
  static const BorderRadius fabRadius = radiusLg;

  /// Snackbar radius
  /// Value: 8px (sm)
  static const BorderRadius snackbarRadius = radiusSm;

  /// Rounded container radius: 24px
  /// Use for: Rounded sheets, feature cards, decorative containers.
  static const BorderRadius roundedRadius = radiusXl2;

  // ==========================================================================
  // RADIUS OBJECTS (Directional)
  // ==========================================================================
  // Border radius for specific corners only

  /// Top corners only - 12px
  /// Use for: Bottom sheets, modals appearing from bottom
  static const BorderRadius radiusTopMd = BorderRadius.vertical(
    top: Radius.circular(md),
  );

  /// Top corners only - 16px
  static const BorderRadius radiusTopLg = BorderRadius.vertical(
    top: Radius.circular(lg),
  );

  /// Top corners only - 20px
  static const BorderRadius radiusTopXl = BorderRadius.vertical(
    top: Radius.circular(xl),
  );

  /// Bottom corners only - 12px
  /// Use for: Dropdowns, menus appearing from top
  static const BorderRadius radiusBottomMd = BorderRadius.vertical(
    bottom: Radius.circular(md),
  );

  /// Bottom corners only - 16px
  static const BorderRadius radiusBottomLg = BorderRadius.vertical(
    bottom: Radius.circular(lg),
  );

  /// Left corners only - 12px
  /// Use for: Side panels, drawers from right
  static const BorderRadius radiusLeftMd = BorderRadius.horizontal(
    left: Radius.circular(md),
  );

  /// Right corners only - 12px
  /// Use for: Side panels, drawers from left
  static const BorderRadius radiusRightMd = BorderRadius.horizontal(
    right: Radius.circular(md),
  );

  // ==========================================================================
  // RADIUS OBJECTS (Asymmetric)
  // ==========================================================================
  // Custom radius for specific design needs

  /// Top-left only - 12px
  /// Use for: Special layouts, card variations
  static const BorderRadius radiusTopLeftMd = BorderRadius.only(
    topLeft: Radius.circular(md),
  );

  /// Top-right only - 12px
  static const BorderRadius radiusTopRightMd = BorderRadius.only(
    topRight: Radius.circular(md),
  );

  /// Bottom-left only - 12px
  static const BorderRadius radiusBottomLeftMd = BorderRadius.only(
    bottomLeft: Radius.circular(md),
  );

  /// Bottom-right only - 12px
  static const BorderRadius radiusBottomRightMd = BorderRadius.only(
    bottomRight: Radius.circular(md),
  );
}
