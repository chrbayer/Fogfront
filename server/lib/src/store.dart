import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';
import 'package:sqlite3/sqlite3.dart';

import 'seat.dart';

/// One game as it is stored.
class GameRecord {
  GameRecord({
    required this.id,
    required this.status,
    required this.code,
    required this.request,
    required this.seats,
    this.state,
    this.deadline,
    List<Said>? said,
  }) : said = said ?? [];

  final int id;
  GameStatus status;

  /// Null once nobody can join any more.
  String? code;

  /// Without the password.
  final GameRequest request;
  final List<Seat> seats;
  GameState? state;
  DateTime? deadline;

  /// The latest messages between the players.
  final List<Said> said;

  /// How many frames of the history are stored already.
  int _frames = 0;
}

/// All games in one SQLite file.
class Store {
  Store(String path) : _db = sqlite3.open(path) {
    _db.execute('PRAGMA journal_mode = WAL');
    _db.execute('PRAGMA foreign_keys = ON');
    final version = _db.userVersion;
    if (version > 3) {
      throw StateError('$path was written by a newer version of the server');
    }
    if (version == 0) {
      _db.execute('''
        CREATE TABLE games (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          status TEXT NOT NULL,
          code TEXT UNIQUE,
          request TEXT NOT NULL,
          seats TEXT NOT NULL,
          state TEXT,
          deadline INTEGER,
          updated INTEGER NOT NULL
        );
        CREATE INDEX games_deadline ON games (deadline);
        CREATE TABLE tickets (
          hash TEXT PRIMARY KEY,
          game INTEGER NOT NULL REFERENCES games (id) ON DELETE CASCADE,
          seat INTEGER NOT NULL,
          UNIQUE (game, seat)
        ) WITHOUT ROWID;
        PRAGMA user_version = 1;
      ''');
    }
    if (version < 2) {
      _db.execute('''
        ALTER TABLE tickets ADD COLUMN push TEXT;
        PRAGMA user_version = 2;
      ''');
    }
    if (version < 3) {
      // The history only ever grows, so it is not written again with every
      // command like the rest of the state.
      _db.execute('''
        ALTER TABLE games ADD COLUMN said TEXT;
        CREATE TABLE frames (
          game INTEGER NOT NULL REFERENCES games (id) ON DELETE CASCADE,
          nr INTEGER NOT NULL,
          frame TEXT NOT NULL,
          PRIMARY KEY (game, nr)
        );
        PRAGMA user_version = 3;
      ''');
    }
  }

  final Database _db;

  void close() => _db.close();

  int create(GameRequest request, String code, List<Seat> seats) {
    _db.execute(
      'INSERT INTO games (status, code, request, seats, updated) '
      'VALUES (?, ?, ?, ?, ?)',
      [
        GameStatus.lobby.name,
        code,
        jsonEncode({...request.toJson(), 'password': ''}),
        _seats(seats),
        _now,
      ],
    );
    return _db.lastInsertRowId;
  }

  GameRecord? load(int id) {
    final rows = _db.select('SELECT * FROM games WHERE id = ?', [id]);
    if (rows.isEmpty) return null;
    final row = rows.first;
    Map<String, dynamic> map(Object? text) =>
        jsonDecode(text as String) as Map<String, dynamic>;
    final frames = [
      for (final row in _db.select(
        'SELECT frame FROM frames WHERE game = ? ORDER BY nr',
        [id],
      ))
        map(row['frame']),
    ];
    return GameRecord(
      id: id,
      status: GameStatus.values.byName(row['status'] as String),
      code: row['code'] as String?,
      request: GameRequest.fromJson(map(row['request'])),
      seats: [
        for (final s in jsonDecode(row['seats'] as String) as List)
          Seat.fromJson(s as Map<String, dynamic>),
      ],
      state: row['state'] == null
          ? null
          : GameState.fromJson({...map(row['state']), 'history': frames}),
      deadline: switch (row['deadline']) {
        null => null,
        final ms => DateTime.fromMillisecondsSinceEpoch(ms as int),
      },
      said: [
        for (final s in jsonDecode(row['said'] as String? ?? '[]') as List)
          Said.fromJson(s as Map<String, dynamic>),
      ],
    ).._frames = frames.length;
  }

