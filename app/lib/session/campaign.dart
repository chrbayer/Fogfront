import 'dart:convert';
import 'dart:typed_data';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';

import 'guide.dart';
import 'missions.dart';
import 'save_store.dart';
import 'training.dart';

/// A column and a row.
typedef Field = (int, int);

/// Missions that belong together.
enum CampaignPart {
  /// Teaches the game: with hints, without any hurry, and open from the begin.
  training,
  fogWar;

  List<MissionId> get missions => [
    for (final id in MissionId.values)
      if (id.part == this) id,
  ];
}

/// In the order they are played.
enum MissionId {
  steps(CampaignPart.training),
  town(CampaignPart.training),
  overseas(CampaignPart.training),
  contact(CampaignPart.training),
  fog(CampaignPart.training),
  depths(CampaignPart.training),
  carrier(CampaignPart.training),
  sandvik(CampaignPart.fogWar),
  brennholm(CampaignPart.fogWar),
  convoy(CampaignPart.fogWar),
  crow(CampaignPart.fogWar),
  shipyards(CampaignPart.fogWar),
  varnstadt(CampaignPart.fogWar);

  const MissionId(this.part);
  final CampaignPart part;

  /// Counted from 1 within its part.
  int get number => part.missions.indexOf(this) + 1;
}

enum MissionLevel {
  easy,
  normal,
  hard;

  /// How long the player has. Whoever defends must hold out for longer when
  /// it is hard. Null without a limit.
  int? roundsOf(Mission mission) => mission.rounds == null
      ? null
      : (mission.rounds! *
                switch (this) {
                  normal => 1,
                  easy => mission.goal is Defend ? 0.8 : 1.3,
                  hard => mission.goal is Defend ? 1.2 : 0.8,
                })
            .round();

  ComputerLevel computerOf(Mission mission) =>
      ComputerLevel.values[(mission.level.index + index - normal.index).clamp(
        0,
        ComputerLevel.values.length - 1,
      )];
}

/// What a mission is about.
sealed class Goal {
  const Goal();
}

/// Own all [cities] at the same time.
class Conquer extends Goal {
  const Conquer(this.cities, {this.secret = false});
  final List<Field> cities;

  /// Whether the player has to find them first.
  final bool secret;
}

/// Still own [city] when the time is over.
class Defend extends Goal {
  const Defend(this.city);
  final Field city;
}

/// Have [count] armies on the island with [city].
class Ashore extends Goal {
  const Ashore(this.city, this.count);
  final Field city;
  final int count;
}

/// Sink all ships with [Tag.target].
class Sink extends Goal {
  const Sink();
}

/// Something that earns another star if it is true once the goal is reached.
sealed class Bonus {
  const Bonus();
}

class Within extends Bonus {
  const Within(this.turns);
  final int turns;
}

/// All units with [Tag.keep] are still there.
class Keep extends Bonus {
  const Keep();
}

/// All units with [Tag.hunt] are gone.
class Hunt extends Bonus {
  const Hunt();
}

/// Up to three cities belong to the player.
class Owns extends Bonus {
  const Owns(this.first, [this.second, this.third]);
  final Field first;
  final Field? second;
  final Field? third;
}

/// Why a unit matters.
enum Tag { target, keep, hunt }

/// A unit at the begin of a mission.
class Setup {
  const Setup(
    this.owner,
    this.type,
    this.field, {
    this.cargo,
    this.count = 0,
    this.hp,
    this.tag,
    this.cargoTag,
  });
  final int owner;
  final UnitType type;
  final Field field;
  final UnitType? cargo;
  final int count;

  /// Null if it is not damaged.
  final int? hp;
  final Tag? tag;
  final Tag? cargoTag;
}

class Mission {
  const Mission(
    this.id, {
    required this.map,
    required this.cities,
    required this.goal,
    this.bonuses = const [],
    required this.rounds,
    required this.level,
    required this.units,
    this.rules = RuleSet.standard,
    this.sight = Sight.fog,
    this.lessons = const {},
    this.isAlone = false,
  });

  final MissionId id;

  /// `.` is sea, `#` land, `*` a free city, `0` and `1` one of that player.
  final List<String> map;
  final Map<Field, String> cities;
  final Goal goal;
  final List<Bonus> bonuses;
  final int? rounds;

  /// Of the opponent, on the middle level.
  final ComputerLevel level;
  final List<Setup> units;
  final RuleSet rules;
  final Sight sight;

  /// What is explained on the way.
  final Set<Lesson> lessons;

  /// Whether the opponent, which there must be, never does anything.
  final bool isAlone;

  /// How many stars there are.
  int get stars => 1 + bonuses.length;

  static Mission of(MissionId id) => switch (id.part) {
    CampaignPart.training => training,
    CampaignPart.fogWar => missions,
  }[id.number - 1];

  int posOf(Field field) => field.$2 * map.first.length + field.$1;

  /// What the cities are called here.
  Map<int, String> get names => {
    for (final MapEntry(:key, :value) in cities.entries) posOf(key): value,
  };

