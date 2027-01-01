import 'dart:convert';
import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';

import '../city_names.dart';
import '../frame.dart';
import 'campaign.dart';
import 'picture.dart';

/// What players make themselves.
enum WorkKind {
  /// For ordinary games with two to four players.
  map,

  /// A single mission.
  scenario,

  /// Several missions, one after the other.
  campaign,
}

/// The begin of a game drawn by a player: the map, who is where, and for
/// missions also what is to be done.
class Draft {
  Draft({
    String? id,
    this.name = '',
    required this.width,
    required this.height,
    List<String>? cells,
    this.rules = RuleSet.standard,
    this.sight = Sight.fog,
    this.goal = const Conquer([]),
  }) : id = id ?? newId(),
       cells = cells ?? List.filled(width * height, sea);

  /// Throws if it makes no sense, as it may come from anywhere.
  factory Draft.fromJson(Map<String, dynamic> j) {
    final width = j['width'] as int, height = j['height'] as int;
    _check(
      width >= minWidth &&
          width <= maxWidth &&
          height >= minHeight &&
          height <= maxHeight,
    );
    Field field(Object? json) {
      final [x as int, y as int] = json as List;
      _check(x >= 0 && y >= 0 && x < width && y < height);
      return (x, y);
    }

    List<Field> fields(Object? json) => [
      for (final f in json as List? ?? const []) field(f),
    ];
    final draft = Draft(
      id: _id(j['id']),
      name: _text(j['name'], maxName),
      width: width,
      height: height,
      cells: StartMap.unpack(j['map'] as String, width * height),
      rules: RuleSet.byId(j['rules'] as String),
      sight: Sight.values.byName(j['sight'] as String),
      goal: _goalFrom(j['goal'] as Map<String, dynamic>, field, fields),
    );
    for (final [f, name] in (j['names'] as List).cast<List<dynamic>>()) {
      draft.names[field(f)] = _text(name, maxName);
    }
    for (final [f, share] in (j['quality'] as List).cast<List<dynamic>>()) {
      final percent = share as int;
      _check(percent >= RuleSet.minCity && percent <= RuleSet.maxCity);
      draft.quality[field(f)] = percent;
    }
    for (final [f, type] in (j['specialties'] as List).cast<List<dynamic>>()) {
      draft.specialties[field(f)] = UnitType.values.byName(type as String);
    }
    draft
      ..resources.addAll(fields(j['resources']))
      ..roads.addAll(fields(j['roads']))
      ..capitals.addAll(fields(j['capitals']))
      ..supply = _within(j['supply'], 0, maxSupply)
      ..level = ComputerLevel.values.byName(j['level'] as String)
      ..rounds = j['rounds'] == null ? null : _within(j['rounds'], 1, maxRounds)
      ..isAlone = j['alone'] as bool? ?? false
      ..before = _text(j['before'], maxText)
      ..after = _text(j['after'], maxText)
      ..picture = switch (j['picture']) {
        final Map<String, dynamic> p => Picture.fromJson(p),
        _ => null,
      };
    for (final (i, side) in (j['sides'] as List).take(2).indexed) {
      draft.sides[i] = _text(side, maxSide);
    }
    for (final b in (j['bonuses'] as List).take(maxBonuses)) {
      draft.bonuses.add(_bonusFrom(b as Map<String, dynamic>, fields));
    }
    for (final u in j['units'] as List) {
      draft.units.add(_setupFrom(u as Map<String, dynamic>, field));
    }
    _check(draft.units.length <= maxUnits);
    draft.tidy();
    return draft;
  }

  /// Takes over one of the missions of the game, to change it.
  factory Draft.of(
    MissionId id, {
    required String name,
    required String before,
    required String after,
    required List<String> sides,
  }) {
    final m = id.mission;
    return Draft(
        name: name,
        width: m.map.first.length,
        height: m.map.length,
        cells: m.map.join().split(''),
        rules: m.rules,
        sight: m.sight,
        goal: m.goal,
      )
      ..names.addAll(m.cities)
      ..quality.addAll(m.quality)
      ..specialties.addAll(m.specialties)
      ..resources.addAll(m.resources)
      ..roads.addAll(m.roads)
      ..supply = m.supply
      ..level = m.level
      ..rounds = m.rounds
      ..isAlone = m.isAlone
      ..before = before
      ..after = after
      ..sides.setAll(0, sides)
      ..bonuses.addAll(m.bonuses)
      ..units.addAll(m.units)
      ..picture = Picture(like: id);
  }

