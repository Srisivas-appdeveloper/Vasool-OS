/// How today's pending customers should be ordered for the collector.
enum RouteSortMode {
  /// The collector's own drag-and-drop order for today.
  manual,

  /// Sorted by distance from the collector's current GPS position.
  nearest,

  /// Sorted by average completion rank over recent days — a simple,
  /// non-ML heuristic, not machine learning.
  learned,
}