  /// Puts everything in its place. Only the dice differ with the [seed].
  (GameState, Map<Tag, Set<int>>) begin(int seed) {
    final grid = Grid(map.first.length, map.length);
    final cells = map.join().split('');
    final state = GameState(
      rules: rules,
      sight: sight,
      grid: grid,
      terrain: List.unmodifiable([
        for (final c in cells) c == '.' ? Terrain.sea : Terrain.land,
      ]),
      cities: {
        for (final (pos, c) in cells.indexed)
          if (c != '.' && c != '#') pos: City(pos: pos, owner: int.tryParse(c)),
      },
      units: {},
      players: [
        for (var p = 0; p < 2; p++) PlayerState(explored: Uint8List(grid.size)),
      ],
      rng: Rng(seed),
      skipIdle: true,
    );
    final tags = <Tag, Set<int>>{};
    int add(Setup u, UnitType type, Tag? tag, {int? hp, int? host}) {
      final stats = state.rules[type];
      final id =
          state.players[u.owner].nextUnit++ * GameState.maxPlayers + u.owner;
      state.units[id] = Unit(
        id: id,
        owner: u.owner,
        type: type,
        pos: posOf(u.field),
        hp: hp ?? stats.hp,
        movesLeft: state.rules.speed(type, hp ?? stats.hp),
        fuel: stats.fuel,
        host: host,
      );
      if (tag != null) (tags[tag] ??= {}).add(id);
      return id;
    }

    for (final u in units) {
      final id = add(u, u.type, u.tag, hp: u.hp);
      for (var i = 0; i < u.count; i++) {
        add(u, u.cargo!, u.cargoTag, host: id);
      }
    }
    if (sight != Sight.fog) {
      for (final p in state.players) {
        p.explored.fillRange(0, grid.size, 1);
        p.knownCities.addAll({
          for (final c in state.cities.values) c.pos: c.owner,
        });
      }
    }
    // The orders say where to go, so these places are known.
    final me = state.players.first;
    final told = switch (goal) {
      Conquer(secret: true) => const <Field>[],
      Conquer(:final cities) => cities,
      Ashore(:final city) || Defend(:final city) => [city],
      Sink() => const <Field>[],
    };
    for (final field in told) {
      final pos = posOf(field);
      for (final p in [pos, ...grid.neighbors(pos)]) {
        me.explored[p] = 1;
      }
      me.knownCities[pos] = state.cities[pos]!.owner;
    }
    putInPlay(state);
    // Where the ship was seen last.
    for (final id in tags[Tag.target] ?? const <int>{}) {
      final ship = state.units[id]!;
      me.explored[ship.pos] = 1;
      me.sightings[ship.pos] = Sighting(ship.owner, ship.type, state.turn);
    }
    return (state, tags);
  }
}

/// A mission that is being played.
class MissionRun {
  MissionRun(this.id, this.level, this.tags);

  MissionRun.fromJson(Map<String, dynamic> j)
    : id = MissionId.values.byName(j['id'] as String),
      level = MissionLevel.values.byName(j['level'] as String),
      _won = j['won'] as bool?,
      tags = {
        for (final MapEntry(:key, :value)
            in (j['tags'] as Map<String, dynamic>).entries)
          Tag.values.byName(key): {...(value as List).cast<int>()},
      } {
    for (final star in j['stars'] as List) {
      stars.add(star as int);
    }
  }

  final MissionId id;
  final MissionLevel level;

  /// The units that matter.
  final Map<Tag, Set<int>> tags;

  Mission get mission => Mission.of(id);
  int? get rounds => level.roundsOf(mission);

  /// Null while it goes on.
  bool? get won => _won;
  bool? _won;

  /// Whether the player called it off.
  bool gaveUp = false;

  /// What was earned: 0 for the goal, then the bonuses.
  final Set<int> stars = {};

  Map<String, dynamic> toJson() => {
    'id': id.name,
    'level': level.name,
    'won': ?_won,
    'tags': {for (final e in tags.entries) e.key.name: e.value.toList()},
    'stars': stars.toList(),
  };

  /// Looks whether it is over.
  void judge(GameState state) {
    if (_won != null) return;
    bool owns(Field f) => state.cities[mission.posOf(f)]?.owner == 0;
    final late = switch (rounds) {
      final last? => state.turn > last,
      null => false,
    };
    if (state.winner == 0) {
      _won = true;
    } else if (state.winner != null || !state.players.first.alive) {
      _won = false;
    } else {
      _won = switch (mission.goal) {
        Conquer(:final cities) => cities.every(owns) ? true : null,
        Defend(:final city) => !owns(city) ? false : (late ? true : null),
        final Ashore goal => switch (ashore(state)) {
          final n when n >= goal.count => true,
          _ when _tooFew(state, goal.count) => false,
          _ => null,
        },
        Sink() => _gone(state, Tag.target) ? true : null,
      };
      if (late) _won ??= false;
    }
    if (_won != true) return;
    stars.add(0);
    for (final (i, bonus) in mission.bonuses.indexed) {
      final earned = switch (bonus) {
        Within(:final turns) => state.turn <= turns,
        Keep() => (tags[Tag.keep] ?? const {}).every(state.units.containsKey),
        Hunt() => _gone(state, Tag.hunt),
        Owns(:final first, :final second, :final third) => [
          first,
          ?second,
          ?third,
        ].every(owns),
      };
      if (earned) stars.add(i + 1);
    }
  }

