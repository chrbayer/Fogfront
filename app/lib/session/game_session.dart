import 'dart:async';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/foundation.dart';

import 'campaign.dart';
import 'computers.dart';
import 'guide.dart';
import 'new_session.dart';
import 'workshop.dart';

/// A running game as the interface sees it, no matter where it is played.
///
/// Only ever exposes what the current [view] owner may know.
abstract class GameSession extends ChangeNotifier {
  List<String> get names;

  /// What the player in front of the device knows.
  PlayerView get view;

  int get turn => view.turn;

  /// Whether the game is over for the player in front of the device.
  bool get isOver;

  /// Who is shown as the winner. Null for a defeat.
  int? get victor;

  /// Whether the device never changes hands.
  bool get isSolo;

  /// True while the device is being handed over. Nothing of the game may be
  /// shown then.
  bool get locked;

  /// True while computer players are thinking. No commands are possible then.
  bool get busy;

  /// What happened to the player since their last turn and during this one.
  List<GameEvent> get report;

  /// What happened to the players themselves in that time.
  List<Notice> get notices => const [];

  /// What just happened, for showing it at once.
  Stream<List<GameEvent>> get events;

  /// Fields the player is told to care about.
  Set<int> get goals => const {};

  /// Returns null if the command was carried out.
  Future<Violation?> send(Command command);

  /// The next player confirms that they hold the device.
  Future<void> unlock();

  /// Continues a game in which a computer has to move first.
  Future<void> resume();
}

/// A game on this device: humans take turns with it, computers play in between.
class LocalSession extends GameSession {
  LocalSession.start({
    required this.id,
    required this.names,
    required this._state,
    List<ComputerLevel?>? computers,
    this.guide,
    this.config,
    this.mission,
    this.map,
    this.placesOnline,
  }) : computers = computers ?? List.filled(names.length, null),
       _pending = [for (final _ in names) []] {
    _viewer = _nextHuman();
  }

  LocalSession.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      names = (j['names'] as List).cast<String>(),
      computers = [
        // Missing in games from before there were computer players.
        for (final level
            in j['computers'] as List? ??
                List.filled((j['names'] as List).length, null))
          level == null ? null : ComputerLevel.values.byName(level as String),
      ],
      _state = GameState.fromJson(j['state'] as Map<String, dynamic>),
      _gaveUp = j['gaveUp'] as int?,
      config = configFromJson(j['config']),
      mission = switch (j['mission']) {
        final Map<String, dynamic> m => MissionRun.fromJson(m),
        _ => null,
      },
      map = switch (j['map']) {
        final Map<String, dynamic> m => Draft.fromJson(m),
        _ => null,
      },
      placesOnline = switch (j['places']) {
        null => null,
        final list => placesFromJson(list),
      },
      guide = switch (j['guide']) {
        final Map<String, dynamic> g => Guide.fromJson(g),
        _ => null,
      },
      _pending = [
        for (final list in j['pending'] as List)
          [
            for (final e in list as List)
              GameEvent.fromJson(e as Map<String, dynamic>),
          ],
      ] {
    _viewer = _nextHuman();
    _locked = !isOver;
  }

  final String id;
  @override
  final List<String> names;

  /// Null for every human.
  final List<ComputerLevel?> computers;

  /// How the game was set up. Missing in missions and older games.
  final GameConfig? config;

  /// Only in missions with hints, and in the guided games of older versions.
  final Guide? guide;

  /// Only in the campaign.
  final MissionRun? mission;

  /// The map a player has made for it, null for all others.
  final Draft? map;

  /// The same names as before in a game that was fetched from a server.
  final Map<int, String>? placesOnline;

  /// What the cities are called, null if nobody has given them names.
  Map<int, String>? get places =>
      map?.places ?? mission?.mission.names ?? placesOnline;

  @override
  Set<int> get goals => isOver ? const {} : mission?.goalsOf(view) ?? const {};

  /// Has the progress shown and saved.
  void guideChanged() => notifyListeners();

  GameState _state;

  /// The turn in which the player gave up and had the game played to its end.
  int? get gaveUp => _gaveUp;
  int? _gaveUp;

  /// Per player: what they have not been told yet.
  final List<List<GameEvent>> _pending;
  late int _viewer;
  bool _locked = true;
  bool _busy = false;
  bool _disposed = false;
  List<GameEvent> _report = const [];
  PlayerView? _view;
  final _events = StreamController<List<GameEvent>>.broadcast(sync: true);

  @override
  int get turn => _state.turn;

  /// Whether somebody won or no human is left.
  @override
  bool get isOver =>
      _state.winner != null || !hasHumans(_state, computers) || gaveUp != null;

  @override
  bool get isSolo => computers.where((c) => c == null).length == 1;

  /// Whether the winner is a human. Null while the game goes on.
  bool? get humanWon => isOver
      ? _state.winner != null && computers[_state.winner!] == null
      : null;

  @override
  int? get victor => humanWon ?? false ? _state.winner : null;

