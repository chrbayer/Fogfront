/// Geometry of a rectangular map without wrap-around.
///
/// A position is a single integer: `y * width + x`.
class Grid {
  const Grid(this.width, this.height);

  final int width;
  final int height;

  int get size => width * height;

  bool contains(int pos) => pos >= 0 && pos < size;
  int x(int pos) => pos % width;
  int y(int pos) => pos ~/ width;
  int at(int x, int y) => y * width + x;

  // Orthogonal steps first, so that equally long paths look straight.
  static const _steps = [
    (0, -1), (1, 0), (0, 1), (-1, 0), //
    (1, -1), (1, 1), (-1, 1), (-1, -1),
  ];

  /// The up to eight neighbours of [pos], always in the same order.
  Iterable<int> neighbors(int pos) sync* {
    final px = x(pos), py = y(pos);
    for (final (dx, dy) in _steps) {
      final nx = px + dx, ny = py + dy;
      if (nx >= 0 && ny >= 0 && nx < width && ny < height) yield at(nx, ny);
    }
  }

  /// Number of moves between two positions; diagonals cost one.
  int distance(int a, int b) {
    final dx = (x(a) - x(b)).abs(), dy = (y(a) - y(b)).abs();
    return dx > dy ? dx : dy;
  }

  /// All positions at most [radius] away from [pos], including [pos].
  Iterable<int> within(int pos, int radius) sync* {
    final px = x(pos), py = y(pos);
    for (var ny = py - radius; ny <= py + radius; ny++) {
      if (ny < 0 || ny >= height) continue;
      for (var nx = px - radius; nx <= px + radius; nx++) {
        if (nx >= 0 && nx < width) yield at(nx, ny);
      }
    }
  }
}
