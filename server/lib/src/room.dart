import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';

import 'seat.dart';
import 'store.dart';

/// An open connection of a player.
abstract class Client {
  void send(ServerMessage message);

  /// Sends the reason and closes the connection.
  void refuse(ServerError error);
}

/// One game in memory. Everything that changes it runs one after another.
class Room {
  Room(this._store, this._game, {this.onWake})
    : _clients = List.filled(_game.seats.length, null);

  /// Missed turns in a row after which the computer takes over.
  static const maxMissed = 3;

  /// How many messages are kept.
  static const maxSaid = 20;

  /// Called when a player has to be told something: that their turn has begun,
  /// unless their own command led to it, that somebody has joined their game
  /// or that the game has started. The store knows it by then.
  final void Function(int seat)? onWake;

  final Store _store;
  final GameRecord _game;
  final List<Client?> _clients;
  Future<void> _last = Future.value();
  int _waiting = 0;

  /// Whether nobody would notice if the room was dropped from memory.
  bool get isIdle => _waiting == 0 && _clients.every((c) => c == null);

  List<Seat> get _seats => _game.seats;
  GameState? get _state => _game.state;

  Future<T> _run<T>(FutureOr<T> Function() action) {
    _waiting++;
    final result = _last.then((_) => action());
    _last = result.then((_) {}, onError: (_) {});
    return result.whenComplete(() => _waiting--);
  }

  // ------------------------------------------------------------- Information

  GameInfo infoFor(int seat) {
    final state = _state;
    return GameInfo(
      status: _game.status,
      seat: seat,
      seats: [
        for (final (i, s) in _seats.indexed)
          SeatInfo(
            name: s.name,
            kind: s.kind,
            connected: _clients[i] != null,
            away: s.away,
            missed: s.missed,
          ),
      ],
      code: _game.code,
      limitSeconds: _game.request.limitSeconds,
      turn: state?.turn ?? 0,
      currentPlayer: state?.currentPlayer ?? 0,
      winner: state?.winner,
      remainingSeconds: switch (_game.deadline) {
        null => null,
        final d => max(0, d.difference(DateTime.now()).inSeconds),
      },
      rules: _game.request.rules,
      sight: _game.request.sight,
      map: switch (_game.request.map) {
        final m? => DrawnMap(m.name, m.width, m.height),
        null => null,
      },
      said: _game.said,
    );
  }

  void _sendInfo() {
    for (final (i, client) in _clients.indexed) {
      client?.send(InfoMessage(infoFor(i)));
    }
  }

  void _sendState(int seat, [List<GameEvent> events = const []]) {
    final client = _clients[seat];
    if (client == null) return;
    final view = viewFor(_state!, seat);
    final names = _game.request.map?.names ?? const {};
    client.send(
      StateMessage(
        info: infoFor(seat),
        view: view,
        places: _game.status == GameStatus.finished
            ? names
            : {for (final pos in view.knownCities.keys) pos: ?names[pos]},
        report: _seats[seat].report,
        notices: _seats[seat].notices,
        events: events,
      ),
    );
  }

  void _sendStates([List<List<GameEvent>>? events]) {
    for (var i = 0; i < _seats.length; i++) {
      _sendState(i, events?[i] ?? const []);
    }
  }

  void _notice(NoticeKind kind, int seat) {
    for (final s in _seats) {
      if (s.kind == SeatKind.human) s.notices.add(Notice(kind, seat));
    }
  }

  // ------------------------------------------------------------- Connections

  Future<void> enter(int seat, Client client) => _run(() {
    _clients[seat]?.refuse(ServerError.replaced);
    _clients[seat] = client;
    if (_state != null) _sendState(seat);
    _sendInfo();
  });

  Future<void> exit(int seat, Client client) => _run(() {
    if (_clients[seat] != client) return;
    _clients[seat] = null;
    _sendInfo();
  });

