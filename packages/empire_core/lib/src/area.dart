import 'grid.dart';
import 'ruleset.dart';

/// A place where new units gather by themselves. Square, as diagonal steps
/// count as one.
class RallyArea {
  const RallyArea({
    required this.id,
    required this.center,
    required this.radius,
    this.calls,
    this.only,
  });

  RallyArea.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      center = j['center'] as int,
      radius = j['radius'] as int,
      calls = j['calls'] as int?,
      only = domainOf(j);

  static Domain? domainOf(Map<String, dynamic> j) => switch (j['only']) {
    null => null,
    final d => Domain.values.byName(d as String),
  };

  /// Every area is named after a letter.
  static const most = 26;
  static const minRadius = 1, maxRadius = 4;

  /// Tells the areas of a player apart, from 0 to [most] - 1.
  final int id;
  final int center;
  final int radius;

  /// The player is told once as many units have gathered.
  final int? calls;

  /// Whether only troops or only ships gather here, null for both.
  final Domain? only;

  String get name => String.fromCharCode(0x41 + id);

  bool covers(Grid grid, int pos) => grid.distance(center, pos) <= radius;

  bool takes(Domain domain) => only == null || only == domain;

  Map<String, dynamic> toJson() => {
    'id': id,
    'center': center,
    'radius': radius,
    'calls': ?calls,
    'only': ?only?.name,
  };
}
