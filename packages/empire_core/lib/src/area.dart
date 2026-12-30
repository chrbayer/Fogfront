import 'grid.dart';

/// A place where new units gather by themselves. Square, as diagonal steps
/// count as one.
class RallyArea {
  const RallyArea({
    required this.id,
    required this.center,
    required this.radius,
    this.calls,
  });

  RallyArea.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      center = j['center'] as int,
      radius = j['radius'] as int,
      calls = j['calls'] as int?;

  /// Every area is named after a letter.
  static const most = 26;
  static const minRadius = 1, maxRadius = 4;

  /// Tells the areas of a player apart, from 0 to [most] - 1.
  final int id;
  final int center;
  final int radius;

  /// The player is told once as many units have gathered.
  final int? calls;

  String get name => String.fromCharCode(0x41 + id);

  bool covers(Grid grid, int pos) => grid.distance(center, pos) <= radius;

  Map<String, dynamic> toJson() => {
    'id': id,
    'center': center,
    'radius': radius,
    'calls': ?calls,
  };
}
