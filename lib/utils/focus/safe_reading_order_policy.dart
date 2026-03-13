// =============================================================================
// SafeReadingOrderPolicy
// =============================================================================
//
// A [ReadingOrderTraversalPolicy] subclass that guards against the
// "_RenderTheater NEEDS-LAYOUT" assertion on Flutter Web.
//
// BACKGROUND
// ──────────
// On Flutter Web (Chrome), the browser fires a "view focus change" event
// during the very first frame while the Navigator's _RenderTheater overlay
// has not yet been laid out.  The default [ReadingOrderTraversalPolicy]
// calls `semanticBounds` on every focusable node, which asserts `hasSize`
// on the theater's [RenderBox] and throws:
//   "RenderBox was not laid out: _RenderTheater NEEDS-LAYOUT"
//
// This is a timing race in the Flutter Web engine — not a real app error —
// and it does not cause any visual glitch or broken navigation state.
//
// THE FIX
// ───────
// Override [sortDescendants] to filter out any [FocusNode] whose render
// object does not yet have a size (i.e. `RenderBox.hasSize == false`).
// After filtering, the base class [sort] static method is safe to call
// because every remaining node has `hasSize == true`.
//
// IMPORTANT: We call [super.sortDescendants] with the *filtered* list, NOT
// the original list.  The base class [sortDescendants] simply delegates to
// the static [ReadingOrderTraversalPolicy.sort] which constructs
// `_ReadingOrderSortData(node)` — a constructor that accesses `node.rect`
// (→ `semanticBounds` → `hasSize` assertion).  Passing only safe nodes
// prevents the assertion from firing.
//
// USAGE
// ─────
// Wrap the root [MaterialApp] or [MaterialApp.router] in a
// [FocusTraversalGroup] using this policy:
//
//   FocusTraversalGroup(
//     policy: SafeReadingOrderPolicy(),
//     child: MaterialApp.router(...),
//   )
//
// BELT-AND-SUSPENDERS
// ───────────────────
// Flutter's internal [FocusTraversalGroup] widgets (e.g. inside Navigator,
// Overlay) may use their own default [ReadingOrderTraversalPolicy] that is
// NOT covered by this outer wrapper.  Therefore the app also installs a
// [PlatformDispatcher.instance.onError] filter as a fallback safety net.
// See main.dart for details.
//
// =============================================================================

import 'package:flutter/widgets.dart';

/// A [ReadingOrderTraversalPolicy] that skips focus nodes whose render
/// objects have not yet been laid out, preventing the
/// `_RenderTheater NEEDS-LAYOUT` assertion on Flutter Web.
class SafeReadingOrderPolicy extends ReadingOrderTraversalPolicy {
  /// Creates a [SafeReadingOrderPolicy].
  SafeReadingOrderPolicy();

  /// Returns `true` only when [node]'s render object exists **and** has been
  /// fully laid out (i.e. [RenderBox.hasSize] is `true`).
  ///
  /// Nodes that fail this check are silently excluded from the traversal
  /// order for the current frame.  They are included again on the next frame
  /// once layout is complete.
  static bool isLaidOut(FocusNode node) {
    final ctx = node.context;
    if (ctx == null) return false;
    final ro = ctx.findRenderObject();
    if (ro == null) return false;
    if (ro is RenderBox && !ro.hasSize) return false;
    return true;
  }

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final safe = descendants.where(isLaidOut).toList();
    if (safe.isEmpty) return const [];
    return super.sortDescendants(safe, currentNode);
  }
}