  // ------------------------------------------------------------------- Lobby

  /// Whoever comes [fromList] only gets a seat meant for everybody. Those who
  /// were invited get one of these only if all others are taken.
  Future<ServerError?> join(
    String name,
    String ticket, {
    bool fromList = false,
  }) => _run(() async {
    if (_game.status != GameStatus.lobby) return ServerError.tooLate;
    var seat = fromList
        ? -1
        : _seats.indexWhere((s) => s.kind == SeatKind.open);
    if (seat < 0) seat = _seats.indexWhere((s) => s.kind == SeatKind.forAll);
    if (seat < 0) return ServerError.tooLate;
    _seats[seat]
      ..kind = SeatKind.human
      ..name = name;
    // Once full, everybody is told about the start instead.
    final wake = {if (!_isFull) 0};
    _store.save(_game, tickets: {seat: ticket}, wake: wake);
    _sendInfo();
    wake.forEach(_wake);
    if (_isFull) await _start();
    return null;
  });

  bool get _isFull => !_seats.any((s) => s.kind.isFree);

  void _wake(int seat) => onWake?.call(seat);

  Future<ServerError?> start(int seat) => _run(() async {
    if (seat != 0) return ServerError.notAllowed;
    if (_game.status != GameStatus.lobby) return ServerError.tooLate;
    return _start(by: seat);
  });

  Future<ServerError?> _start({int? by}) async {
    final state = await _createMap(_game.request, _seats.length);
    if (state == null) return ServerError.mapFailed;
    for (final (i, s) in _seats.indexed) {
      if (s.kind.isFree) s.kind = SeatKind.normal;
      if (s.kind.isComputer) s.name = 'Computer ${i + 1}';
    }
    _game
      ..state = state
      ..status = GameStatus.running
      ..code = null
      ..listing = null;
    await _advance(
      wake: {
        for (final (i, s) in _seats.indexed)
          if (s.kind == SeatKind.human && i != by) i,
      },
    );
    return null;
  }

  static Future<GameState?> _createMap(GameRequest request, int players) {
    final seed = Random.secure().nextInt(0x7FFFFFFF);
    if (request.map case final map?) {
      return Future.value(
        map.begin(
          seed,
          skipIdle: request.skipIdle,
          efficiencies: request.efficiencies,
        ),
      );
    }
    return Isolate.run(() {
      // Now and then no map fits; another seed usually helps.
      for (var i = 0; i < 5; i++) {
        try {
          return newGame(
            GameConfig(
              seed: seed ^ i,
              players: players,
              width: request.width,
              height: request.height,
              landPercent: request.landPercent,
              skipIdle: request.skipIdle,
              sight: request.sight,
              rules: request.rules,
              efficiencies: request.efficiencies,
            ),
          );
        } on ArgumentError {
          continue;
        }
      }
      return null;
    });
  }

  Future<ServerError?> leave(int seat) => _run(() {
    if (_game.status != GameStatus.lobby) return ServerError.tooLate;
    if (seat == 0) {
      delete();
      return null;
    }
    _store.removeTicket(_game.id, seat);
    // Free for the same people as before.
    _seats[seat] = Seat('', _game.request.others[seat - 1]);
    _store.save(_game);
    _clients[seat]?.refuse(ServerError.unknownTicket);
    _clients[seat] = null;
    _sendInfo();
    return null;
  });

  void delete() {
    _store.delete(_game.id);
    for (final c in _clients) {
      c?.refuse(ServerError.unknownTicket);
    }
    _clients.fillRange(0, _clients.length, null);
  }