  /// Rolls a map like for an ordinary game. Throws if none fits.
  factory Draft.rolled(GameConfig config, {String name = ''}) {
    final state = newGame(config);
    final grid = state.grid;
    Field at(int pos) => (grid.x(pos), grid.y(pos));
    return Draft(
        name: name,
        width: grid.width,
        height: grid.height,
        cells: [
          for (var pos = 0; pos < grid.size; pos++)
            switch (state.cities[pos]) {
              City(:final owner) => owner == null ? free : '$owner',
              null when state.terrain[pos] == Terrain.sea => sea,
              null when state.ground.isEmpty => land,
              null => letters[state.ground[pos]] ?? land,
            },
        ],
        rules: config.rules,
        sight: config.sight,
        // A goal to begin with, so that a scenario can be played at once.
        goal: Conquer([
          for (final c in state.cities.values)
            if (c.owner == 1) at(c.pos),
        ]),
      )
      ..resources.addAll(state.resources.map(at))
      ..quality.addAll({
        for (final c in state.cities.values)
          if (c.efficiency != RuleSet.fullCity) at(c.pos): c.efficiency,
      })
      ..capitals.addAll([for (final p in state.players) ?p.capital].map(at))
      ..specialties.addAll({
        for (final c in state.cities.values) at(c.pos): ?c.specialty,
      });
  }

  static const sea = StartMap.sea, land = StartMap.land;
  static const free = StartMap.freeCity;

  static const minWidth = StartMap.minWidth, maxWidth = StartMap.maxWidth;
  static const minHeight = StartMap.minHeight, maxHeight = StartMap.maxHeight;
  static const maxName = StartMap.maxName, maxSupply = StartMap.maxSupply;
  static const maxSide = 20, maxText = 1500, maxRounds = 300, maxBonuses = 3;
  static const maxUnits = 300, maxCargo = StartMap.maxCargo;

  /// How land is written, by what it is like.
  static final letters = {
    Ground.clear: land,
    for (final e in Mission.grounds.entries) e.value: e.key,
  };

  final String id;
  String name;
  int width;
  int height;

  /// Row by row, one letter per field as in [Mission.map]. There can be up to
  /// four players on maps.
  List<String> cells;

  /// Of cities; those without one get an invented name.
  final Map<Field, String> names = {};
  final Map<Field, int> quality = {};
  final Map<Field, UnitType> specialties = {};
  final Set<Field> resources = {};
  final Set<Field> roads = {};

  /// One for a player at most. Only matters in rules with capitals.
  final Set<Field> capitals = {};
  final List<Setup> units = [];
  RuleSet rules;
  Sight sight;
  int supply = 0;

  // The rest is only for missions.

  /// How the player and the opponent are called, empty for the usual names.
  final List<String> sides = ['', ''];
  String before = '';
  String after = '';
  Goal goal;
  final List<Bonus> bonuses = [];
  int? rounds = 60;
  ComputerLevel level = ComputerLevel.normal;

  /// Whether the opponent never does anything.
  bool isAlone = false;

  /// Null to have one suggested.
  Picture? picture;

  Picture get shown => picture ?? Picture.suggest(this);

  static String newId() {
    final random = Random();
    return [
      for (var i = 0; i < 12; i++)
        'abcdefghijklmnopqrstuvwxyz0123456789'[random.nextInt(36)],
    ].join();
  }

  /// The same again, under another [id] if there shall be two of them.
  Draft copy({bool asNew = false}) =>
      Draft.fromJson({...toJson(), if (asNew) 'id': newId()});

  // ------------------------------------------------------------------ Fields

  bool contains(Field f) =>
      f.$1 >= 0 && f.$2 >= 0 && f.$1 < width && f.$2 < height;

  int posOf(Field f) => f.$2 * width + f.$1;
  Field at(int pos) => (pos % width, pos ~/ width);

  String operator [](Field f) => cells[posOf(f)];

  static bool isCityLetter(String letter) => StartMap.isCityLetter(letter);

  bool isCity(Field f) => isCityLetter(this[f]);
  bool isSea(Field f) => this[f] == sea;

  /// Null for free cities and everything else.
  int? ownerOf(Field f) => int.tryParse(this[f]);

  Iterable<Field> get cities => [
    for (final (pos, c) in cells.indexed)
      if (isCityLetter(c)) at(pos),
  ];

  /// Every city has a name, given or invented.
  String nameOf(Field f) => names[f] ?? inventedName(posOf(f));

  /// How many take part: at least two.
  int get players => [
    2,
    for (final c in cells)
      if (int.tryParse(c) case final p?) p + 1,
    for (final u in units) u.owner + 1,
  ].reduce(max);

