import 'grid.dart';

/// Shortest path from [from] to [to], without the start field.
///
/// [passable] decides about every field in between and the destination.
/// Returns null if there is no path.
List<int>? findPath(Grid grid, int from, int to, bool Function(int) passable) {
  if (from == to) return const [];
  return findNearest(grid, from, passable, (pos) => pos == to);
}

/// Shortest path from [from] to the nearest other field that is [wanted].
List<int>? findNearest(
  Grid grid,
  int from,
  bool Function(int) passable,
  bool Function(int) wanted,
) {
  final cameFrom = List<int>.filled(grid.size, -1);
  cameFrom[from] = from;
  final queue = [from];
  for (var head = 0; head < queue.length; head++) {
    final current = queue[head];
    for (final next in grid.neighbors(current)) {
      if (cameFrom[next] != -1 || !passable(next)) continue;
      cameFrom[next] = current;
      if (wanted(next)) {
        final path = <int>[];
        for (var p = next; p != from; p = cameFrom[p]) {
          path.add(p);
        }
        return path.reversed.toList();
      }
      queue.add(next);
    }
  }
  return null;
}