  /// The creator hands out [ticket] for a player who lost theirs. Everyone
  /// is told, as this would also be a way to take over a seat.
  Future<ServerError?> replaceTicket(int by, int seat, String ticket) =>
      _run(() {
        if (by != 0) return ServerError.notAllowed;
        if (seat <= 0 ||
            seat >= _seats.length ||
            _seats[seat].kind != SeatKind.human) {
          return ServerError.badRequest;
        }
        _store.setTicket(_game.id, seat, ticket);
        _notice(NoticeKind.newTicket, seat);
        _store.save(_game);
        _clients[seat]?.refuse(ServerError.unknownTicket);
        _clients[seat] = null;
        _state == null ? _sendInfo() : _sendStates();
        return null;
      });

  // -------------------------------------------------------------------- Play

  Future<void> command(int seat, Client client, CommandMessage message) =>
      _run(() async {
        void answer(Violation? violation) {
          _clients[seat]?.send(ResultMessage(message.id, violation));
        }

        // Commands from a connection that has been replaced no longer count.
        if (_clients[seat] != client) return;
        final state = _state;
        if (state == null) return answer(Violation.notYourTurn);
        if (_seats[seat].lastCommand == message.id) return answer(null);
        switch (applyCommand(state, seat, message.command)) {
          case Rejected(:final reason):
            answer(reason);
          case final Applied result:
            _seats[seat]
              ..lastCommand = message.id
              ..missed = 0;
            _apply(seat, result);
            _updateDeadline();
            _store.save(_game);
            _sendStates([
              for (var p = 0; p < _seats.length; p++) result.eventsFor(p),
            ]);
            answer(null);
            await _advance(changed: false, by: seat);
        }
      });

  /// The player is there again and wants to play themselves.
  Future<void> back(int seat, Client client) => _run(() async {
    if (_clients[seat] != client) return;
    final s = _seats[seat];
    if (_game.status != GameStatus.running || (!s.away && s.missed == 0)) {
      return;
    }
    s.missed = 0;
    if (s.away) {
      s.away = false;
      _notice(NoticeKind.returned, seat);
    }
    await _advance();
  });

  /// Passes a message on to the other humans, also after the game.
  Future<void> say(int seat, Client client, Phrase phrase) => _run(() {
    if (_clients[seat] != client || _state == null) return;
    final said = _game.said;
    said.add(Said((said.lastOrNull?.nr ?? 0) + 1, seat, phrase, _state!.turn));
    if (said.length > maxSaid) said.removeAt(0);
    for (final (i, s) in _seats.indexed) {
      if (i == seat || s.kind != SeatKind.human) continue;
      s.notices.add(Notice(NoticeKind.said, seat, phrase: phrase));
      final messages = s.notices.where((n) => n.kind == NoticeKind.said);
      if (messages.length > maxSaid) s.notices.remove(messages.first);
    }
    _store.save(_game);
    _sendStates();
  });

  /// The whole state for the last human in a running game, and what the
  /// places are called. Null for everybody
  /// else: they could learn something about their opponents from it.
  Future<Map<String, dynamic>?> takeHome(int seat) => _run(() {
    final state = _state;
    if (state == null || _game.status != GameStatus.running) return null;
    for (final (i, s) in _seats.indexed) {
      final plays = s.kind == SeatKind.human && state.players[i].alive;
      if (plays != (i == seat)) return null;
    }
    return {
      'state': state.toJson(),
      'places': [
        for (final e in (_game.request.map?.names ?? const {}).entries)
          [e.key, e.value],
      ],
    };
  });

  /// Null as long as there is something to hide.
  Future<Review?> review() => _run(
    () => _game.status == GameStatus.finished ? Review.of(_state!) : null,
  );

  /// Ends the current turn if its time is up.
  Future<void> checkDeadline() => _run(() async {
    final deadline = _game.deadline;
    if (deadline == null || deadline.isAfter(DateTime.now())) return;
    final player = _state!.currentPlayer;
    final seat = _seats[player]..missed += 1;
    if (applyCommand(_state!, player, const EndTurn())
        case final Applied result) {
      _apply(player, result);
    }
    _notice(NoticeKind.missedTurn, player);
    if (seat.missed >= maxMissed) {
      seat.away = true;
      _notice(NoticeKind.away, player);
    }
    _game.deadline = null;
    await _advance();
  });

