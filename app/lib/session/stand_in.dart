import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

/// One round of a guided game in which a computer moves for the player.
/// [wishes] are units it should build, the most wanted first.
typedef StandInTask = ({
  GameState state,
  List<ComputerLevel?> levels,
  List<UnitType> wishes,
});

/// Plays until the player is up again or the game is over. Runs in the
/// background where possible.
Future<GameState> Function(StandInTask task) runStandIn = kIsWeb
    ? (task) async {
        await Future<void>.delayed(Duration.zero);
        return playForPlayer(task);
      }
    : (task) => compute(playForPlayer, task);

GameState playForPlayer(StandInTask task) {
  var state = task.state;
  final me = state.currentPlayer, turn = state.turn;
  final computer = ComputerPlayer(ComputerLevel.hard);
  final kept = <int>{};
  for (final (city, type) in _fulfil(viewFor(state, me), task.wishes)) {
    if (state.cities[city]!.production != type) {
      if (applyCommand(state, me, SetProduction(city, type)) case Applied(
        state: final next,
      )) {
        state = next;
      }
    }
    kept.add(city);
  }
  // Far more than any turn needs: the game must go on in any case.
  for (
    var steps = 0;
    state.winner == null && state.currentPlayer == me && state.turn == turn;
    steps++
  ) {
    var command = steps < 5000
        ? computer.next(viewFor(state, me))
        : const EndTurn();
    // It is the player who decides about that.
    if (command is Resign) command = const EndTurn();
    // Every city is asked for only once.
    if (command is SetProduction && kept.contains(command.city)) continue;
    switch (applyCommand(state, me, command, autoCargo: false)) {
      case Applied(state: final next):
        state = next;
      case Rejected() when command is EndTurn:
        return state;
      case Rejected():
        computer.rejected(command);
    }
  }
  return playComputers((state: state, levels: task.levels)).state;
}

/// Which city builds which of the [wishes]. Most cities remain free to build
/// what the war needs.
List<(int city, UnitType type)> _fulfil(
  PlayerView view,
  List<UnitType> wishes,
) {
  final cities = view.ownCities.values.toList()
    ..sort((a, b) => a.progress - b.progress);
  final result = <(int, UnitType)>[];
  final most = (cities.length + 1) ~/ 3;
  for (final type in wishes) {
    if (result.length >= most) break;
    final possible = cities.where(
      (c) =>
          !result.any((r) => r.$1 == c.pos) &&
          (view.rules[type].domain != Domain.sea || view.isCoastal(c.pos)),
    );
    final city =
        possible.where((c) => c.production == type).firstOrNull ??
        possible.firstOrNull;
    if (city != null) result.add((city.pos, type));
  }
  return result;
}