  Iterable<Field> around(Field f, [int reach = 1]) => [
    for (var y = f.$2 - reach; y <= f.$2 + reach; y++)
      for (var x = f.$1 - reach; x <= f.$1 + reach; x++)
        if ((x, y) != f && contains((x, y))) (x, y),
  ];

  bool isCoastal(Field f) => around(f).any(isSea);

  /// Including the depths, if they matter in these rules.
  Ground groundAt(Field f) => isSea(f)
      ? rules.depths && around(f, 2).every(isSea)
            ? Ground.deep
            : Ground.clear
      : Mission.grounds[this[f]] ?? Ground.clear;

  // ----------------------------------------------------------------- Drawing

  /// Changes a field. A city there goes, unless [letter] is one as well; so
  /// does whoever cannot stand there any more. Call [tidy] after the last one.
  void paint(Field f, String letter) {
    if (!isCityLetter(letter)) {
      names.remove(f);
      quality.remove(f);
      specialties.remove(f);
    }
    if (cells[posOf(f)] != letter) capitals.remove(f);
    cells[posOf(f)] = letter;
  }

  /// Whether a unit may begin at [f], leaving aside who else is there.
  bool canStand(int owner, UnitType type, Field f) => StartMap.canStand(
    rules,
    type,
    inOwnCity: isCity(f) ? ownerOf(f) == owner : null,
    isCoastal: isCoastal(f),
    terrain: isSea(f) ? Terrain.sea : Terrain.land,
    ground: groundAt(f),
  );

  /// Whether another unit fits there. Outside of cities there is only one.
  bool canPlace(int owner, UnitType type, Field f) =>
      units.length < maxUnits &&
      canStand(owner, type, f) &&
      (isCity(f) || !units.any((u) => u.field == f));

  /// Drops what no longer fits together. Returns how many units had to go.
  int tidy() {
    final before = units.length;
    final taken = <Field>{};
    units.removeWhere(
      (u) =>
          !canStand(u.owner, u.type, u.field) ||
          !isCity(u.field) && !taken.add(u.field),
    );
    for (final (i, u) in units.indexed) {
      units[i] = _fitted(u);
    }
    resources.removeWhere(
      (f) => !rules.hasEconomy || isCity(f) || groundAt(f) == Ground.deep,
    );
    roads.removeWhere((f) => isCity(f) || !rules.usesGround);
    names.removeWhere((f, _) => !isCity(f));
    quality.removeWhere((f, _) => !isCity(f));
    specialties.removeWhere(
      (f, type) => !isCity(f) || !rules.buildable.contains(type),
    );
    final owners = <int>{};
    capitals.removeWhere(
      (f) => switch (isCity(f) ? ownerOf(f) : null) {
        null => true,
        final owner => !owners.add(owner),
      },
    );
    if (!rules.hasEconomy) supply = 0;
    goal = switch (goal) {
      Conquer(:final cities, :final secret) => Conquer([
        for (final f in cities)
          if (isCity(f)) f,
      ], secret: secret),
      final Have g when g.near != null && !contains(g.near!) => Have(
        g.type,
        g.count,
      ),
      final other => other,
    };
    for (final (i, b) in bonuses.indexed.toList()) {
      if (b is! Owns) continue;
      bonuses[i] = ownsAll([
        for (final f in [b.first, ?b.second, ?b.third])
          if (isCity(f)) f,
      ], b.first);
    }
    return before - units.length;
  }

  /// With no more on board than there is room for.
  Setup _fitted(Setup u) {
    final stats = rules[u.type];
    final hp = u.hp?.clamp(1, stats.hp);
    final cargo = u.cargo;
    final room = cargo == null ? 0 : roomFor(u.type, cargo, hp);
    final count = min(u.count, room);
    return Setup(
      u.owner,
      u.type,
      u.field,
      hp: hp == stats.hp ? null : hp,
      tag: u.tag,
      cargo: count > 0 ? cargo : null,
      count: max(0, count),
      cargoTag: count > 0 ? u.cargoTag : null,
    );
  }

  /// How many of [cargo] fit on a [type].
  int roomFor(UnitType type, UnitType cargo, [int? hp]) =>
      StartMap.roomFor(rules, type, cargo, hp);

