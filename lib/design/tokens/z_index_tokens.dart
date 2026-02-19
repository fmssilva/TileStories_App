/// Design Tokens - Z-Index Layering Scale
///
/// Consistent z-index system for stacking UI elements.
/// Creates clear visual hierarchy through layering.
///
/// LAYERING PHILOSOPHY:
/// Modern UI design uses a six-tier layering system:
/// 1. Base: Page backgrounds and containers
/// 2. Content: Main UI elements (cards, buttons, text)
/// 3. Header: Fixed navigation and app bars
/// 4. Floating: Dropdowns, tooltips, menus, FABs
/// 5. Modal: Dialogs, bottom sheets, overlays
/// 6. System: Toasts, snackbars, critical system UI
///
/// WHY A Z-INDEX SYSTEM?
/// - Prevents z-index conflicts and stacking bugs
/// - Creates predictable layer hierarchy
/// - Makes it clear which elements appear on top
/// - Improves maintainability across large apps
/// - Reduces random z-index values (z-index: 9999)
///
/// USAGE GUIDELINES:
/// In Flutter, z-index is controlled by widget tree order, not CSS.
/// However, these values are useful for:
/// - Custom painters and overlays
/// - Web builds with CSS interop
/// - Documentation of intended layer hierarchy
/// - Overlay and modal systems
///
/// ✅ DO:
/// ```dart
/// // Widgets added later are on top
/// Stack(
///   children: [
///     Background(), // Z-index: base
///     Content(),    // Z-index: content
///     FAB(),        // Z-index: floating
///   ],
/// )
/// ```
///
/// STACK ORDER REFERENCE:
/// - Later widgets in Stack appear on top
/// - Positioned widgets can override with explicit z-index logic
/// - Modal overlays use separate Overlay widget
class ZIndexTokens {
  // Prevent instantiation
  ZIndexTokens._();

  // ==========================================================================
  // SIX-TIER LAYERING SYSTEM
  // ==========================================================================
  // Based on modern design system best practices
  // Values spaced by 1000 to allow intermediate layers

  /// Base layer: 0
  /// Use for:
  /// - Page backgrounds
  /// - Container surfaces
  /// - Default layer for most elements
  /// - Background images
  static const int base = 0;

  /// Content layer: 1000
  /// Use for:
  /// - Main UI elements
  /// - Cards
  /// - Buttons
  /// - Text and content
  /// - Form inputs
  /// - List items
  static const int content = 1000;

  /// Header layer: 2000
  /// Use for:
  /// - Fixed navigation bars
  /// - App bars (sticky/fixed)
  /// - Tab bars
  /// - Sticky headers
  /// - Breadcrumbs
  static const int header = 2000;

  /// Floating layer: 3000
  /// Use for:
  /// - Floating Action Buttons (FABs)
  /// - Dropdown menus
  /// - Tooltips
  /// - Popovers
  /// - Context menus
  /// - Auto-complete suggestions
  static const int floating = 3000;

  /// Modal layer: 4000
  /// Use for:
  /// - Modal dialogs
  /// - Bottom sheets
  /// - Side sheets/drawers
  /// - Lightboxes
  /// - Modal overlays/scrims
  /// - Full-screen modals
  static const int modal = 4000;

  /// System layer: 5000
  /// Use for:
  /// - Snackbars
  /// - Toasts
  /// - System alerts
  /// - Critical notifications
  /// - Loading indicators (full-screen)
  /// - Top-level system UI
  static const int system = 5000;

  // ==========================================================================
  // COMPONENT-SPECIFIC Z-INDEX
  // ==========================================================================
  // Semantic z-index values for common components
  // Ensures consistent layering across the app

  /// Background surfaces and images
  /// Value: 0 (base)
  static const int background = base;

  /// Default card z-index
  /// Value: 1000 (content)
  static const int card = content;

  /// Button z-index
  /// Value: 1000 (content)
  static const int button = content;

  /// App bar (fixed/sticky header)
  /// Value: 2000 (header)
  static const int appBar = header;

  /// Tab bar (fixed)
  /// Value: 2000 (header)
  static const int tabBar = header;

  /// Sticky header (in scroll views)
  /// Value: 2000 (header)
  static const int stickyHeader = header;

  /// Floating Action Button
  /// Value: 3000 (floating)
  static const int fab = floating;

  /// Dropdown menu
  /// Value: 3000 (floating)
  static const int dropdown = floating;

  /// Tooltip
  /// Value: 3000 (floating)
  static const int tooltip = floating;

  /// Popover
  /// Value: 3000 (floating)
  static const int popover = floating;

  /// Context menu
  /// Value: 3000 (floating)
  static const int contextMenu = floating;

  /// Dialog (modal)
  /// Value: 4000 (modal)
  static const int dialog = modal;

  /// Bottom sheet (modal)
  /// Value: 4000 (modal)
  static const int bottomSheet = modal;

