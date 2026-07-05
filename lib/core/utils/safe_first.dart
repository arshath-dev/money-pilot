/// Safe utility to get the first element of an iterable that matches the test,
/// or null if none match or empty.
/// This avoids reliance on extension methods which can fail at runtime
/// when resolved through transitive dependencies.
T? safeFirstWhere<T>(
  Iterable<T> items,
  bool Function(T item) test,
) {
  for (final item in items) {
    if (test(item)) return item;
  }
  return null;
}

/// Helper to safely get the first element without a condition.
T? safeFirst<T>(Iterable<T> items) {
  final iterator = items.iterator;
  if (iterator.moveNext()) return iterator.current;
  return null;
}