  /// Adds fields on each side, or takes them away if negative.
  void resize({int left = 0, int top = 0, int right = 0, int bottom = 0}) {
    final wide = width + left + right, high = height + top + bottom;
    final old = [
      for (var y = 0; y < high; y++)
        for (var x = 0; x < wide; x++)
          contains((x - left, y - top)) ? this[(x - left, y - top)] : sea,
    ];
    Field move(Field f) => (f.$1 + left, f.$2 + top);
    bool stays(Field f) {
      final (x, y) = move(f);
      return x >= 0 && y >= 0 && x < wide && y < high;
    }

    void moveAll<T>(Map<Field, T> map) {
      final moved = {
        for (final e in map.entries)
          if (stays(e.key)) move(e.key): e.value,
      };
      map
        ..clear()
        ..addAll(moved);
    }

    void moveSet(Set<Field> set) {
      final moved = set.where(stays).map(move).toSet();
      set
        ..clear()
        ..addAll(moved);
    }

    moveAll(names);
    moveAll(quality);
    moveAll(specialties);
    moveSet(resources);
    moveSet(roads);
    moveSet(capitals);
    final kept = [
      for (final u in units)
        if (stays(u.field)) u.movedTo(move(u.field)),
    ];
    units
      ..clear()
      ..addAll(kept);
    // Nowhere, if it was cut off.
    Field to(Field f) => stays(f) ? move(f) : (0, 0);
    goal = switch (goal) {
      Conquer(:final cities, :final secret) => Conquer(
        cities.where(stays).map(move).toList(),
        secret: secret,
      ),
      Defend(:final city) => Defend(to(city)),
      Ashore(:final city, :final count) => Ashore(to(city), count),
      Raze(:final city) => Raze(to(city)),
      Have(:final type, :final count, :final near, :final reach) => Have(
        type,
        count,
        near: near == null || !stays(near) ? null : move(near),
        reach: reach,
      ),
      final other => other,
    };
    for (final (i, b) in bonuses.indexed.toList()) {
      if (b is! Owns) continue;
      bonuses[i] = ownsAll(
        [
          for (final f in [b.first, ?b.second, ?b.third])
            if (stays(f)) move(f),
        ],
        (0, 0),
      );
    }
    cells = old;
    width = wide;
    height = high;
    tidy();
  }

  /// Up to three cities; [other] stands for none.
  static Owns ownsAll(List<Field> cities, Field other) => Owns(
    cities.elementAtOrNull(0) ?? other,
    cities.elementAtOrNull(1),
    cities.elementAtOrNull(2),
  );

  // ----------------------------------------------------------------- Playing

  /// Everything a mission consists of.
  Mission toMission(MissionRef ref) => Mission(
    ref,
    map: [
      for (var y = 0; y < height; y++)
        cells.sublist(y * width, (y + 1) * width).join(),
    ],
    cities: {for (final f in cities) f: nameOf(f)},
    goal: goal,
    bonuses: bonuses,
    rounds: rounds,
    level: level,
    units: units,
    rules: rules,
    quality: quality,
    specialties: specialties,
    resources: [...resources],
    roads: [...roads],
    capitals: [...capitals],
    supply: supply,
    sight: sight,
    isAlone: isAlone,
  );

  /// What an ordinary game on this map needs, without anything that is only
  /// for missions.
  StartMap toStart() {
    final d = copy();
    return StartMap(
      width: d.width,
      height: d.height,
      cells: d.cells,
      rules: d.rules,
      sight: d.sight,
      name: StartMap.tidyName(d.name),
      names: {
        for (final e in d.names.entries)
          if (StartMap.tidyName(e.value) case final name when name.isNotEmpty)
            d.posOf(e.key): name,
      },
      quality: {for (final e in d.quality.entries) d.posOf(e.key): e.value},
      specialties: {
        for (final e in d.specialties.entries) d.posOf(e.key): e.value,
      },
      resources: d.resources.map(d.posOf).toSet(),
      roads: d.roads.map(d.posOf).toSet(),
      units: [for (final u in d.units) u.at(d.posOf(u.field))],
      supply: d.supply,
      capitals: d.capitals.map(d.posOf).toSet(),
    );
  }

  /// The begin of a game on this map for everybody on it.
  GameState begin(int seed, {List<Efficiency> efficiencies = const []}) =>
      toStart().begin(seed, efficiencies: efficiencies);

  /// What the cities are called, by field.
  Map<int, String> get places => {for (final f in cities) posOf(f): nameOf(f)};

