import 'package:empire_core/empire_core.dart';
import 'package:turn_frame/turn_frame.dart';

/// Increased whenever app and server of different versions would no longer
/// understand each other. This includes changes to the rules.
const protocolVersion = 25;

/// Of the links that open the installed app. Android knows it, too.
const appScheme = 'fogfront';

/// Reasons a server gives for refusing something.
enum ServerError {
  badRequest,

  /// App and server do not speak the same version.
  version,
  wrongPassword,

  /// No waiting game has this code.
  unknownCode,

  /// The ticket is not valid, or the game has been deleted.
  unknownTicket,

  /// The game no longer accepts this, for example because it has started.
  tooLate,

  /// Only the creator of the game may do this.
  notAllowed,
  serverFull,
  tooManyAttempts,
  mapFailed,

  /// The game was opened with the same ticket elsewhere.
  replaced,

  /// There is no work under this link (any more).
  unknownWork,

  /// Somebody has reported the work, and the operator has not decided yet.
  blocked,
  internal,
}

ServerError errorByName(Object? name) =>
    ServerError.values.asNameMap()[name] ?? ServerError.internal;

enum SeatKind {
  /// Waits for somebody who was given the code.
  open,

  /// Waits for anybody. Games with such a seat are in the list of open games.
  forAll,
  human,
  easy,
  normal,
  hard;

  bool get isComputer => this == easy || this == normal || this == hard;

  /// Whether somebody can still join on this seat.
  bool get isFree => this == open || this == forAll;
}

/// What everyone in a game may know about one player.
class SeatInfo {
  const SeatInfo({
    required this.name,
    required this.kind,
    this.connected = false,
    this.away = false,
    this.missed = 0,
  });

  SeatInfo.fromJson(Map<String, dynamic> j)
    : name = j['name'] as String,
      kind = SeatKind.values.byName(j['kind'] as String),
      connected = j['connected'] as bool,
      away = j['away'] as bool,
      missed = j['missed'] as int;

  final String name;
  final SeatKind kind;
  final bool connected;

  /// The computer plays until this human returns.
  final bool away;

  /// Turns in a row that ran out of time.
  final int missed;

  Map<String, dynamic> toJson() => {
    'name': name,
    'kind': kind.name,
    'connected': connected,
    'away': away,
    'missed': missed,
  };
}

enum GameStatus { lobby, running, finished }

/// What players may know beforehand about a map that somebody has drawn.
class DrawnMap {
  const DrawnMap(this.name, this.width, this.height);

  DrawnMap.fromJson(Map<String, dynamic> j)
    : this(j['name'] as String, j['width'] as int, j['height'] as int);

  /// Empty if there is none, or if it is not for strangers.
  final String name;
  final int width;
  final int height;

  Map<String, dynamic> toJson() => {
    'name': name,
    'width': width,
    'height': height,
  };
}

/// A waiting game that anybody may join. Neither names nor the code are in it:
/// those are only for people who take part.
class OpenGame {
  const OpenGame({
    required this.id,
    required this.seats,
    required this.width,
    required this.height,
    required this.landPercent,
    required this.limitSeconds,
    required this.rules,
    required this.sight,
    this.isDrawn = false,
    this.efficiencies = const [],
  });

  OpenGame.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      seats = [
        for (final k in j['seats'] as List) SeatKind.values.byName(k as String),
      ],
      width = j['width'] as int,
      height = j['height'] as int,
      landPercent = j['land'] as int,
      limitSeconds = j['limit'] as int?,
      rules = RuleSet.byId(j['rules'] as String),
      sight = Sight.values.byName(j['sight'] as String),
      isDrawn = j['drawn'] as bool,
      efficiencies = [
        for (final e in j['efficiencies'] as List)
          Efficiency.fromJson(e as Map<String, dynamic>),
      ];

