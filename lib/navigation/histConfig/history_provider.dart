import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'history_entry.dart';
import 'history_state.dart';

// =============================================================================
// NAVIGATION HISTORY PROVIDER
// =============================================================================

/// Maximum number of history entries to keep in memory
/// Prevents unbounded growth for long browsing sessions
const maxEntries = 50;

/// Main provider for navigation history state
/// Manages the history stack with back/forward navigation and bookmarks
final navHistoryProvider =
    NotifierProvider<NavHistoryNotifier, NavHistoryState>(
      NavHistoryNotifier.new,
    );

class NavHistoryNotifier extends Notifier<NavHistoryState> {
  @override
  NavHistoryState build() => const NavHistoryState();

  // add a new entry with the given path to the history stack and update currentIndex
  void push(String path) {
    final currHistState = state;
    final currIndex = currHistState.currentIndex;

    // we might have done UNDO many times, so now this new push must trim the forward history
    final toKeep = currIndex >= 0
        ? currHistState.entries.sublist(0, currIndex + 1)
        : <HistoryEntry>[];

    // Append new entry
    final updated = [...toKeep, HistoryEntry(path: path)];

    // if over limit, trim oldest entries
    final trimmed = updated.length > maxEntries
        ? updated.sublist(1, updated.length)
        : updated;

    state = currHistState.copyWith(
      entries: trimmed,
      currentIndex: trimmed.length - 1,
    );

    return;
  }

  // update currentIndex
  void undoRedo(String path) {
    final currHistState = state;

    // Check if we want to UNDO (go back)
    // Priority: UNDO takes precedence if path matches both prev and next
    // (e.g. A → B → A: pressing UNDO from the second A should go back to B, not forward)
    final prevEntry = currHistState.previous;
    if (prevEntry?.path == path) {
      state = currHistState.copyWith(
        currentIndex: currHistState.currentIndex - 1,
      );
      return;
    }

    // Check REDO (go forward) — only if UNDO didn't match
    final nextEntry = currHistState.next;
    if (nextEntry?.path == path) {
      state = currHistState.copyWith(
        currentIndex: currHistState.currentIndex + 1,
      );
    }

    return;
  }

  // Save scroll positions to a specific history entry by index.
  //
  // Used by LayoutManager.dispose() — by the time dispose() runs, currentIndex
  // has already moved to the new page. We therefore record the page's own index
  // (captured in initState) and save to that specific slot, not to currentIndex.
  //
  // No-ops silently if the index is out of range.
  void saveScrollPositionsAt(int index, Map<String, double> positions) {
    final currHistState = state;
    if (index < 0 || index >= currHistState.entries.length) return;

    final updated = List<HistoryEntry>.from(currHistState.entries);
    updated[index] = updated[index].addScrollPositions(positions);
    state = currHistState.copyWith(entries: updated);
  }

  // Save scroll positions to the current entry
  // @Pre: we must have already navigated to the new page (currentIndex updated) before saving positions
  // No-ops silently if history is empty (first navigation not yet registered).
  void saveScrollPositions(Map<String, double> positions) {
    final currHistState = state;
    // Guard: no entry to save to yet (cold start edge-case)
    if (currHistState.currentIndex < 0) return;

    final updated = List<HistoryEntry>.from(currHistState.entries);
    updated[currHistState.currentIndex] = updated[currHistState.currentIndex]
        .addScrollPositions(positions);

    state = currHistState.copyWith(entries: updated);
  }

  // Get scroll positions of the current entry
  // @Pre: we must have already navigated to the new page (currentIndex updated) before saving positions
  // Returns null if history is empty (first navigation not yet registered).
  Map<String, double>? getScrollPositions() {
    final currHistState = state;
    // On cold start the very first widget build may happen before redirect has
    // had a chance to call push().  Return null (= no saved positions) so the
    // page starts fresh rather than crashing.
    if (currHistState.currentIndex < 0) return null;

    // An entry is created with empty scroll positions so we can safely return the scroll positions without null check
    return currHistState.entries[currHistState.currentIndex].scrollPositions;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // NAVIGATION HELPERS for UNDO/REDO buttons
  // ═══════════════════════════════════════════════════════════════════════════

  /// Get the path to go back to (for UNDO button)
  /// Returns null if can't go back
  String? getBackPath() {
    return state.previous?.path;
  }

  /// Get the path to go forward to (for REDO button)
  /// Returns null if can't go forward
  String? getForwardPath() {
    return state.next?.path;
  }
}

// =============================================================================
// CONVENIENCE PROVIDERS
// =============================================================================

/// Whether back navigation is available — useful for enabling/disabling UNDO button
final canGoBackProvider = Provider<bool>((ref) {
  return ref.watch(navHistoryProvider).canGoBack;
});

/// Whether forward navigation is available — useful for enabling/disabling REDO button
final canGoForwardProvider = Provider<bool>((ref) {
  return ref.watch(navHistoryProvider).canGoForward;
});