  /// What has to be put right before it can be played, as far as that can be
  /// known without playing.
  List<Problem> problems(WorkKind kind) {
    final found = <Problem>[];
    bool isThere(int p) =>
        cities.any((f) => ownerOf(f) == p) || units.any((u) => u.owner == p);
    if (kind == WorkKind.map) {
      for (var p = 0; p < players; p++) {
        if (!cities.any((f) => ownerOf(f) == p)) {
          found.add(Problem(ProblemKind.noCity, player: p));
        }
      }
      return found;
    }
    if (players > 2) found.add(const Problem(ProblemKind.tooMany));
    for (var p = 0; p < 2; p++) {
      if (!isThere(p)) found.add(Problem(ProblemKind.nobody, player: p));
    }
    bool isMine(Field f) => contains(f) && ownerOf(f) == 0 && isCity(f);
    final wrongGoal = switch (goal) {
      Conquer(:final cities) =>
        cities.isEmpty || cities.every(isMine) ? ProblemKind.goalCities : null,
      Defend(:final city) =>
        !isMine(city)
            ? ProblemKind.goalOwnCity
            : rounds == null
            ? ProblemKind.goalNeedsTime
            : null,
      Ashore(:final city, :final count) =>
        !contains(city) || !isCity(city)
            ? ProblemKind.goalCity
            : count < 1
            ? ProblemKind.goalCount
            : null,
      Raze(:final city) =>
        !contains(city) || !isCity(city) || ownerOf(city) != 1
            ? ProblemKind.goalEnemyCity
            : null,
      Sink() => _marks(Tag.target) == 0 ? ProblemKind.goalTargets : null,
      Have(:final type, :final count) =>
        !rules.has(type)
            ? ProblemKind.goalType
            : count < 1 ||
                  count <=
                      units.fold(
                        0,
                        (n, u) =>
                            n +
                            (u.owner == 0 && u.type == type ? 1 : 0) +
                            (u.owner == 0 && u.cargo == type ? u.count : 0),
                      )
            ? ProblemKind.goalCount
            : null,
      Own(:final count) =>
        count > cities.length ||
                count <= cities.where((f) => ownerOf(f) == 0).length
            ? ProblemKind.goalCount
            : null,
    };
    if (wrongGoal != null) found.add(Problem(wrongGoal));
    for (final b in bonuses) {
      final wrong = switch (b) {
        Keep() => _marks(Tag.keep) == 0 ? ProblemKind.bonusKeep : null,
        Hunt() => _marks(Tag.hunt) == 0 ? ProblemKind.bonusHunt : null,
        Owns(:final first) =>
          !contains(first) || !isCity(first) ? ProblemKind.bonusCities : null,
        Within(:final turns) =>
          turns < 1 || (rounds != null && turns >= rounds!)
              ? ProblemKind.bonusWithin
              : null,
      };
      if (wrong != null) found.add(Problem(wrong));
    }
    return found;
  }

  int _marks(Tag tag) => units.fold(
    0,
    (n, u) => n + (u.tag == tag ? 1 : 0) + (u.cargoTag == tag ? u.count : 0),
  );

  /// The units with [tag], and how many of each.
  Map<UnitType, int> marked(Tag tag) {
    final found = <UnitType, int>{};
    void add(UnitType type, int n) =>
        found.update(type, (m) => m + n, ifAbsent: () => n);
    for (final u in units) {
      if (u.tag == tag) add(u.type, 1);
      if (u.cargoTag == tag) add(u.cargo!, u.count);
    }
    return found;
  }

  // ----------------------------------------------------------------- Keeping

  Map<String, dynamic> toJson() {
    List<int> of(Field f) => [f.$1, f.$2];
    return {
      'id': id,
      'name': name,
      'width': width,
      'height': height,
      'map': StartMap.pack(cells),
      'rules': rules.id,
      'sight': sight.name,
      'names': [
        for (final e in names.entries) [of(e.key), e.value],
      ],
      'quality': [
        for (final e in quality.entries) [of(e.key), e.value],
      ],
      'specialties': [
        for (final e in specialties.entries) [of(e.key), e.value.name],
      ],
      'resources': resources.map(of).toList(),
      'roads': roads.map(of).toList(),
      if (capitals.isNotEmpty) 'capitals': capitals.map(of).toList(),
      'units': [
        for (final u in units)
          {
            'owner': u.owner,
            'type': u.type.name,
            'at': of(u.field),
            'hp': ?u.hp,
            'tag': ?u.tag?.name,
            if (u.cargo != null) ...{
              'cargo': u.cargo!.name,
              'count': u.count,
              'cargoTag': ?u.cargoTag?.name,
            },
          },
      ],
      'supply': supply,
      'sides': sides,
      'before': before,
      'after': after,
      'goal': _goalJson(goal, of),
      'bonuses': [for (final b in bonuses) _bonusJson(b, of)],
      'rounds': rounds,
      'level': level.name,
      if (isAlone) 'alone': true,
      'picture': ?picture?.toJson(),
    };
  }

