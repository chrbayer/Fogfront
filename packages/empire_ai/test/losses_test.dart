import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

void main() {
  test('losses are exactly the units that vanish against the will', () {
    var lost = 0;
    for (var seed = 0; seed < 3; seed++) {
      var state = newGame(
        GameConfig(seed: seed, players: 3, width: 40, height: 30),
      );
      final expected = [0, 0, 0];
      while (state.winner == null && state.turn < 150) {
        final turn = ComputerTurn(
          state,
          ComputerLevel.normal,
          onApplied: (step) {
            for (var p = 0; p < 3; p++) {
              // Whatever is left of the eliminated just disappears.
              if (!step.state.players[p].alive) {
                expected[p] = step.state.players[p].losses;
                continue;
              }
              final gone = state
                  .unitsOf(p)
                  .where((u) => !step.state.units.containsKey(u.id))
                  .length;
              final given = step
                  .eventsFor(p)
                  .where(
                    (e) =>
                        e is UnitLost && e.reason == LossReason.disbanded ||
                        e is CityAttacked &&
                            e.attackerOwner == p &&
                            e.result == CityAttackResult.captured,
                  )
                  .length;
              expected[p] += gone - given;
            }
            state = step.state;
          },
        );
        while (!turn.isOver) {
          turn.step();
        }
        state = turn.state;
        expect([for (final p in state.players) p.losses], expected);
      }
      lost += expected.fold(0, (a, b) => a + b);
      expect(state.history.length, state.turn);
    }
    expect(lost, greaterThan(100));
  });
}
