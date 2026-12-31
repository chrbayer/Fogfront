import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';

/// Everything the server remembers about one player besides the game itself.
class Seat {
  Seat(this.name, this.kind);

  Seat.fromJson(Map<String, dynamic> j)
    : name = j['name'] as String,
      kind = SeatKind.values.byName(j['kind'] as String),
      away = j['away'] as bool,
      missed = j['missed'] as int,
      begun = j['begun'] as int,
      lastCommand = j['lastCommand'] as String?,
      report = eventsFromJson(j['report']),
      notices = [
        for (final n in j['notices'] as List)
          Notice.fromJson(n as Map<String, dynamic>),
      ];

  String name;
  SeatKind kind;
  bool away = false;
  int missed = 0;

  /// The last turn that was opened for this player.
  int begun = 0;

  /// The last command that changed the game. Repeating it does nothing.
  String? lastCommand;
  List<GameEvent> report = [];
  List<Notice> notices = [];

  ComputerLevel? get computer => switch (kind) {
    SeatKind.easy => ComputerLevel.easy,
    SeatKind.normal => ComputerLevel.normal,
    SeatKind.hard => ComputerLevel.hard,
    SeatKind.open ||
    SeatKind.forAll ||
    SeatKind.human => away ? ComputerLevel.normal : null,
  };

  /// Adds what is worth reading later.
  void tell(Iterable<GameEvent> events) {
    if (kind != SeatKind.human) return;
    report.addAll(events.where((e) => e is! UnitMoved && e is! TurnStarted));
  }

  /// A new report begins once the player has ended their turn.
  void clearReport() {
    report = [];
    notices = [];
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'kind': kind.name,
    'away': away,
    'missed': missed,
    'begun': begun,
    'lastCommand': lastCommand,
    'report': [for (final e in report) e.toJson()],
    'notices': [for (final n in notices) n.toJson()],
  };
}
