import 'dart:math';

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

/// Puts together who moved close to each other, so that the map can show them
/// at the same time: what fits into [across] times [down] fields. If there are
/// more than [most] such places, only those closest to what is [ours] count.
List<List<Passage>> scenesOf(
  List<Passage> passages,
  Grid grid, {
  required double across,
  required double down,
  required Iterable<int> ours,
  int most = 4,
}) {
  final scenes = <(Rectangle<int>, List<Passage>)>[];
  for (final p in passages) {
    if (p.path.length < 2) continue;
    final area = boundsOf(p.path, grid);
    final at = scenes.indexWhere((s) {
      final both = s.$1.boundingBox(area);
      return both.width < across && both.height < down;
    });
    at < 0
        ? scenes.add((area, [p]))
        : scenes[at] = (scenes[at].$1.boundingBox(area), [...scenes[at].$2, p]);
  }
  if (scenes.length <= most) return [for (final s in scenes) s.$2];
  int distance(List<Passage> scene) => [
    for (final p in scene)
      for (final pos in ours) grid.distance(p.path.last, pos),
  ].fold(1 << 30, min);
  final near = [for (final s in scenes) s.$2]
    ..sort((a, b) => distance(a) - distance(b));
  final chosen = near.take(most).toSet();
  return [
    for (final s in scenes)
      if (chosen.contains(s.$2)) s.$2,
  ];
}

/// The fields around [path]; a single one has no width.
Rectangle<int> boundsOf(Iterable<int> path, Grid grid) => path
    .map((pos) => Rectangle(grid.x(pos), grid.y(pos), 0, 0))
    .reduce((a, b) => a.boundingBox(b));