  /// What is to be done. If it changes, old stars mean nothing any more.
  String get tasks => jsonEncode([
    _goalJson(goal, (f) => [f.$1, f.$2]),
    for (final b in bonuses) _bonusJson(b, (f) => [f.$1, f.$2]),
  ]);

  static Map<String, dynamic> _goalJson(
    Goal goal,
    List<int> Function(Field) of,
  ) => switch (goal) {
    Conquer(:final cities, :final secret) => {
      'kind': 'conquer',
      'cities': cities.map(of).toList(),
      if (secret) 'secret': true,
    },
    Defend(:final city) => {'kind': 'defend', 'city': of(city)},
    Ashore(:final city, :final count) => {
      'kind': 'ashore',
      'city': of(city),
      'count': count,
    },
    Sink() => {'kind': 'sink'},
    Have(:final type, :final count, :final near, :final reach) => {
      'kind': 'have',
      'type': type.name,
      'count': count,
      if (near != null) ...{'near': of(near), 'reach': reach},
    },
    Raze(:final city) => {'kind': 'raze', 'city': of(city)},
    Own(:final count) => {'kind': 'own', 'count': count},
  };

  static Goal _goalFrom(
    Map<String, dynamic> j,
    Field Function(Object?) field,
    List<Field> Function(Object?) fields,
  ) => switch (j['kind']) {
    'conquer' => Conquer(
      fields(j['cities']),
      secret: j['secret'] as bool? ?? false,
    ),
    'defend' => Defend(field(j['city'])),
    'ashore' => Ashore(field(j['city']), _within(j['count'], 0, 99)),
    'sink' => const Sink(),
    'have' => Have(
      UnitType.values.byName(j['type'] as String),
      _within(j['count'], 0, 99),
      near: j['near'] == null ? null : field(j['near']),
      reach: j['reach'] == null ? 4 : _within(j['reach'], 0, maxWidth),
    ),
    'raze' => Raze(field(j['city'])),
    'own' => Own(_within(j['count'], 0, maxWidth * maxHeight)),
    _ => throw const FormatException('Unknown goal'),
  };

  static Map<String, dynamic> _bonusJson(
    Bonus bonus,
    List<int> Function(Field) of,
  ) => switch (bonus) {
    Within(:final turns) => {'kind': 'within', 'turns': turns},
    Keep() => {'kind': 'keep'},
    Hunt() => {'kind': 'hunt'},
    Owns(:final first, :final second, :final third) => {
      'kind': 'owns',
      'cities': [first, ?second, ?third].map(of).toList(),
    },
  };

  static Bonus _bonusFrom(
    Map<String, dynamic> j,
    List<Field> Function(Object?) fields,
  ) => switch (j['kind']) {
    'within' => Within(_within(j['turns'], 0, maxRounds)),
    'keep' => const Keep(),
    'hunt' => const Hunt(),
    'owns' => ownsAll(fields(j['cities']), (0, 0)),
    _ => throw const FormatException('Unknown bonus'),
  };

  static Setup _setupFrom(
    Map<String, dynamic> j,
    Field Function(Object?) field,
  ) {
    final cargo = j['cargo'];
    return Setup(
      _within(j['owner'], 0, GameState.maxPlayers - 1),
      UnitType.values.byName(j['type'] as String),
      field(j['at']),
      hp: j['hp'] == null ? null : _within(j['hp'], 1, 99),
      tag: Tag.values.asNameMap()[j['tag']],
      cargo: cargo == null ? null : UnitType.values.byName(cargo as String),
      count: cargo == null ? 0 : _within(j['count'], 0, maxCargo),
      cargoTag: Tag.values.asNameMap()[j['cargoTag']],
    );
  }

  static void _check(bool isFine) {
    if (!isFine) throw const FormatException('Invalid map');
  }

  static int _within(Object? value, int low, int high) {
    final n = value as int;
    _check(n >= low && n <= high);
    return n;
  }
}

String _text(Object? value, int longest) {
  final text = value as String? ?? '';
  return text.length > longest ? text.substring(0, longest) : text;
}

/// Ids become part of the names under which things are stored.
String _id(Object? value) {
  final id = value as String;
  if (!RegExp(r'^[a-z0-9]{6,24}$').hasMatch(id)) {
    throw const FormatException('Invalid id');
  }
  return id;
}

enum ProblemKind {
  noCity,
  nobody,
  tooMany,
  goalCities,
  goalCity,
  goalOwnCity,
  goalEnemyCity,
  goalNeedsTime,
  goalTargets,
  goalType,
  goalCount,
  bonusKeep,
  bonusHunt,
  bonusCities,
  bonusWithin,
}

