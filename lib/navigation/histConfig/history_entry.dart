///
/// History Entry Model
///
/// Represents a single entry in the navigation history stack.
/// Stores everything needed to restore the user's exact state when they go back.
///
/// FIELDS:
/// - [path] - Route path (e.g., '/', '/explore')
/// - [scrollPositions] - Map of scroll positions for all scrollable areas on the page.
///   This map enables multi-scroll support, storing positions for complex page hierarchies.
///   - **Structure**: Key-value pairs where keys are unique identifiers (strings) and values are doubles (pixels).
///   - **Purpose**: Allows restoration of all scroll positions during UNDO/REDO navigation, ensuring seamless user experience in apps with nested scroll views.
class HistoryEntry {
  final String path;
  final Map<String, double> scrollPositions;

  const HistoryEntry({required this.path, this.scrollPositions = const {}});

  /// Create a new entry with updated scroll positions (multi-scroll support)
  /// Merges new positions with existing ones
  HistoryEntry addScrollPositions(Map<String, double> positions) =>
      HistoryEntry(
        path: path,
        scrollPositions: {...scrollPositions, ...positions},
      );

  /// Get scroll positions
  Map<String, double> getScrollPositions() => scrollPositions;

  @override
  String toString() => 'HistoryEntry($path, scrolls: $scrollPositions)';
}
