import 'grid.dart';

/// Shortest path from [from] to [to], without the start field. [link] tells
/// whether one can get from a field to the one next to it.
///
/// [passable] decides about every field in between and the destination.
/// Returns null if there is no path. With [cost], entering a field takes that
/// many steps instead of one.
List<int>? findPath(
  Grid grid,
  int from,
  int to,
  bool Function(int) passable, {
  int Function(int)? cost,
  bool Function(int, int)? link,
}) {
  if (from == to) return const [];
  return findNearest(
    grid,
    from,
    passable,
    (pos) => pos == to,
    cost: cost,
    link: link,
  );
}

/// The number of steps from the nearest of [starts] to every field that can be
/// reached within [limit] steps, the starts included.
///
/// [passable] decides about every field that is entered, [through] whether the
/// way goes on from there.
Map<int, int> distances(
  Grid grid,
  Iterable<int> starts,
  int limit,
  bool Function(int) passable, {
  bool Function(int)? through,
  int Function(int)? cost,
  bool Function(int, int)? link,
}) {
  if (cost != null) {
    final (:steps, from: _) = _spread(
      grid,
      starts,
      passable,
      cost,
      limit: limit,
      through: through,
      link: link,
    );
    return steps;
  }
  final result = {for (final s in starts) s: 0};
  final queue = [...result.keys];
  for (var head = 0; head < queue.length; head++) {
    final current = queue[head];
    final steps = result[current]!;
    if (steps == limit) continue;
    if (steps > 0 && through != null && !through(current)) continue;
    for (final next in grid.neighbors(current)) {
      if (result.containsKey(next) || !passable(next)) continue;
      if (link != null && !link(current, next)) continue;
      result[next] = steps + 1;
      queue.add(next);
    }
  }
  return result;
}

/// Shortest path from [from] to the nearest other field that is [wanted].
List<int>? findNearest(
  Grid grid,
  int from,
  bool Function(int) passable,
  bool Function(int) wanted, {
  int Function(int)? cost,
  bool Function(int, int)? link,
}) {
  if (cost != null) {
    int? found;
    final (steps: _, from: came) = _spread(
      grid,
      [from],
      passable,
      cost,
      link: link,
      stop: (pos) {
        if (pos == from || !wanted(pos)) return false;
        found = pos;
        return true;
      },
    );
    if (found == null) return null;
    final path = <int>[];
    for (var p = found!; p != from; p = came[p]!) {
      path.add(p);
    }
    return path.reversed.toList();
  }
  final cameFrom = List<int>.filled(grid.size, -1);
  cameFrom[from] = from;
  final queue = [from];
  for (var head = 0; head < queue.length; head++) {
    final current = queue[head];
    for (final next in grid.neighbors(current)) {
      if (cameFrom[next] != -1 || !passable(next)) continue;
      if (link != null && !link(current, next)) continue;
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

/// Goes through the fields in the order of what it takes to get there.
({Map<int, int> steps, Map<int, int> from}) _spread(
  Grid grid,
  Iterable<int> starts,
  bool Function(int) passable,
  int Function(int) cost, {
  int? limit,
  bool Function(int)? through,
  bool Function(int)? stop,
  bool Function(int, int)? link,
}) {
  final steps = {for (final s in starts) s: 0};
  final from = <int, int>{};
  final done = <int>{};
  // Costs are small, so one list for each number of steps is enough.
  final waiting = [
    [...steps.keys],
  ];
  for (var now = 0; now < waiting.length; now++) {
    for (var i = 0; i < waiting[now].length; i++) {
      final current = waiting[now][i];
      if (steps[current] != now || !done.add(current)) continue;
      if (stop != null && stop(current)) return (steps: steps, from: from);
      if (now > 0 && through != null && !through(current)) continue;
      for (final next in grid.neighbors(current)) {
        if (done.contains(next) || !passable(next)) continue;
        if (link != null && !link(current, next)) continue;
        final then = now + cost(next);
        if (limit != null && then > limit) continue;
        if (steps[next] case final known? when known <= then) continue;
        steps[next] = then;
        from[next] = current;
        while (waiting.length <= then) {
          waiting.add([]);
        }
        waiting[then].add(next);
      }
    }
  }
  return (steps: steps, from: from);
}