  /// The whole story. Null while there is something to hide.
  Review? get review => isOver ? Review.of(_state) : null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'names': names,
    'computers': [for (final c in computers) c?.name],
    'state': _state.toJson(),
    'guide': ?guide?.toJson(),
    'mission': ?mission?.toJson(),
    'map': ?map?.toJson(),
    if (placesOnline case final places?)
      'places': [
        for (final e in places.entries) [e.key, e.value],
      ],
    if (config case final config?) 'config': configToJson(config),
    'gaveUp': ?_gaveUp,
    'pending': [
      for (final (p, list) in _pending.indexed)
        [
          // Whoever is in the middle of a turn gets the report again.
          if (p == _viewer && !_locked && !_busy && !isOver)
            for (final e in _report) e.toJson(),
          for (final e in list) e.toJson(),
        ],
    ],
  };

  @override
  PlayerView get view => _view ??= viewFor(_state, _viewer);

  @override
  bool get locked => _locked;

  @override
  bool get busy => _busy;

  @override
  List<GameEvent> get report => _report;

  @override
  Stream<List<GameEvent>> get events => _events.stream;

  /// The human whose turn it is or will be next; the winner if there is one.
  int _nextHuman() {
    final winner = _state.winner;
    if (winner != null && computers[winner] == null) return winner;
    for (var i = 0; i < names.length; i++) {
      final p = (_state.currentPlayer + i) % names.length;
      if (computers[p] == null && _state.players[p].alive) return p;
    }
    return computers.indexOf(null);
  }

  @override
  Future<Violation?> send(Command command) async {
    if (_locked || _busy) return Violation.notYourTurn;
    if (isOver) return Violation.gameOver;
    switch (applyCommand(_state, _viewer, command)) {
      case Rejected(:final reason):
        return reason;
      case final Applied result:
        final before = _state.turn;
        _state = result.state;
        _view = null;
        if (command is Resign) mission?.gaveUp = true;
        _judge();
        // The others may have had nothing to do.
        final nextTurn =
            _state.currentPlayer != _viewer || _state.turn != before;
        for (var p = 0; p < names.length; p++) {
          if (p != _viewer || nextTurn) _remember(p, result.eventsFor(p));
        }
        if (nextTurn || isOver) {
          await _passOn();
        } else {
          final own = result.eventsFor(_viewer);
          _report = [..._report, ...own];
          notifyListeners();
          _events.add(own);
        }
        return null;
    }
  }

  /// Rounds after which even computers will hardly come to a decision.
  static const _maxRounds = 400;

  /// Gives up, and computers play the game to its end: how would it have gone
  /// on? Calls [onTurn] now and then. Until the end nothing changes, so it can
  /// be called off as long as [cancelled] says so. Returns whether it ended.
  Future<bool> playOut({
    required void Function(int turn) onTurn,
    required bool Function() cancelled,
  }) async {
    if (_busy || isOver) return false;
    final from = _state.turn;
    // The player is replaced by one as good as the best opponent.
    final level =
        ComputerLevel.values[computers.nonNulls
            .map((c) => c.index)
            .fold(ComputerLevel.normal.index, (a, b) => a > b ? a : b)];
    final before = _state;
    var state = _state;
    while (state.winner == null && state.turn < from + _maxRounds) {
      state = await runWithoutHumans((
        state: state,
        level: level,
        rounds: kIsWeb ? 1 : 5,
      ));
      if (_disposed || cancelled() || !identical(before, _state)) return false;
      onTurn(state.turn);
    }
    _state = state;
    _gaveUp = from;
    _view = null;
    _locked = false;
    _report = const [];
    notifyListeners();
    return true;
  }

  /// The goal of a mission ends the game for everybody.
  void _judge() {
    final run = mission;
    if (run == null) return;
    run.judge(_state);
    if (run.won case final won? when _state.winner == null) {
      final winner = won
          ? computers.indexOf(null)
          : computers.indexWhere((c) => c != null);
      _state = _state.clone()..winner = winner;
      _view = null;
    }
  }

  void _remember(int player, List<GameEvent> events) {
    if (computers[player] == null) _pending[player].addAll(events);
  }

  /// Lets the computers play and hands over to the next human.
  Future<void> _passOn({bool resuming = false}) async {
    final previous = _viewer;
    if (mission?.mission.isAlone ?? false) {
      while (_state.winner == null && isComputerUp(_state, computers)) {
        final idle = applyCommand(
          _state,
          _state.currentPlayer,
          const EndTurn(),
        );
        if (idle is! Applied) break;
        _state = idle.state;
        _view = null;
      }
      _judge();
    }
    if (!isOver && isComputerUp(_state, computers)) {
      _busy = true;
      // Whoever is next must not see the map of the previous player.
      if (!isSolo) _locked = true;
      notifyListeners();
      final result = await runComputers((state: _state, levels: computers));
      if (_disposed) return;
      _busy = false;
      _state = result.state;
      _view = null;
      for (var p = 0; p < names.length; p++) {
        _remember(p, result.events[p]);
      }
      // In training there may be next to nobody to give up.
      final isTraining = switch (mission?.id) {
        MissionId(:final part) => part.teaches,
        _ => false,
      };
      final offer = isTraining
          ? null
          : surrenderOffer(_state, [for (final c in computers) c != null]);
      if (offer != null) {
        _state = offer.state;
        for (var p = 0; p < names.length; p++) {
          _remember(p, offer.eventsFor(p));
        }
      }
      _judge();
    }
    if (isOver) {
      _locked = false;
      // Nobody left to win: show the last player their own map.
      if (humanWon!) _viewer = _state.winner!;
      _report = List.of(_pending[_viewer]);
    } else {
      _viewer = _state.currentPlayer;
      _locked = resuming || _viewer != previous;
      if (_locked) {
        _report = const [];
      } else {
        _beginTurn();
      }
    }
    _view = null;
    if (!_disposed) notifyListeners();
  }

  @override
  Future<void> resume() async {
    if (_busy || !isComputerUp(_state, computers)) return;
    await _passOn(resuming: true);
  }

  @override
  Future<void> unlock() async {
    if (!_locked || _busy) return;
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
        _remember(p, result.eventsFor(p));
      }
      _judge();
    }
    _report = List.of(_pending[_viewer]);
    _pending[_viewer].clear();
  }

  @override
  void dispose() {
    _disposed = true;
    _events.close();
    super.dispose();
  }
}