/// Why a draft cannot be played yet.
class Problem {
  const Problem(this.kind, {this.player});
  final ProblemKind kind;
  final int? player;
}

/// A mission made by a player. Games keep all of it, so that they can go on
/// even if the draft is changed or deleted.
class OwnMission implements MissionRef {
  OwnMission(this.draft, {this.work, this.number});

  /// Only what is needed to look up results.
  OwnMission.ofKey(String key)
    : draft = Draft(id: key.substring(prefix.length), width: 1, height: 1),
      work = null,
      number = null;

  OwnMission.fromJson(Map<String, dynamic> j)
    : this(
        Draft.fromJson(j['draft'] as Map<String, dynamic>),
        work: j['work'] as String?,
        number: j['number'] as int?,
      );

  static const prefix = 'own-';

  final Draft draft;

  /// The campaign it belongs to and its number there, null for scenarios.
  final String? work;
  final int? number;

  @override
  String get key => '$prefix${draft.id}';

  @override
  late final Mission mission = draft.toMission(this);

  Map<String, dynamic> toJson() => {
    'draft': draft.toJson(),
    'work': ?work,
    'number': ?number,
  };

  @override
  bool operator ==(Object other) => other is OwnMission && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// A map, a scenario or a campaign made by a player.
class OwnWork {
  OwnWork(this.kind, {String? id, this.name = '', List<Draft>? drafts})
    : id = id ?? Draft.newId(),
      drafts = drafts ?? [];

  factory OwnWork.fromJson(Map<String, dynamic> j) {
    final kind = WorkKind.values.byName(j['kind'] as String);
    final work =
        OwnWork(
            kind,
            id: _id(j['id']),
            name: _text(j['name'], Draft.maxName),
            drafts: [
              for (final d in j['drafts'] as List)
                Draft.fromJson(d as Map<String, dynamic>),
            ],
          )
          ..intro = _text(j['intro'], Draft.maxText)
          ..done = _text(j['done'], Draft.maxText)
          ..changed = DateTime.fromMillisecondsSinceEpoch(j['changed'] as int);
    if (work.drafts.length > maxMissions ||
        kind != WorkKind.campaign && work.drafts.length != 1) {
      throw const FormatException('Wrong number of missions');
    }
    return work;
  }

  static const maxMissions = 20;

  final String id;
  final WorkKind kind;

  /// Maps and scenarios are called like their only draft.
  String name;
  String intro = '';

  /// What is told after the last mission.
  String done = '';
  final List<Draft> drafts;
  DateTime changed = DateTime.now();

  Draft get draft => drafts.single;
  String get title => kind == WorkKind.campaign ? name : draft.name;

  List<OwnMission> get missions => [
    for (final (i, d) in drafts.indexed)
      kind == WorkKind.campaign
          ? OwnMission(d, work: id, number: i + 1)
          : OwnMission(d),
  ];

  /// The rules it is played with, each once.
  List<RuleSet> get rules => {for (final d in drafts) d.rules.plain}.toList();

  OwnWork copy() =>
      OwnWork(
          kind,
          name: name,
          drafts: [for (final d in drafts) d.copy(asNew: true)],
        )
        ..intro = intro
        ..done = done;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'name': name,
    'intro': intro,
    'done': done,
    'changed': changed.millisecondsSinceEpoch,
    'drafts': [for (final d in drafts) d.toJson()],
  };

  /// Whether it is the same, no matter when it was stored.
  bool isLike(OwnWork other) {
    String text(OwnWork w) => jsonEncode({...w.toJson(), 'changed': 0});
    return text(this) == text(other);
  }

  static const _mark = 'FOGFRONT:';

  /// For passing it on through a server.
  Map<String, dynamic> toShared() => {'fogfrontWork': 1, ...toJson()};

  static OwnWork fromShared(Map<String, dynamic> json) =>
      read(jsonEncode(json));

  /// For passing it on as a file.
  String toFile() => jsonEncode(toShared());

  /// For passing it on as a message. Nothing in it gets changed on the way,
  /// like quotation marks would.
  String toCode() => _mark + base64Url.encode(utf8.encode(toFile()));

  /// Understands both. Throws a [FormatException] for anything else.
  static OwnWork read(String text) {
    try {
      var data = text.trim();
      final at = data.indexOf(_mark);
      if (at >= 0) {
        final code = data
            .substring(at + _mark.length)
            .replaceAll(RegExp(r'\s'), '');
        data = utf8.decode(base64Url.decode(base64Url.normalize(code)));
      }
      final json = jsonDecode(data) as Map<String, dynamic>;
      if (json['fogfrontWork'] != 1) throw const FormatException('No work');
      return OwnWork.fromJson(json);
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      throw FormatException('$e');
    }
  }
}