  /// Only good for joining from the list.
  final String id;
  final List<SeatKind> seats;
  final int width;
  final int height;
  final int landPercent;
  final int? limitSeconds;
  final RuleSet rules;
  final Sight sight;

  /// Whether the creator has drawn the map, and so knows it.
  final bool isDrawn;

  /// By seat, so that nobody is surprised by the advantage of another.
  final List<Efficiency> efficiencies;

  int get freeSeats => seats.where((k) => k == SeatKind.forAll).length;

  Map<String, dynamic> toJson() => {
    'id': id,
    'seats': [for (final k in seats) k.name],
    'width': width,
    'height': height,
    'land': landPercent,
    'limit': limitSeconds,
    'rules': rules.id,
    'sight': sight.name,
    'drawn': isDrawn,
    'efficiencies': [for (final e in efficiencies) e.toJson()],
  };
}

/// What a game looks like from one seat, without anything from the map.
class GameInfo {
  const GameInfo({
    required this.status,
    required this.seat,
    required this.seats,
    required this.code,
    required this.limitSeconds,
    this.turn = 0,
    this.currentPlayer = 0,
    this.winner,
    this.remainingSeconds,
    this.said = const [],
    this.rules = RuleSet.standard,
    this.sight = Sight.fog,
    this.map,
  });

  GameInfo.fromJson(Map<String, dynamic> j)
    : status = GameStatus.values.byName(j['status'] as String),
      seat = j['seat'] as int,
      seats = [
        for (final s in j['seats'] as List)
          SeatInfo.fromJson(s as Map<String, dynamic>),
      ],
      code = j['code'] as String?,
      limitSeconds = j['limit'] as int?,
      turn = j['turn'] as int,
      currentPlayer = j['current'] as int,
      winner = j['winner'] as int?,
      remainingSeconds = j['remaining'] as int?,
      rules = RuleSet.byId(j['rules'] as String),
      sight = Sight.values.byName(j['sight'] as String),
      map = switch (j['map']) {
        final Map<String, dynamic> m => DrawnMap.fromJson(m),
        _ => null,
      },
      said = [
        for (final s in j['said'] as List)
          Said.fromJson(s as Map<String, dynamic>),
      ];

  final GameStatus status;

  /// The seat of the player who receives this.
  final int seat;
  final List<SeatInfo> seats;

  /// For joining. Null once the game has started.
  final String? code;

  /// Time for a turn, or null for no limit.
  final int? limitSeconds;
  final int turn;
  final int currentPlayer;
  final int? winner;

  /// Until the current turn runs out. Relative, as clocks may differ.
  final int? remainingSeconds;

  /// The latest messages between the players, the oldest first.
  final List<Said> said;

  /// So that everybody knows beforehand what will be played.
  final RuleSet rules;
  final Sight sight;

  /// Null for rolled maps.
  final DrawnMap? map;

  bool get isCreator => seat == 0;
  bool get isMyTurn => status == GameStatus.running && currentPlayer == seat;
  List<String> get names => [for (final s in seats) s.name];

  /// For notifications.
  GameNews get news => GameNews(
    phase: NewsPhase.values.byName(status.name),
    round: turn,
    // Nobody waits for players who have left to the computer.
    needsMe: isMyTurn && !seats[seat].away,
    isCreator: isCreator,
    people: [
      for (final s in seats)
        if (s.kind == SeatKind.human) s.name,
    ],
    freeSeats: seats
        .where((s) => s.kind == SeatKind.open || s.kind == SeatKind.forAll)
        .length,
  );

  Map<String, dynamic> toJson() => {
    'status': status.name,
    'seat': seat,
    'seats': [for (final s in seats) s.toJson()],
    'code': code,
    'limit': limitSeconds,
    'turn': turn,
    'current': currentPlayer,
    'winner': winner,
    'remaining': remainingSeconds,
    'rules': rules.id,
    'sight': sight.name,
    'map': ?map?.toJson(),
    'said': [for (final s in said) s.toJson()],
  };
}

