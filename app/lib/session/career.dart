import 'dart:convert';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';

import '../frame.dart';
import '../online/online_session.dart';
import '../screens/opponent.dart';
import 'campaign.dart';
import 'game_session.dart';
import 'save_store.dart';

/// Whom a player had to beat: the strongest of the opponents.
enum Rival { easy, normal, hard, veryHard, human }

/// How one game ended for the player of this device.
class Outcome {
  const Outcome({
    required this.id,
    required this.at,
    required this.rules,
    required this.won,
    required this.rival,
    required this.opponents,
    required this.turns,
    required this.fields,
    this.captured = 0,
    this.cityLost = 0,
    this.units = const {},
  });

  Outcome.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      at = DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
      rules = RuleSet.byId(j['rules'] as String).plain,
      won = j['won'] as bool,
      rival = Rival.values.byName(j['rival'] as String),
      opponents = j['opponents'] as int,
      turns = j['turns'] as int,
      fields = j['fields'] as int,
      captured = j['captured'] as int,
      cityLost = j['cityLost'] as int,
      units = {
        for (final MapEntry(:key, :value)
            in (j['units'] as Map<String, dynamic>).entries)
          UnitType.values.byName(key): (
            won: (value as List)[0] as int,
            lost: value[1] as int,
          ),
      };

  /// Null for games that do not count: unfinished and guided ones, missions of
  /// the campaign, and those
  /// in which several people share the device.
  static Outcome? of(GameSession session, {DateTime? at}) {
    if (!session.isOver || session.locked) return null;
    final view = session.view, me = view.player;
    final others = [
      for (var i = 0; i < session.names.length; i++)
        if (i != me) i,
    ];
    final String id;
    final Rival Function(int) rivalOf;
    var won = view.winner == me;
    var turns = view.turn;
    Rival computer(int i, ComputerLevel level) => switch (level) {
      ComputerLevel.easy => Rival.easy,
      ComputerLevel.normal => Rival.normal,
      ComputerLevel.hard =>
        view.efficiencies[i].production >= Opponent.veryHardProduction
            ? Rival.veryHard
            : Rival.hard,
    };
    switch (session) {
      case final LocalSession s:
        if (!s.isSolo || s.guide != null || s.mission != null) return null;
        // Whoever draws the map can make it as easy as they like.
        if (s.map != null) return null;
        // Given up online and played to its end here: it counts online.
        if (s.config == null && s.gaveUp != null) return null;
        id = s.id;
        rivalOf = (i) => computer(i, s.computers[i]!);
        if (s.gaveUp case final turn?) {
          won = false;
          turns = turn;
        }
      case final OnlineSession s:
        if (s.info.map != null) return null;
        // Enough to tell games apart, but not to play in them.
        id = 'online-${s.ticket.substring(0, 8)}';
        rivalOf = (i) => s.info.seats[i].kind.isComputer
            ? computer(i, levelOf(s.info.seats[i].kind))
            : Rival.human;
      case _:
        return null;
    }
    final record = view.record;
    return Outcome(
      id: id,
      at: at ?? DateTime.now(),
      rules: view.rules.plain,
      won: won,
      rival: others.map(rivalOf).reduce((a, b) => a.index > b.index ? a : b),
      opponents: others.length,
      turns: turns,
      fields: view.grid.size,
      captured: record?.captured ?? 0,
      cityLost: record?.cityLost ?? 0,
      units: {
        for (final MapEntry(:key, :value) in (record?.units ?? {}).entries)
          key: FightRecord.totalOf(value),
      },
    );
  }

  final String id;
  final DateTime at;

  /// Without its options.
  final RuleSet rules;
  final bool won;
  final Rival rival;
  final int opponents;

  /// Up to the end, or until the player gave up.
  final int turns;

  /// How large the map was.
  final int fields;
  final int captured;
  final int cityLost;
  final Map<UnitType, Score> units;

  Map<String, dynamic> toJson() => {
    'id': id,
    'at': at.millisecondsSinceEpoch,
    'rules': rules.id,
    'won': won,
    'rival': rival.name,
    'opponents': opponents,
    'turns': turns,
    'fields': fields,
    'captured': captured,
    'cityLost': cityLost,
    'units': {
      for (final MapEntry(:key, :value) in units.entries)
        key.name: [value.won, value.lost],
    },
  };
}

/// What a player can be proud of. Worked out from the finished games and the
/// stars of the missions, so there is nothing else to store.
enum Award {
  firstCity,
  firstWin,
  hardWin,
  veryHardWin,
  humanWin,
  threeRivals,
  largeMap,
  quickWin,
  noCityLost,
  tenWins(10),
  allRules(4),
  hundredCities(100),

  // The rest is for missions. Those made by players do not count, as they
  // can be as easy as anybody likes.
  firstMission,
  training(10),
  allCourses(26),
  fogWar(6),
  highlands(5),
  stormPetrel(6),
  allScenarios(7),
  hardMission,
  allStars,
  hardCampaign;