  void save(GameRecord game) {
    final state = game.state;
    _db.execute('BEGIN');
    try {
      _db.execute(
        'UPDATE games SET status = ?, code = ?, seats = ?, state = ?, '
        'deadline = ?, said = ?, updated = ? WHERE id = ?',
        [
          game.status.name,
          game.code,
          _seats(game.seats),
          state == null ? null : jsonEncode(state.toJson(withHistory: false)),
          game.deadline?.millisecondsSinceEpoch,
          jsonEncode([for (final s in game.said) s.toJson()]),
          _now,
          game.id,
        ],
      );
      final history = state?.history ?? const [];
      for (var i = game._frames; i < history.length; i++) {
        _db.execute('INSERT INTO frames (game, nr, frame) VALUES (?, ?, ?)', [
          game.id,
          i,
          jsonEncode(history[i].toJson()),
        ]);
      }
      _db.execute('COMMIT');
      game._frames = history.length;
    } on Object {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void delete(int id) => _db.execute('DELETE FROM games WHERE id = ?', [id]);

  int? gameByCode(String code) =>
      _firstInt('SELECT id FROM games WHERE code = ?', [code]);

  /// Waiting and running games.
  int get openGames =>
      _firstInt("SELECT count(*) FROM games WHERE status != 'finished'")!;

  List<int> get running =>
      _ints("SELECT id FROM games WHERE status = 'running'");

  List<int> get overdue =>
      _ints('SELECT id FROM games WHERE deadline <= ?', [_now]);

  /// Days after which games nobody touches are deleted, by their status. The
  /// privacy policy names them.
  static const keepLobby = 7, keepFinished = 30, keepRunning = 90;

  /// Games nobody has touched for a long time.
  List<int> get abandoned {
    int before(int days) => _now - Duration(days: days).inMilliseconds;
    return _ints(
      "SELECT id FROM games WHERE status = 'lobby' AND updated < ? "
      "OR status = 'finished' AND updated < ? "
      "OR status = 'running' AND updated < ?",
      [before(keepLobby), before(keepFinished), before(keepRunning)],
    );
  }

  // Only hashes are stored: whoever reads the file cannot play for others.
  // Tickets are long random texts, so a fast hash is enough.
  static String _hash(String ticket) =>
      sha256.convert(utf8.encode(ticket)).toString();

  /// Replaces the ticket the seat had before.
  void setTicket(int game, int seat, String ticket) => _db.execute(
    'INSERT OR REPLACE INTO tickets (hash, game, seat) VALUES (?, ?, ?)',
    [_hash(ticket), game, seat],
  );

  void removeTicket(int game, int seat) => _db.execute(
    'DELETE FROM tickets WHERE game = ? AND seat = ?',
    [game, seat],
  );

  ({int game, int seat})? findTicket(String ticket) {
    final rows = _db.select('SELECT game, seat FROM tickets WHERE hash = ?', [
      _hash(ticket),
    ]);
    return rows.isEmpty
        ? null
        : (game: rows.first['game'] as int, seat: rows.first['seat'] as int);
  }

  /// Where to wake the app that has [ticket], or null for nowhere.
  void setPush(String ticket, String? address) => _db.execute(
    'UPDATE tickets SET push = ? WHERE hash = ?',
    [address, _hash(ticket)],
  );

  String? pushAddress(int game, int seat) =>
      _db.select('SELECT push FROM tickets WHERE game = ? AND seat = ?', [
            game,
            seat,
          ]).firstOrNull?['push']
          as String?;

  /// Forgets an address that is no longer valid.
  void removePush(String address) =>
      _db.execute('UPDATE tickets SET push = NULL WHERE push = ?', [address]);

  static String _seats(List<Seat> seats) =>
      jsonEncode([for (final s in seats) s.toJson()]);

  static int get _now => DateTime.now().millisecondsSinceEpoch;

  int? _firstInt(String sql, [List<Object?> args = const []]) =>
      _ints(sql, args).firstOrNull;

  List<int> _ints(String sql, [List<Object?> args = const []]) => [
    for (final row in _db.select(sql, args)) row.values.first as int,
  ];
}
