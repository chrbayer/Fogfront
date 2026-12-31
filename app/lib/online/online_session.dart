import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/client.dart';

import '../session/game_session.dart';

/// A game on a server. Before the start there is only [info].
class OnlineSession extends GameSession {
  OnlineSession(this._connection) {
    _connection.messages.listen(_received);
    _connection.changes.listen((_) => notifyListeners());
  }

  final GameConnection _connection;
  final _events = StreamController<List<GameEvent>>.broadcast(sync: true);
  GameInfo? _info;
  StateMessage? _state;
  DateTime? _deadline;

  Uri get server => _connection.server;
  String get ticket => _connection.ticket;

  bool get hasInfo => _info != null;
  bool get hasStarted => _state != null;
  GameInfo get info => _info!;
  SeatInfo get me => info.seats[info.seat];

  bool get online => _connection.online;
  ServerError? get error => _connection.error;

  /// Until the current turn runs out, if it does.
  Duration? get timeLeft {
    final left = _deadline?.difference(DateTime.now());
    return left != null && left.isNegative ? Duration.zero : left;
  }

  void _received(ServerMessage message) {
    final first = _info == null;
    switch (message) {
      case InfoMessage():
        _info = message.info;
      case StateMessage():
        _info = message.info;
        _state = message;
      case _:
        return;
    }
    _deadline = switch (info.remainingSeconds) {
      null => null,
      final s => DateTime.now().add(Duration(seconds: s)),
    };
    // Opening the game is a sign of life.
    if (first && (me.away || me.missed > 0)) takeOver();
    notifyListeners();
    if (message is StateMessage && message.events.isNotEmpty) {
      _events.add(message.events);
    }
  }

  /// Plays again instead of the computer.
  void takeOver() => _connection.back();

  /// Whether another human takes part who could read a message.
  bool get hasCompany => info.seats.indexed.any(
    (s) => s.$1 != info.seat && s.$2.kind == SeatKind.human,
  );

  /// Whether only computers are left besides the player.
  bool get isLastHuman => !info.seats.indexed.any(
    (s) => s.$1 != info.seat && s.$2.kind == SeatKind.human && view.alive[s.$1],
  );

  void say(Phrase phrase) => _connection.say(phrase);

  void retry() => _connection.retry();

  /// To be called when the app returns to the foreground.
  void check() => _connection.check();

  /// What the cities are called that the player has found, by field.
  Map<int, String> get places => _state!.places;

  @override
  List<String> get names => info.names;
  @override
  PlayerView get view => _state!.view;
  @override
  bool get isOver => view.winner != null || !view.alive[view.player];
  @override
  int? get victor => view.winner;
  @override
  bool get isSolo => true;
  @override
  bool get locked => false;
  @override
  bool get busy => false;
  @override
  List<GameEvent> get report => _state!.report;
  @override
  List<Notice> get notices => _state!.notices;
  @override
  Stream<List<GameEvent>> get events => _events.stream;
  @override
  Future<Violation?> send(Command command) => _connection.send(command);
  @override
  Future<void> unlock() async {}
  @override
  Future<void> resume() async {}

  @override
  void dispose() {
    unawaited(_connection.close());
    unawaited(_events.close());
    super.dispose();
  }
}