  const Award([this.goal = 1]);

  bool get isForMissions => index >= firstMission.index;

  /// How much of it is needed.
  final int goal;

  /// A victory up to this turn is a quick one. Most games take twice as long.
  static const quickTurns = 100;
  static const largeFields = 80 * 60;

  /// How much of [goal] is reached with [games] and [missions].
  int progress(
    Iterable<Outcome> games, [
    Map<MissionRef, MissionResult> missions = const {},
  ]) {
    int won(bool Function(CampaignPart) test) => MissionId.values
        .where((id) => test(id.part) && (missions[id]?.won ?? false))
        .length;
    int campaign(bool Function(MissionId, MissionResult) test) =>
        CampaignPart.values.any(
          (part) =>
              part.kind == CampaignKind.story &&
              part.missions.every(
                (id) => switch (missions[id]) {
                  final result? => test(id, result),
                  null => false,
                },
              ),
        )
        ? 1
        : 0;
    final wins = games.where((g) => g.won);
    int once(bool Function(Outcome) test) => wins.any(test) ? 1 : 0;
    final cities = games.fold(0, (sum, g) => sum + g.captured);
    final reached = switch (this) {
      firstCity => cities,
      firstWin => wins.length,
      // Others count by what they are, not how strong they may be.
      hardWin => once(
        (g) => g.rival == Rival.hard || g.rival == Rival.veryHard,
      ),
      veryHardWin => once((g) => g.rival == Rival.veryHard),
      humanWin => once((g) => g.rival == Rival.human),
      threeRivals => once((g) => g.opponents == 3),
      largeMap => once((g) => g.fields >= largeFields),
      quickWin => once((g) => g.turns <= quickTurns),
      noCityLost => once((g) => g.cityLost == 0),
      tenWins => wins.length,
      allRules => {for (final g in wins) g.rules}.length,
      hundredCities => cities,
      firstMission => won((part) => !part.teaches),
      training => won((part) => part == CampaignPart.training),
      allCourses => won((part) => part.teaches),
      fogWar => won((part) => part == CampaignPart.fogWar),
      highlands => won((part) => part == CampaignPart.highlands),
      stormPetrel => won((part) => part == CampaignPart.stormPetrel),
      allScenarios => won((part) => part == CampaignPart.scenarios),
      hardMission =>
        MissionId.values.any(
              (id) =>
                  !id.part.teaches && missions[id]?.level == MissionLevel.hard,
            )
            ? 1
            : 0,
      allStars => campaign((id, r) => r.stars.length >= id.mission.stars),
      hardCampaign => campaign((_, r) => r.won && r.level == MissionLevel.hard),
    };
    return reached < goal ? reached : goal;
  }

  static Set<Award> reachedIn(
    Iterable<Outcome> games, [
    Map<MissionRef, MissionResult> missions = const {},
  ]) => {
    for (final a in values)
      if (a.progress(games, missions) == a.goal) a,
  };
}

/// All finished games of this device. They stay when the games themselves are
/// deleted.
class Career {
  Career(this._storage);

  final TextStorage _storage;
  static const _prefix = 'career.';

  /// The oldest first. Unreadable entries are left out.
  Future<List<Outcome>> games() async {
    final games = <Outcome>[];
    for (final key in await _storage.keys()) {
      if (!key.startsWith(_prefix)) continue;
      final text = await _storage.read(key);
      if (text == null) continue;
      try {
        games.add(Outcome.fromJson(jsonDecode(text) as Map<String, dynamic>));
      } on Object {
        continue;
      }
    }
    return games..sort((a, b) => a.at.compareTo(b.at));
  }

  Future<void> _write(Outcome o) =>
      _storage.write('$_prefix${o.id}', jsonEncode(o.toJson()));

  /// Adds a game unless it is known, and returns the awards it brought.
  Future<Set<Award>> add(Outcome outcome) async {
    final before = await games();
    if (before.any((g) => g.id == outcome.id)) return const {};
    await _write(outcome);
    return Award.reachedIn([...before, outcome])
        .difference(Award.reachedIn(before));
  }

  /// Takes in saved games that ended before there was a career.
  Future<void> catchUp(SaveStore saves) async {
    final known = {for (final g in await games()) g.id};
    for (final info in await saves.list()) {
      if (!info.isOver || info.isGuided || known.contains(info.id)) continue;
      final session = await saves.load(info.id);
      if (session == null) continue;
      final outcome = Outcome.of(session, at: info.savedAt);
      if (outcome != null) await _write(outcome);
      session.dispose();
    }
  }

  Future<List<Map<String, dynamic>>> export() async => [
    for (final g in await games()) g.toJson(),
  ];

  /// Adds the games of a backup that are not here yet.
  Future<void> import(List<Map<String, dynamic>> list) async {
    final known = {for (final g in await games()) g.id};
    for (final j in list) {
      try {
        final outcome = Outcome.fromJson(j);
        if (known.add(outcome.id)) await _write(outcome);
      } on Object {
        continue;
      }
    }
  }
}
