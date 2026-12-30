import 'package:empire_core/empire_core.dart';

/// The way of a foreign unit as far as the player saw it.
class Passage {
  Passage(this.owner, this.type, this.path, {this.found = false});

  final int owner;
  final UnitType type;

  /// All fields where it was seen, the last one at the end.
  final List<int> path;

  /// Whether it did not move into sight, but own units came across it.
  final bool found;

  /// Whether it moved on to where nobody sees it.
  bool left = false;

  /// The last report about it, null if it had been in sight before.
  EnemySighted? sighting;
}

/// A unit that is out of sight for so few steps is taken for the same one.
const _gap = 4;

/// Puts together what [report] tells about each foreign unit. Reports do not
/// say which unit it was, but every step begins where the last one ended.
List<Passage> passagesOf(List<GameEvent> report, Grid grid, int player) {
  final all = <Passage>[];
  Passage? last(int owner, UnitType type, bool Function(Passage) where) => all
      .reversed
      .where((p) => p.owner == owner && p.type == type && where(p))
      .firstOrNull;
  for (final e in report) {
    switch (e) {
      case UnitMoved(:final owner, :final type, :final from, :final to)
          when owner != player:
        var way = from == null
            ? last(
                owner,
                type,
                (p) => p.left && grid.distance(p.path.last, to!) <= _gap,
              )
            : last(owner, type, (p) => !p.left && p.path.last == from);
        if (way == null) {
          way = Passage(owner, type, [from ?? to!]);
          all.add(way);
        }
        way.left = to == null;
        if (to != null && way.path.last != to) way.path.add(to);
      case EnemySighted(:final owner, :final type, :final pos):
        var way = last(owner, type, (p) => !p.left && p.path.last == pos);
        if (way == null) {
          way = Passage(owner, type, [pos], found: true);
          all.add(way);
        }
        way.sighting = e;
      case _:
    }
  }
  return all;
}

/// Those who were reported and are out of sight by now, unless own units have
/// come across them since.
List<Passage> goneBy(List<Passage> passages, Grid grid, RuleSet rules) => [
  for (final (i, p) in passages.indexed)
    if (p.left &&
        p.sighting != null &&
        !passages
            .skip(i + 1)
            .any(
              (o) =>
                  o.found &&
                  o.owner == p.owner &&
                  o.type == p.type &&
                  grid.distance(o.path.first, p.path.last) <=
                      rules[p.type].speed,
            ))
      p,
];
