import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:turn_frame_server/turn_frame_server.dart';

import 'seat.dart';

/// One game as it is stored.
class GameRecord {
  GameRecord({
    required this.id,
    required this.status,
    required this.code,
    required this.listing,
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

  /// For joining from the list of open games. Says nothing about [code]. Null
  /// if the game was never meant for everybody, or has started.
  String? listing;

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

enum WorkStatus {
  fresh,

  /// Nobody gets it until the operator has decided.
  reported,

  /// The operator has looked at it: reports no longer block it.
  allowed,
}

/// Something made in the editor, for everybody with the link.
class SharedWork {
  SharedWork._(Row row)
    : code = row['code'] as String,
      work = row['work'] as String,
      status = WorkStatus.values.byName(row['status'] as String),
      used = DateTime.fromMillisecondsSinceEpoch(row['used'] as int);

  final String code;

  /// As JSON.
  final String work;
  final WorkStatus status;

  /// When it was last opened.
  final DateTime used;
}

/// All games in one SQLite file.
class Store implements WakeStore {
  Store(String path) : _db = sqlite3.open(path) {
    _db.execute('PRAGMA journal_mode = WAL');
    _db.execute('PRAGMA foreign_keys = ON');
    // The commands of the operator use the same file while the server runs.
    _db.execute('PRAGMA busy_timeout = 3000');
    final version = _db.userVersion;
    if (version > 5) {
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
    if (version < 4) {
      _db.execute('''
        ALTER TABLE games ADD COLUMN listing TEXT;
        CREATE UNIQUE INDEX games_listing ON games (listing);
        ALTER TABLE tickets ADD COLUMN wake INTEGER NOT NULL DEFAULT 0;
        PRAGMA user_version = 4;
      ''');
    }
    if (version < 5) {
      _db.execute('''
        CREATE TABLE works (
          code TEXT PRIMARY KEY,
          key TEXT NOT NULL UNIQUE,
          work TEXT NOT NULL,
          status TEXT NOT NULL,
          used INTEGER NOT NULL
        ) WITHOUT ROWID;
        PRAGMA user_version = 5;
      ''');
    }
  }

  final Database _db;

  void close() => _db.close();

  /// Stores a new game together with the [ticket] of its creator.
  void create(
    GameRequest request,
    String code,
    String? listing,
    List<Seat> seats,
    String ticket,
  ) => _atOnce(() {
    _db.execute(
      'INSERT INTO games (status, code, listing, request, seats, updated) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [
        GameStatus.lobby.name,
        code,
        listing,
        jsonEncode({...request.toJson(), 'password': ''}),
        _seats(seats),
        _now,
      ],
    );
    setTicket(_db.lastInsertRowId, 0, ticket);
  });

  /// Whatever happens to the server, either all of [action] is stored or
  /// nothing.
  void _atOnce(void Function() action) {
    _db.execute('BEGIN');
    try {
      action();
      _db.execute('COMMIT');
    } on Object {
      _db.execute('ROLLBACK');
      rethrow;
    }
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
      listing: row['listing'] as String?,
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

  /// Stores the game, together with [tickets] that were given out and the
  /// seats in [wake] whose players have to be told.
  void save(
    GameRecord game, {
    Map<int, String> tickets = const {},
    Set<int> wake = const {},
  }) {
    final state = game.state;
    final history = state?.history ?? const [];
    _atOnce(() {
      _db.execute(
        'UPDATE games SET status = ?, code = ?, listing = ?, seats = ?, state = ?, '
        'deadline = ?, said = ?, updated = ? WHERE id = ?',
        [
          game.status.name,
          game.code,
          game.listing,
          _seats(game.seats),
          state == null ? null : jsonEncode(state.toJson(withHistory: false)),
          game.deadline?.millisecondsSinceEpoch,
          jsonEncode([for (final s in game.said) s.toJson()]),
          _now,
          game.id,
        ],
      );
      for (var i = game._frames; i < history.length; i++) {
        _db.execute('INSERT INTO frames (game, nr, frame) VALUES (?, ?, ?)', [
          game.id,
          i,
          jsonEncode(history[i].toJson()),
        ]);
      }
      tickets.forEach((seat, ticket) => setTicket(game.id, seat, ticket));
      for (final seat in wake) {
        _db.execute(
          'UPDATE tickets SET wake = 1 '
          'WHERE game = ? AND seat = ? AND push IS NOT NULL',
          [game.id, seat],
        );
      }
    });
    game._frames = history.length;
  }

  void delete(int id) => _db.execute('DELETE FROM games WHERE id = ?', [id]);

  int? gameByCode(String code) =>
      _firstInt('SELECT id FROM games WHERE code = ?', [code]);

  int? gameByListing(String listing) =>
      _firstInt('SELECT id FROM games WHERE listing = ?', [listing]);

  /// Waiting games with a seat for everybody, the newest first.
  List<OpenGame> get listed {
    final games = <OpenGame>[];
    for (final row in _db.select(
      "SELECT listing, request, seats FROM games WHERE status = 'lobby' "
      'AND listing IS NOT NULL ORDER BY id DESC',
    )) {
      final request =
          jsonDecode(row['request'] as String) as Map<String, dynamic>;
      // Drawn maps were checked before, and take a while to read.
      final game = OpenGame.fromJson({
        ...request,
        'id': row['listing'],
        'seats': [
          for (final s in jsonDecode(row['seats'] as String) as List)
            (s as Map)['kind'],
        ],
        'drawn': request['map'] != null,
      });
      if (game.freeSeats > 0) games.add(game);
      if (games.length == maxListed) break;
    }
    return games;
  }

  /// Nobody reads more than this.
  static const maxListed = 100;

  /// Waiting and running games.
  int get openGames =>
      _firstInt("SELECT count(*) FROM games WHERE status != 'finished'")!;

  List<int> get running =>
      _ints("SELECT id FROM games WHERE status = 'running'");

  List<int> get waiting => _ints("SELECT id FROM games WHERE status = 'lobby'");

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
    'UPDATE tickets SET push = ?, wake = 0 WHERE hash = ?',
    [address, _hash(ticket)],
  );

  @override
  String? pushAddress(int game, int seat) =>
      _db.select('SELECT push FROM tickets WHERE game = ? AND seat = ?', [
            game,
            seat,
          ]).firstOrNull?['push']
          as String?;

  /// Players who still have to be told something, also from before a restart.
  @override
  List<({int game, int seat})> get toWake => [
    for (final row in _db.select(
      'SELECT game, seat FROM tickets WHERE wake > 0',
    ))
      (game: row['game'] as int, seat: row['seat'] as int),
  ];

  @override
  void woken(int game, int seat) => _db.execute(
    'UPDATE tickets SET wake = 0 WHERE game = ? AND seat = ?',
    [game, seat],
  );

  @override
  void notWoken(int game, int seat) => _db.execute(
    'UPDATE tickets SET wake = CASE WHEN wake < ${WakeStore.maxTries} '
    'THEN wake + 1 ELSE 0 END WHERE game = ? AND seat = ? AND wake > 0',
    [game, seat],
  );

  /// Forgets an address that is no longer valid.
  @override
  void removePush(String address) => _db.execute(
    'UPDATE tickets SET push = NULL, wake = 0 WHERE push = ?',
    [address],
  );

  // ------------------------------------------------------------------- Works

  /// Days after which a work that nobody has opened is deleted. The privacy
  /// policy names them.
  static const keepWorks = 365;

  int get works => _firstInt('SELECT count(*) FROM works')!;

  SharedWork? findWork(String code) =>
      _work('SELECT * FROM works WHERE code = ?', code);

  SharedWork? workOf(String key) =>
      _work('SELECT * FROM works WHERE key = ?', _hash(key));

  SharedWork? _work(String sql, String value) =>
      _db.select(sql, [value]).map(SharedWork._).firstOrNull;

  void addWork(String code, String key, String work) => _db.execute(
    'INSERT INTO works (code, key, work, status, used) VALUES (?, ?, ?, ?, ?)',
    [code, _hash(key), work, WorkStatus.fresh.name, _now],
  );

  /// What the operator has allowed was something else.
  void replaceWork(String code, String work) => _db.execute(
    'UPDATE works SET work = ?, status = ?, used = ? WHERE code = ?',
    [work, WorkStatus.fresh.name, _now, code],
  );

  void setWorkStatus(String code, WorkStatus status) => _db.execute(
    'UPDATE works SET status = ? WHERE code = ?',
    [status.name, code],
  );

  void deleteWork(String code) =>
      _db.execute('DELETE FROM works WHERE code = ?', [code]);

  /// To be called when somebody opens it. Once a day is enough.
  void useWork(String code) => _db.execute(
    'UPDATE works SET used = ? WHERE code = ? AND used < ?',
    [_now, code, _now - const Duration(days: 1).inMilliseconds],
  );

  void deleteUnusedWorks() => _db.execute('DELETE FROM works WHERE used < ?', [
    _now - const Duration(days: keepWorks).inMilliseconds,
  ]);

  /// All of them, those that were reported first.
  List<SharedWork> get allWorks => [
    for (final row in _db.select(
      "SELECT * FROM works ORDER BY status != 'reported', used DESC",
    ))
      SharedWork._(row),
  ];

  static String _seats(List<Seat> seats) =>
      jsonEncode([for (final s in seats) s.toJson()]);

  static int get _now => DateTime.now().millisecondsSinceEpoch;

  int? _firstInt(String sql, [List<Object?> args = const []]) =>
      _ints(sql, args).firstOrNull;

  List<int> _ints(String sql, [List<Object?> args = const []]) => [
    for (final row in _db.select(sql, args)) row.values.first as int,
  ];
}