  bool _gone(GameState state, Tag tag) =>
      !(tags[tag] ?? const <int>{}).any(state.units.containsKey);

  bool _tooFew(GameState state, int count) =>
      !state.cities.values.any((c) => c.owner == 0) &&
      state.unitsOf(0).where((u) => u.type == UnitType.army).length < count;

  /// How many armies are on the island they are to reach.
  int ashore(GameState state) => _count(
    state.grid,
    (pos) => state.terrain[pos] == Terrain.land,
    state.unitsOf(0),
  );

  int ashoreOf(PlayerView view) => _count(
    view.grid,
    (pos) => mission.map[view.grid.y(pos)][view.grid.x(pos)] != '.',
    view.units.values,
  );

  int _count(Grid grid, bool Function(int) isLand, Iterable<Unit> units) {
    final goal = mission.goal;
    if (goal is! Ashore) return 0;
    final island = {mission.posOf(goal.city)}, next = [...island];
    while (next.isNotEmpty) {
      for (final n in grid.neighbors(next.removeLast())) {
        if (isLand(n) && island.add(n)) next.add(n);
      }
    }
    return units
        .where(
          (u) =>
              u.type == UnitType.army &&
              u.host == null &&
              island.contains(u.pos),
        )
        .length;
  }

  /// What is still to be done, as far as it can be shown on the map.
  Set<int> goalsOf(PlayerView view) => switch (mission.goal) {
    Conquer(:final cities) => {
      for (final f in cities)
        if (!view.ownCities.containsKey(mission.posOf(f)) &&
            view.knownCities.containsKey(mission.posOf(f)))
          mission.posOf(f),
    },
    Defend(:final city) || Ashore(:final city) => {mission.posOf(city)},
    Sink() => const {},
  };
}

/// How far the player has come with one mission.
class MissionResult {
  MissionResult({Set<int>? stars, this.failed = 0, this.level})
    : stars = stars ?? {};

  /// All that were ever earned, not necessarily at once.
  final Set<int> stars;

  /// How often it went wrong.
  int failed;

  /// The hardest level on which it was won.
  MissionLevel? level;

  bool get won => stars.contains(0);
}

/// What was achieved in the campaign, on this device.
class Campaign {
  Campaign(this._storage);
  final TextStorage _storage;
  static const _key = 'campaign';

  /// Whoever fails that often may go on nevertheless.
  static const patience = 2;

  Future<Map<MissionId, MissionResult>> results() async {
    try {
      final text = await _storage.read(_key);
      return text == null ? {} : _parse(jsonDecode(text));
    } on Object {
      return {};
    }
  }

  Map<MissionId, MissionResult> _parse(Object? json) => {
    for (final MapEntry(:key, :value) in (json as Map<String, dynamic>).entries)
      ?MissionId.values.asNameMap()[key]: MissionResult(
        stars: {...(value['stars'] as List).cast<int>()},
        failed: value['failed'] as int,
        level: MissionLevel.values.asNameMap()[value['level']],
      ),
  };

  Future<void> _write(Map<MissionId, MissionResult> all) =>
      _storage.write(_key, jsonEncode(_json(all)));

  Map<String, dynamic> _json(Map<MissionId, MissionResult> all) => {
    for (final MapEntry(:key, :value) in all.entries)
      key.name: {
        'stars': value.stars.toList(),
        'failed': value.failed,
        'level': ?value.level?.name,
      },
  };

  /// Adds the outcome of [run].
  Future<void> add(MissionRun run) async {
    final won = run.won;
    if (won == null) return;
    final all = await results();
    final result = all[run.id] ??= MissionResult();
    if (won) {
      result.stars.addAll(run.stars);
      if ((result.level?.index ?? -1) < run.level.index) {
        result.level = run.level;
      }
    } else {
      result.failed++;
    }
    await _write(all);
  }

  static bool isOpen(MissionId id, Map<MissionId, MissionResult> results) {
    if (id.part == CampaignPart.training ||
        id.number == 1 ||
        (results[id]?.won ?? false)) {
      return true;
    }
    final before = MissionId.values[id.index - 1];
    final result = results[before];
    return isOpen(before, results) &&
        result != null &&
        (result.won || result.failed >= patience);
  }

  Future<Map<String, dynamic>> export() async => _json(await results());

  /// Keeps the best of both.
  Future<void> import(Object? json) async {
    if (json is! Map<String, dynamic>) return;
    final Map<MissionId, MissionResult> more;
    try {
      more = _parse(json);
    } on Object {
      return;
    }
    final all = await results();
    for (final MapEntry(:key, :value) in more.entries) {
      final mine = all[key] ??= MissionResult();
      mine.stars.addAll(value.stars);
      if (value.failed > mine.failed) mine.failed = value.failed;
      if ((value.level?.index ?? -1) > (mine.level?.index ?? -1)) {
        mine.level = value.level;
      }
    }
    await _write(all);
  }
}