/// All that players can tell each other. There is no free text on purpose:
/// nobody has to be protected from it.
enum Phrase {
  hello,
  goodMove,
  ouch,
  thanks,
  sorry,
  comeOn,
  soon,
  tomorrow,
  goodGame,
}

/// A message from [seat] to all others.
class Said {
  const Said(this.nr, this.seat, this.phrase, this.turn);

  Said.fromJson(Map<String, dynamic> j)
    : nr = j['nr'] as int,
      seat = j['seat'] as int,
      phrase = Phrase.values.byName(j['phrase'] as String),
      turn = j['turn'] as int;

  /// Counts up within a game.
  final int nr;
  final int seat;
  final Phrase phrase;
  final int turn;

  Map<String, dynamic> toJson() => {
    'nr': nr,
    'seat': seat,
    'phrase': phrase.name,
    'turn': turn,
  };
}

enum NoticeKind {
  /// The creator handed out a new ticket for the seat.
  newTicket,

  /// The turn of the seat ran out of time.
  missedTurn,

  /// The computer took over.
  away,
  returned,

  /// A message to the others.
  said,
}

/// Something about a player, not about the game itself.
class Notice {
  const Notice(this.kind, this.seat, {this.phrase});

  Notice.fromJson(Map<String, dynamic> j)
    : kind = NoticeKind.values.byName(j['kind'] as String),
      seat = j['seat'] as int,
      phrase = switch (j['phrase']) {
        null => null,
        final p => Phrase.values.byName(p as String),
      };

  final NoticeKind kind;
  final int seat;

  /// Only for [NoticeKind.said].
  final Phrase? phrase;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'seat': seat,
    'phrase': ?phrase?.name,
  };
}

/// The wish for a new game. The creator takes the first seat.
class GameRequest {
  const GameRequest({
    required this.name,
    required this.others,
    required this.width,
    required this.height,
    required this.landPercent,
    required this.skipIdle,
    required this.limitSeconds,
    this.sight = Sight.fog,
    this.rules = RuleSet.standard,
    this.efficiencies = const [],
    this.password = '',
    this.map,
  });

  /// For a game on a [map] that was drawn, which decides about nearly all.
  GameRequest.on(
    StartMap this.map, {
    required this.name,
    required this.others,
    required this.skipIdle,
    required this.limitSeconds,
    this.efficiencies = const [],
    this.password = '',
  }) : width = map.width,
       height = map.height,
       landPercent = 0,
       sight = map.sight,
       rules = map.rules;

  factory GameRequest.fromJson(Map<String, dynamic> j) {
    if (j['map'] case final Map<String, dynamic> m) return _drawn(j, m);
    final request = GameRequest(
      name: cleanName(j['name']),
      others: [
        for (final k in j['others'] as List)
          SeatKind.values.byName(k as String),
      ],
      width: j['width'] as int,
      height: j['height'] as int,
      landPercent: j['land'] as int,
      skipIdle: j['skipIdle'] as bool,
      limitSeconds: j['limit'] as int?,
      // Apps from before 0.24.0 do not send it.
      sight: Sight.values.byName(j['sight'] as String? ?? Sight.fog.name),
      // Missing in games from before 0.25.0.
      rules: RuleSet.byId(j['rules'] as String? ?? RuleSet.standard.id),
      efficiencies: _efficiencies(j),
      password: j['password'] as String? ?? '',
    );
    if (!request._isValid ||
        request.width < 20 ||
        request.width > 80 ||
        request.height < 20 ||
        request.height > 60 ||
        request.landPercent < 20 ||
        request.landPercent > 50) {
      throw const FormatException('Invalid game');
    }
    return request;
  }