/// Where a work was put on a server.
class Published {
  const Published(this.server, this.key, {this.code, this.at});

  Published.fromJson(Map<String, dynamic> j)
    : server = Uri.parse(j['server'] as String),
      key = j['key'] as String,
      code = j['code'] as String?,
      at = switch (j['at']) {
        final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
        _ => null,
      };

  final Uri server;

  /// Whoever has it can change what is behind the link, or end it. So it is
  /// never part of the work itself.
  final String key;

  /// Null as long as it is not certain that the server has it.
  final String? code;

  /// When the work was changed last, as it is on the server.
  final DateTime? at;

  WorkLink? get link => switch (code) {
    final code? => WorkLink(server, code),
    null => null,
  };

  Map<String, dynamic> toJson() => {
    'server': '$server',
    'key': key,
    'code': ?code,
    'at': ?at?.millisecondsSinceEpoch,
  };
}

/// Everything the player has made, on this device.
class Workshop {
  Workshop(this._storage);
  final TextStorage _storage;

  static const _prefix = 'work.';

  /// Newest first. Unreadable ones are left out.
  Future<List<OwnWork>> list() async {
    final works = <OwnWork>[];
    for (final key in await _storage.keys()) {
      if (!key.startsWith(_prefix)) continue;
      final text = await _storage.read(key);
      if (text == null) continue;
      try {
        works.add(OwnWork.fromJson(jsonDecode(text) as Map<String, dynamic>));
      } on Object {
        continue;
      }
    }
    return works..sort((a, b) => b.changed.compareTo(a.changed));
  }

  Future<OwnWork?> load(String id) async {
    final text = await _storage.read('$_prefix$id');
    if (text == null) return null;
    try {
      return OwnWork.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  static const _publishedKey = 'published';

  /// What is on a server, by the id of the work.
  Future<Map<String, Published>> allPublished() async {
    try {
      final text = await _storage.read(_publishedKey);
      return text == null ? {} : _readPublished(jsonDecode(text));
    } on Object {
      return {};
    }
  }

  static Map<String, Published> _readPublished(Object? json) => {
    for (final MapEntry(:key, :value) in (json as Map<String, dynamic>).entries)
      key: Published.fromJson(value as Map<String, dynamic>),
  };

  Future<Published?> published(String id) async => (await allPublished())[id];

  /// Null if it is not there any more.
  Future<void> setPublished(String id, Published? published) async {
    final all = await allPublished();
    published == null ? all.remove(id) : all[id] = published;
    await _writePublished(all);
  }

  Future<void> _writePublished(Map<String, Published> all) =>
      _storage.write(_publishedKey, jsonEncode(all));

  /// Takes over the links of a backup, unless there are newer ones here.
  Future<void> importPublished(Object? json) async {
    if (json == null) return;
    final Map<String, Published> read;
    try {
      read = _readPublished(json);
    } on Object {
      return;
    }
    await _writePublished({...read, ...await allPublished()});
  }

  // One after another, so an older state never overwrites a newer one.
  Future<void> _last = Future.value();

  Future<void> save(OwnWork work) {
    work.changed = DateTime.now();
    final text = jsonEncode(work.toJson());
    final done = _last.then((_) => _storage.write('$_prefix${work.id}', text));
    _last = done.catchError((_) {});
    return done;
  }

  Future<void> delete(String id) async {
    await _last;
    await _storage.remove('$_prefix$id');
  }

  /// Takes over something from somebody else. If there is another one of the
  /// same origin here already, both are kept.
  Future<OwnWork> add(OwnWork work) async {
    final here = await load(work.id);
    final others = await list();
    final ids = {
      for (final w in others)
        for (final d in w.drafts) d.id,
    };
    final isNew = here == null && !work.drafts.any((d) => ids.contains(d.id));
    final added = isNew ? work : work.copy();
    await save(added);
    return added;
  }

  Future<List<Map<String, dynamic>>> export() async => [
    for (final w in await list()) w.toJson(),
  ];

  /// Takes over what is in a backup, unless it is newer here.
  Future<void> import(List<Map<String, dynamic>> works) async {
    for (final json in works) {
      final OwnWork work;
      try {
        work = OwnWork.fromJson(json);
      } on Object {
        continue;
      }
      final here = await load(work.id);
      if (here != null && !work.changed.isAfter(here.changed)) continue;
      await _storage.write('$_prefix${work.id}', jsonEncode(work.toJson()));
    }
  }
}
