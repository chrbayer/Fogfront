import 'dart:math';

import 'package:empire_core/empire_core.dart';

/// From [turn] to the end, [player] always had more cities than anybody else.
typedef TurningPoint = ({int turn, int player});

/// When the game was decided, as far as cities can tell. Null if nobody was
/// ahead in the end.
TurningPoint? turningPoint(List<Frame> frames) {
  int lead(Frame f, int player) =>
      f.tallies[player].cities -
      [
        for (final (p, t) in f.tallies.indexed)
          if (p != player) t.cities,
      ].fold(0, max);
  final last = frames.last;
  for (var p = 0; p < last.tallies.length; p++) {
    if (lead(last, p) <= 0) continue;
    final before = frames.lastIndexWhere((f) => lead(f, p) <= 0);
    return (turn: frames[before + 1].turn, player: p);
  }
  return null;
}

/// The type that won most fights, the one with fewer losses first. Null if
/// there was no victory.
({UnitType type, Score score})? bestUnit(FightRecord record) => bestOf({
  for (final MapEntry(key: type, value: fights) in record.units.entries)
    type: FightRecord.totalOf(fights),
});

({UnitType type, Score score})? bestOf(Map<UnitType, Score> units) {
  ({UnitType type, Score score})? best;
  for (final MapEntry(key: type, value: score) in units.entries) {
    if (score.won == 0) continue;
    if (best == null ||
        score.won > best.score.won ||
        score.won == best.score.won && score.lost < best.score.lost) {
      best = (type: type, score: score);
    }
  }
  return best;
}