  static GameRequest _drawn(Map<String, dynamic> j, Map<String, dynamic> m) {
    final map = StartMap.fromJson(m);
    final others = [
      for (final k in j['others'] as List) SeatKind.values.byName(k as String),
    ];
    final request = GameRequest.on(
      // Strangers get to read nothing that somebody has written.
      others.contains(SeatKind.forAll) ? map.unnamed : map,
      name: cleanName(j['name']),
      others: others,
      skipIdle: j['skipIdle'] as bool,
      limitSeconds: j['limit'] as int?,
      efficiencies: _efficiencies(j),
      password: j['password'] as String? ?? '',
    );
    if (map.isTooFull ||
        others.length != map.players - 1 ||
        !request._isValid) {
      throw const FormatException('Invalid game');
    }
    return request;
  }

  static List<Efficiency> _efficiencies(Map<String, dynamic> j) => [
    for (final e in j['efficiencies'] as List? ?? const [])
      Efficiency.fromJson(e as Map<String, dynamic>),
  ];

  /// Apart from the map.
  bool get _isValid {
    final limit = limitSeconds;
    return others.isNotEmpty &&
        others.length < GameState.maxPlayers &&
        !others.contains(SeatKind.human) &&
        efficiencies.length <= others.length + 1 &&
        efficiencies.every((e) => e.isValid) &&
        (limit == null || limit >= 10 && limit <= 30 * 24 * 3600);
  }

  final String name;
  final List<SeatKind> others;
  final int width;
  final int height;
  final int landPercent;
  final bool skipIdle;
  final int? limitSeconds;
  final Sight sight;
  final RuleSet rules;

  /// By seat; those without an entry are normal.
  final List<Efficiency> efficiencies;

  /// Some servers let only those create games who know a password.
  final String password;

  /// Drawn by the creator, or null for a rolled one.
  final StartMap? map;

  Map<String, dynamic> toJson() => {
    'name': name,
    'others': [for (final k in others) k.name],
    'width': width,
    'height': height,
    'land': landPercent,
    'skipIdle': skipIdle,
    'limit': limitSeconds,
    'sight': sight.name,
    'rules': rules.id,
    'efficiencies': [for (final e in efficiencies) e.toJson()],
    'password': password,
    'map': ?map?.toJson(),
  };
}

/// A name that fits into one line. Throws if nothing is left of it.
String cleanName(Object? name) {
  final text = (name as String)
      .replaceAll(RegExp(r'[\p{C}\p{Z}]+', unicode: true), ' ')
      .trim();
  if (text.isEmpty) throw const FormatException('Missing name');
  final runes = text.runes;
  return runes.length <= 20
      ? text
      : String.fromCharCodes(runes.take(20)).trim();
}

/// Sent by the app over the connection of a game.
sealed class ClientMessage {
  const ClientMessage();

  static ClientMessage fromJson(Map<String, dynamic> j) => switch (j['t']) {
    'hello' => Hello(j['ticket'] as String, version: j['version'] as int),
    'command' => CommandMessage(
      j['id'] as String,
      Command.fromJson(j['command'] as Map<String, dynamic>),
    ),
    'back' => const BackMessage(),
    'say' => SayMessage(Phrase.values.byName(j['phrase'] as String)),
    'ping' => const PingMessage(),
    final other => throw FormatException('Unknown message "$other"'),
  };

  Map<String, dynamic> toJson();
}

/// Always the first message.
class Hello extends ClientMessage {
  const Hello(this.ticket, {this.version = protocolVersion});
  final String ticket;
  final int version;
  @override
  Map<String, dynamic> toJson() => {
    't': 'hello',
    'ticket': ticket,
    'version': version,
  };
}

/// [id] stays the same if the command is repeated after a lost connection, so
/// the server carries it out only once.
class CommandMessage extends ClientMessage {
  const CommandMessage(this.id, this.command);
  final String id;
  final Command command;
  @override
  Map<String, dynamic> toJson() => {
    't': 'command',
    'id': id,
    'command': command.toJson(),
  };
}

/// The player takes over from the computer again.
class BackMessage extends ClientMessage {
  const BackMessage();
  @override
  Map<String, dynamic> toJson() => {'t': 'back'};
}