  /// Navigation drawer/side sheet
  /// Value: 4000 (modal)
  static const int drawer = modal;

  /// Modal overlay/scrim (darkened background)
  /// Value: 3999 (just below modal)
  /// Note: Slightly below modal to be behind the modal content
  static const int modalScrim = modal - 1;

  /// Snackbar
  /// Value: 5000 (system)
  static const int snackbar = system;

  /// Toast notification
  /// Value: 5000 (system)
  static const int toast = system;

  /// Loading overlay (full-screen spinner)
  /// Value: 5000 (system)
  static const int loadingOverlay = system;

  /// Critical alert
  /// Value: 5000 (system)
  static const int alert = system;

  // ==========================================================================
  // INTERMEDIATE LAYERS
  // ==========================================================================
  // For special cases requiring fine-grained control
  // Use sparingly, prefer the main tier values

  /// Elevated card (raised above other cards)
  /// Value: 1100 (slightly above content)
  static const int cardElevated = content + 100;

  /// Hovered element
  /// Value: 1050 (slightly above content)
  static const int hover = content + 50;

  /// Selected element
  /// Value: 1075 (between hover and elevated)
  static const int selected = content + 75;

  /// Search bar (when floating)
  /// Value: 2100 (above header)
  static const int searchBar = header + 100;

  /// Navigation rail (side navigation)
  /// Value: 2000 (header level)
  static const int navigationRail = header;

  /// Bottom navigation bar
  /// Value: 2000 (header level)
  static const int bottomNavigation = header;

  /// Mini FAB (smaller floating button)
  /// Value: 3000 (floating)
  static const int miniFab = floating;

  /// Autocomplete suggestions
  /// Value: 3100 (above floating)
  static const int autocomplete = floating + 100;

  /// Date picker (modal)
  /// Value: 4000 (modal)
  static const int datePicker = modal;

  /// Time picker (modal)
  /// Value: 4000 (modal)
  static const int timePicker = modal;

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  /// Get z-index for a given layer tier
  /// Useful for programmatic layer assignment
  static int getLayerZIndex(LayerTier tier) {
    switch (tier) {
      case LayerTier.base:
        return base;
      case LayerTier.content:
        return content;
      case LayerTier.header:
        return header;
      case LayerTier.floating:
        return floating;
      case LayerTier.modal:
        return modal;
      case LayerTier.system:
        return system;
    }
  }

  /// Check if z-index is in a specific tier
  static bool isInTier(int zIndex, LayerTier tier) {
    final tierZIndex = getLayerZIndex(tier);
    final nextTier = tier.index < LayerTier.values.length - 1
        ? getLayerZIndex(LayerTier.values[tier.index + 1])
        : tierZIndex + 1000;

    return zIndex >= tierZIndex && zIndex < nextTier;
  }

  /// Get tier for a given z-index value
  static LayerTier getTier(int zIndex) {
    if (zIndex < content) return LayerTier.base;
    if (zIndex < header) return LayerTier.content;
    if (zIndex < floating) return LayerTier.header;
    if (zIndex < modal) return LayerTier.floating;
    if (zIndex < system) return LayerTier.modal;
    return LayerTier.system;
  }
}

/// Layer tier categories for z-index organization
///
/// Defines the six main layers of UI hierarchy.
/// Use this enum for programmatic layer assignment.
enum LayerTier {
  /// Base layer (0): Backgrounds, containers
  base,

  /// Content layer (1000): Main UI elements
  content,

  /// Header layer (2000): Fixed navigation
  header,

  /// Floating layer (3000): Dropdowns, tooltips
  floating,

  /// Modal layer (4000): Dialogs, sheets
  modal,

  /// System layer (5000): Toasts, critical UI
  system,
}

/// Extension on LayerTier for convenience methods
extension LayerTierExtension on LayerTier {
  /// Get z-index value for this tier
  int get zIndex => ZIndexTokens.getLayerZIndex(this);

  /// Get a human-readable name
  String get displayName {
    switch (this) {
      case LayerTier.base:
        return 'Base';
      case LayerTier.content:
        return 'Content';
      case LayerTier.header:
        return 'Header';
      case LayerTier.floating:
        return 'Floating';
      case LayerTier.modal:
        return 'Modal';
      case LayerTier.system:
        return 'System';
    }
  }

  /// Get description of what belongs in this tier
  String get description {
    switch (this) {
      case LayerTier.base:
        return 'Backgrounds, containers, default surfaces';
      case LayerTier.content:
        return 'Cards, buttons, text, form inputs';
      case LayerTier.header:
        return 'App bars, tab bars, sticky headers';
      case LayerTier.floating:
        return 'FABs, dropdowns, tooltips, menus';
      case LayerTier.modal:
        return 'Dialogs, bottom sheets, drawers';
      case LayerTier.system:
        return 'Snackbars, toasts, system alerts';
    }
  }
}
