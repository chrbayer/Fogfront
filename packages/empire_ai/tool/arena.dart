// Lets computer players fight each other and prints a summary.
// dart run tool/arena.dart [games] [maxTurns] [firstSeed] [land]
// [levels, e.g. normal,easy] [width] [height]
import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';

void main(List<String> args) {
  int arg(int i, int or) => args.length > i ? int.parse(args[i]) : or;
  final games = arg(0, 6), maxTurns = arg(1, 500), first = arg(2, 0);
  final levels = args.length > 4
      ? [for (final n in args[4].split(',')) ComputerLevel.values.byName(n)]
      : [ComputerLevel.normal, ComputerLevel.normal];
  final wins = List.filled(levels.length, 0);
  for (var seed = first; seed < first + games; seed++) {
    var s = newGame(
      GameConfig(
        seed: seed,
        players: levels.length,
        landPercent: arg(3, 35),
        width: arg(5, 60),
        height: arg(6, 40),
      ),
    );
    // Swapping sides evens out unfair starts.
    int slot(int player) => (player + seed) % levels.length;
    final watch = Stopwatch()..start();
    var slowest = 0, turns = 0;
    final log = <String>[];
    while (s.winner == null && s.turn <= maxTurns) {
      final before = watch.elapsedMilliseconds;
      final turn = s.turn;
      s = playComputerTurn(s, levels[slot(s.currentPlayer)]);
      turns++;
      final took = watch.elapsedMilliseconds - before;
      if (took > slowest) slowest = took;
      if (s.turn ~/ 50 > turn ~/ 50) {
        log.add(
          [
            for (var p = 0; p < levels.length; p++)
              '${s.cities.values.where((c) => c.owner == p).length}c'
                  '${s.unitsOf(p).length}u',
          ].join(':'),
        );
      }
    }
    if (s.winner != null) wins[slot(s.winner!)]++;
    print(
      'seed $seed: winner ${s.winner == null ? '-' : '${levels[slot(s.winner!)].name}/${s.winner}'} turn ${s.turn}'
      ' avg ${(watch.elapsedMilliseconds / turns).toStringAsFixed(1)} ms'
      ' max $slowest ms  ${log.join(' ')}',
    );
  }
  print('wins per level: $wins');
}
