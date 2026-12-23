import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

/// A running game as the interface sees it, no matter where it is played.
///
/// Only ever exposes what the current [view] owner may know.
abstract class GameSession extends ChangeNotifier {
  List<String> get names;

  /// What the player in front of the device knows.
  PlayerView get view;

  /// True while the device is being handed over. Nothing of the game may be
  /// shown then.
  bool get locked;

  /// What happened to the player since their last turn and during this one.
  List<GameEvent> get report;

  /// Events caused by the player's own commands.
  Stream<List<GameEvent>> get events;

  /// Returns null if the command was carried out.
  Future<Violation?> send(Command command);

  /// The next player confirms that they hold the device.
  Future<void> unlock();
}

/// A game on this device, passed from player to player.
class LocalSession extends GameSession {
  LocalSession.start({
    required this.id,
    required this.names,
    required GameState state,
  }) : _state = state,
       _pending = [for (final _ in names) []],
       _viewer = state.currentPlayer;

  LocalSession.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      names = (j['names'] as List).cast<String>(),
      _state = GameState.fromJson(j['state'] as Map<String, dynamic>),
      _pending = [
        for (final list in j['pending'] as List)
          [
            for (final e in list as List)
              GameEvent.fromJson(e as Map<String, dynamic>),
          ],
      ] {
    _viewer = _state.currentPlayer;
    _locked = _state.winner == null;
  }

  final String id;
  @override
  final List<String> names;

  GameState _state;

  /// Per player: what they have not been told yet.
  final List<List<GameEvent>> _pending;
  late int _viewer;
  bool _locked = true;
  List<GameEvent> _report = const [];
  PlayerView? _view;
  final _events = StreamController<List<GameEvent>>.broadcast(sync: true);

  int get turn => _state.turn;
  bool get isOver => _state.winner != null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'names': names,
    'state': _state.toJson(),
    'pending': [
      for (final list in _pending) [for (final e in list) e.toJson()],
    ],
  };

  @override
  PlayerView get view => _view ??= viewFor(_state, _viewer);

  @override
  bool get locked => _locked;

  @override
  List<GameEvent> get report => _report;

  @override
  Stream<List<GameEvent>> get events => _events.stream;

  @override
  Future<Violation?> send(Command command) async {
    if (_locked) return Violation.notYourTurn;
    switch (applyCommand(_state, _viewer, command)) {
      case Rejected(:final reason):
        return reason;
      case final Applied result:
        final before = _state.turn;
        _state = result.state;
        _view = null;
        final passedOn = _state.currentPlayer != _viewer;
        // The others may have had nothing to do.
        final nextTurn = passedOn || _state.turn != before;
        for (var p = 0; p < names.length; p++) {
          if (p != _viewer || nextTurn) _pending[p].addAll(result.eventsFor(p));
        }
        final own = result.eventsFor(_viewer);
        if (isOver) {
          _viewer = _state.winner!;
        } else if (passedOn) {
          _viewer = _state.currentPlayer;
          _locked = true;
          _report = const [];
        } else if (nextTurn) {
          _beginTurn();
        } else {
          _report = [..._report, ...own];
        }
        notifyListeners();
        if (!nextTurn) _events.add(own);
        return null;
    }
  }

  @override
  Future<void> unlock() async {
    if (!_locked) return;
    _locked = false;
    _beginTurn();
    notifyListeners();
  }

  /// Carries out standing orders first, so the report covers them as well.
  void _beginTurn() {
    if (applyCommand(_state, _viewer, const RunOrders())
        case final Applied result) {
      _state = result.state;
      _view = null;
      for (var p = 0; p < names.length; p++) {
        _pending[p].addAll(result.eventsFor(p));
      }
    }
    _report = List.of(_pending[_viewer]);
    _pending[_viewer].clear();
  }

  @override
  void dispose() {
    _events.close();
    super.dispose();
  }
}