  /// After a restart: gives players some time and lets computers go on.
  Future<void> resume(Duration grace) => _run(() async {
    if (_game.status == GameStatus.lobby) {
      // The server went down between the last player and the start.
      if (_isFull) await _start();
      return;
    }
    final limit = _game.request.limitSeconds;
    if (_game.deadline case final deadline? when limit != null) {
      final least = DateTime.now().add(
        Duration(seconds: min(limit, grace.inSeconds)),
      );
      if (deadline.isBefore(least)) _game.deadline = least;
    }
    await _advance();
  });

  void _apply(int player, Applied result) {
    final before = _state!;
    final state = _game.state = result.state;
    final ended = state.currentPlayer != player || state.turn != before.turn;
    if (ended && before.currentPlayer == player) _seats[player].clearReport();
    for (final (p, s) in _seats.indexed) {
      s.tell(result.eventsFor(p));
    }
  }

  /// A new turn gets the full time, the current one keeps what is left.
  void _updateDeadline() {
    final state = _state!;
    if (_game.status != GameStatus.running ||
        state.winner != null ||
        _seats[state.currentPlayer].begun != state.turn) {
      _game.deadline = null;
    }
  }

  /// Lets computers move and opens the turn of the next human. Without any
  /// human present the game waits, as nobody would watch it.
  /// With [changed], players are told in any case. Those in [wake] have to
  /// know even if it is not their turn.
  Future<void> _advance({
    bool changed = true,
    int? by,
    Set<int> wake = const {},
  }) async {
    int? begun;
    final events = [for (final _ in _seats) <GameEvent>[]];
    while (true) {
      final state = _state!;
      final humans = [
        for (final (p, s) in _seats.indexed)
          if (s.kind == SeatKind.human && state.players[p].alive) s,
      ];
      if (state.winner != null || humans.isEmpty) {
        _game
          ..status = GameStatus.finished
          ..deadline = null;
        changed = true;
        break;
      }
      if (humans.every((s) => s.away)) {
        _game.deadline = null;
        break;
      }
      final levels = [for (final s in _seats) s.computer];
      if (isComputerUp(state, levels)) {
        final result = await _playComputers((state: state, levels: levels));
        changed = true;
        _game.state = result.state;
        // Never on behalf of a human who is just away.
        final offer = surrenderOffer(result.state, [
          for (final s in _seats) s.kind.isComputer,
        ]);
        if (offer != null) _game.state = offer.state;
        for (final (p, s) in _seats.indexed) {
          final news = [...result.events[p], ...?offer?.eventsFor(p)];
          s.tell(news);
          events[p].addAll(news);
        }
        continue;
      }
      final player = state.currentPlayer;
      final seat = _seats[player];
      if (seat.begun != state.turn) {
        changed = true;
        seat.begun = state.turn;
        begun = player;
        _game.deadline = null;
        // Standing orders come first, so the report covers them as well.
        if (applyCommand(state, player, const RunOrders())
            case final Applied result) {
          _apply(player, result);
          for (var p = 0; p < _seats.length; p++) {
            events[p].addAll(result.eventsFor(p));
          }
        }
        continue;
      }
      if (_game.request.limitSeconds case final limit?) {
        if (_game.deadline == null) {
          changed = true;
          _game.deadline = DateTime.now().add(Duration(seconds: limit));
        }
      }
      break;
    }
    if (!changed) return;
    final told = {
      ...wake,
      if (_game.status == GameStatus.running && begun != by) ?begun,
    };
    _store.save(_game, wake: told);
    _sendStates(events);
    told.forEach(_wake);
  }

  // Static, so that nothing but the task is sent to the other isolate.
  static Future<ComputerResult> _playComputers(ComputerTask task) =>
      Isolate.run(() => playComputers(task));
}
