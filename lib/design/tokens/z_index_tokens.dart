/// Design Tokens - Layering Reference
///
/// ## Flutter layering — why there is no CSS z-index
///
/// Flutter uses the **widget tree** for visual stacking, not CSS z-index.
/// Children painted *later* (later in a [Stack]'s children list) appear on
/// top of children painted earlier.  There is no numeric z-index property.
///
/// ### How each layer is achieved in Flutter
///
/// | Layer          | Flutter mechanism                                        |
/// |--------------- |----------------------------------------------------------|
/// | Base / content | Regular widget tree order inside Column, Stack, etc.     |
/// | Header         | Scaffold.appBar slot — always above Scaffold.body        |
/// | Floating (FAB) | Scaffold.floatingActionButton slot                       |
/// | Dropdown/menu  | OverlayEntry — inserted into the Navigator's overlay     |
/// | Dialog / sheet | showDialog / showModalBottomSheet — Navigator push       |
/// | Toast/snackbar | ScaffoldMessenger overlay layer                          |
///
/// ### Stack example
/// ```dart
/// Stack(
///   children: [
///     BackgroundWidget(),   // painted first — behind everything
///     ContentWidget(),      // painted second — on top of background
///     FloatingBadge(),      // painted last — on top of everything
///   ],
/// )
/// ```
///
/// ### Semantic constants (documentation only)
///
/// The integer values in [ZLayering] are NOT used by Flutter's rendering
/// engine. They serve as documentation anchors so that when you open a Stack
/// and wonder "which child goes where?" you can express intent clearly.
///
/// ```dart
/// // Reading order inside a Stack mirrors ZLayering:
/// //  ZLayering.base      → first child  (behind)
/// //  ZLayering.content   → …
/// //  ZLayering.header    → …
/// //  ZLayering.floating  → last child   (in front)
/// ```
class ZLayering {
  ZLayering._();

  /// 0 — page backgrounds, container surfaces
  static const int base = 0;

  /// 1 — main UI elements (cards, list items, text)
  static const int content = 1;

  /// 2 — sticky headers, app bars, tab bars
  static const int header = 2;

  /// 3 — dropdowns, tooltips, menus, FABs
  static const int floating = 3;

  /// 4 — modal dialogs, bottom sheets, drawers
  static const int modal = 4;

  /// 5 — toast notifications, snackbars, critical system UI
  static const int system = 5;
}

/// Backwards-compatible alias — rename usages to [ZLayering].
typedef ZIndexTokens = ZLayering;
