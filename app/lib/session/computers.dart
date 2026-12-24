import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

/// Everything needed to let the computer players move. A null level means
/// that a human plays.
typedef ComputerTask = ({GameState state, List<ComputerLevel?> levels});

/// The state after the last computer turn and what each human noticed.
typedef ComputerResult = ({GameState state, List<List<GameEvent>> events});

/// Whether a computer has to move and any human is left to play against.
bool isComputerUp(GameState state, List<ComputerLevel?> levels) =>
    state.winner == null &&
    levels[state.currentPlayer] != null &&
    hasHumans(state, levels);

bool hasHumans(GameState state, List<ComputerLevel?> levels) => [
  for (var p = 0; p < levels.length; p++)
    levels[p] == null && state.players[p].alive,
].contains(true);

/// Plays until a human is up. Runs in the background where possible, so the
/// interface stays responsive.
Future<ComputerResult> Function(ComputerTask task) runComputers = kIsWeb
    ? playComputersInSteps
    : (task) => compute(playComputers, task);

ComputerResult playComputers(ComputerTask task) {
  final run = _Run(task);
  while (run.step()) {}
  return run.result;
}

/// Browsers offer no second thread, so this pauses to let them draw.
Future<ComputerResult> playComputersInSteps(ComputerTask task) async {
  final run = _Run(task);
  final watch = Stopwatch()..start();
  while (run.step()) {
    if (watch.elapsedMilliseconds < 12) continue;
    await Future<void>.delayed(Duration.zero);
    watch.reset();
  }
  return run.result;
}

class _Run {
  _Run(ComputerTask task)
    : _state = task.state,
      _levels = task.levels,
      _events = [for (final _ in task.levels) []];

  GameState _state;
  final List<ComputerLevel?> _levels;
  final List<List<GameEvent>> _events;
  ComputerTurn? _turn;

  ComputerResult get result => (state: _state, events: _events);

  /// Carries out one command. False if no computer has to move.
  bool step() {
    if (!isComputerUp(_state, _levels)) return false;
    final turn = _turn ??= ComputerTurn(
      _state,
      _levels[_state.currentPlayer]!,
      onApplied: (step) {
        for (var p = 0; p < _levels.length; p++) {
          if (_levels[p] == null) _events[p].addAll(step.eventsFor(p));
        }
      },
    );
    turn.step();
    _state = turn.state;
    if (turn.isOver) _turn = null;
    return true;
  }
}