class SayMessage extends ClientMessage {
  const SayMessage(this.phrase);
  final Phrase phrase;
  @override
  Map<String, dynamic> toJson() => {'t': 'say', 'phrase': phrase.name};
}

/// Answered at once, to notice dead connections.
class PingMessage extends ClientMessage {
  const PingMessage();
  @override
  Map<String, dynamic> toJson() => {'t': 'ping'};
}

sealed class ServerMessage {
  const ServerMessage();

  static ServerMessage fromJson(Map<String, dynamic> j) {
    Map<String, dynamic> map(String key) => j[key] as Map<String, dynamic>;
    return switch (j['t']) {
      'info' => InfoMessage(GameInfo.fromJson(map('info'))),
      'state' => StateMessage(
        info: GameInfo.fromJson(map('info')),
        view: PlayerView.fromJson(map('view')),
        report: eventsFromJson(j['report']),
        notices: [
          for (final n in j['notices'] as List)
            Notice.fromJson(n as Map<String, dynamic>),
        ],
        events: eventsFromJson(j['events']),
        places: placesFromJson(j['places']),
      ),
      'result' => ResultMessage(j['id'] as String, switch (j['violation']) {
        null => null,
        final v => Violation.values.asNameMap()[v] ?? Violation.invalidTarget,
      }),
      'error' => ErrorMessage(errorByName(j['error'])),
      'pong' => const PongMessage(),
      final other => throw FormatException('Unknown message "$other"'),
    };
  }

  Map<String, dynamic> toJson();
}

List<GameEvent> eventsFromJson(Object? list) => [
  for (final e in list as List) GameEvent.fromJson(e as Map<String, dynamic>),
];

/// What places on a drawn map are called, by field.
Map<int, String> placesFromJson(Object? list) => {
  for (final [pos, name] in (list as List? ?? const []).cast<List<dynamic>>())
    pos as int: name as String,
};

/// Something about the players changed. The only message before the start.
class InfoMessage extends ServerMessage {
  const InfoMessage(this.info);
  final GameInfo info;
  @override
  Map<String, dynamic> toJson() => {'t': 'info', 'info': info.toJson()};
}

/// Everything the player may know at the moment.
class StateMessage extends ServerMessage {
  const StateMessage({
    required this.info,
    required this.view,
    required this.report,
    required this.notices,
    required this.events,
    this.places = const {},
  });
  final GameInfo info;
  final PlayerView view;

  /// What the creator of the map calls its cities. Only those the player has
  /// found, or these names would tell where the others are.
  final Map<int, String> places;

  /// Since the player ended their last turn.
  final List<GameEvent> report;
  final List<Notice> notices;

  /// What just happened.
  final List<GameEvent> events;

  @override
  Map<String, dynamic> toJson() => {
    't': 'state',
    'info': info.toJson(),
    'view': view.toJson(),
    'report': [for (final e in report) e.toJson()],
    'notices': [for (final n in notices) n.toJson()],
    'events': [for (final e in events) e.toJson()],
    if (places.isNotEmpty)
      'places': [
        for (final e in places.entries) [e.key, e.value],
      ],
  };
}

/// Follows the state that results from the command.
class ResultMessage extends ServerMessage {
  const ResultMessage(this.id, this.violation);
  final String id;
  final Violation? violation;
  @override
  Map<String, dynamic> toJson() => {
    't': 'result',
    'id': id,
    'violation': violation?.name,
  };
}

/// The server closes the connection after this.
class ErrorMessage extends ServerMessage {
  const ErrorMessage(this.error);
  final ServerError error;
  @override
  Map<String, dynamic> toJson() => {'t': 'error', 'error': error.name};
}

class PongMessage extends ServerMessage {
  const PongMessage();
  @override
  Map<String, dynamic> toJson() => {'t': 'pong'};
}
