// ignore_for_file: avoid_print
import 'package:empire_skirmish/empire_skirmish.dart';

/// How battles between two computers go: `dart run tool/duel.dart 100 small 1`.
void main(List<String> args) {
  final games = int.parse(args.firstOrNull ?? '40');
  final first = int.parse(args.elementAtOrNull(2) ?? '1');
  for (final size in BattleSize.values) {
    if (args.length > 1 && args[1] != size.name) continue;
    for (final (name, fog, a, b) in [
      ('strong-strong fog', true, true, true),
      ('strong-strong open', false, true, true),
      ('strong-weak fog', true, true, false),
    ]) {
      final wins = [0, 0], ends = <int>[], bought = <TroopType, int>{};
      var open = 0, byRout = 0, slowest = 0, strongWins = 0;
      for (var seed = first; seed < first + games; seed++) {
        final battle = newBattle(seed, size: size, fog: fog);
        // Both sides take turns at being first.
        final swap = a != b && seed.isEven;
        final captains = [
          Captain(battle, isStrong: swap ? b : a, seed: seed),
          Captain(battle, isStrong: swap ? a : b, seed: seed + 999),
        ];
        while (battle.winner == null && battle.turn <= 80) {
          final watch = Stopwatch()..start();
          final c = captains[battle.player].next();
          if (watch.elapsedMilliseconds > slowest) {
            slowest = watch.elapsedMilliseconds;
          }
          if (c is Buy) bought.update(c.type, (n) => n + 1, ifAbsent: () => 1);
          if (battle.apply(c) == null) throw StateError('$seed $c');
        }
        if (battle.winner case final w?) {
          wins[w]++;
          ends.add(battle.turn);
          if (w == (swap ? 1 : 0)) strongWins++;
          if (battle.of(1 - w).isEmpty) byRout++;
        } else {
          open++;
        }
      }
      ends.sort();
      final all = bought.values.fold(0, (a, b) => a + b);
      print(
        '${size.name} $name: first $wins second, first named won $strongWins, '
        'open $open, rout $byRout, turns ${ends.firstOrNull} '
        '${ends.isEmpty ? '-' : ends[ends.length ~/ 2]} ${ends.lastOrNull}, '
        'slowest $slowest ms, '
        '${{for (final t in TroopType.values) t.name: (bought[t] ?? 0) * 100 ~/ all}}',
      );
    }
  }
}
