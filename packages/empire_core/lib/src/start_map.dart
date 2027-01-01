import 'dart:math';
import 'dart:typed_data';

import 'grid.dart';
import 'ground.dart';
import 'new_game.dart';
import 'rng.dart';
import 'ruleset.dart';
import 'state.dart';

/// A unit at the begin of a game, perhaps with [count] others on board.
class StartUnit {
  const StartUnit(
    this.owner,
    this.type,
    this.pos, {
    this.hp,
    this.cargo,
    this.count = 0,
  });

  final int owner;
  final UnitType type;
  final int pos;

  /// Null if it is not damaged.
  final int? hp;
  final UnitType? cargo;
  final int count;
}

/// The begin of a game that was drawn instead of rolled: the map, and who is
/// where on it.
class StartMap {
  const StartMap({
    required this.width,
    required this.height,
    required this.cells,
    required this.rules,
    required this.sight,
    this.name = '',
    this.names = const {},
    this.quality = const {},
    this.specialties = const {},
    this.resources = const {},
    this.roads = const {},
    this.units = const [],
    this.supply = 0,
    this.capitals = const {},
  });

  /// Throws a [FormatException] if not all of it makes sense, as it may come
  /// from anywhere.
  factory StartMap.fromJson(Map<String, dynamic> j) {
    final width = j['width'] as int, height = j['height'] as int;
    _check(
      width >= minWidth &&
          width <= maxWidth &&
          height >= minHeight &&
          height <= maxHeight,
    );
    final size = width * height;
    int pos(Object? value) => _within(value, 0, size - 1);
    Map<int, T> byField<T>(Object? json, T Function(Object?) read) => {
      for (final [at, value] in (json as List).cast<List<dynamic>>())
        pos(at): read(value),
    };
    final map = StartMap(
      width: width,
      height: height,
      cells: unpack(j['map'] as String, size),
      rules: RuleSet.byId(j['rules'] as String),
      sight: Sight.values.byName(j['sight'] as String),
      name: tidyName(j['name']),
      names: byField(j['names'], tidyName)..removeWhere((_, n) => n.isEmpty),
      quality: byField(
        j['quality'],
        (v) => _within(v, RuleSet.minCity, RuleSet.maxCity),
      ),
      specialties: byField(
        j['specialties'],
        (v) => UnitType.values.byName(v as String),
      ),
      resources: {for (final p in j['resources'] as List) pos(p)},
      roads: {for (final p in j['roads'] as List) pos(p)},
      units: [
        for (final u in (j['units'] as List).cast<Map<String, dynamic>>())
          StartUnit(
            _within(u['owner'], 0, GameState.maxPlayers - 1),
            UnitType.values.byName(u['type'] as String),
            pos(u['at']),
            hp: u['hp'] as int?,
            cargo: switch (u['cargo']) {
              null => null,
              final c => UnitType.values.byName(c as String),
            },
            count: u['cargo'] == null ? 0 : _within(u['count'], 1, maxCargo),
          ),
      ],
      supply: _within(j['supply'], 0, maxSupply),
      capitals: {for (final p in j['capitals'] as List? ?? const []) pos(p)},
    );
    _check(map._isSound);
    return map;
  }

  static const sea = '.', land = '#', freeCity = '*';

  /// Smaller maps leave no room, larger ones are no fun to draw by hand.
  static const minWidth = 12, minHeight = 10, maxWidth = 100, maxHeight = 80;
  static const maxName = 40, maxSupply = 20, maxCargo = 20;

  /// So that a server is not kept busy by a single game. Units on board count
  /// as well. Rolled maps stay far below.
  static const maxCities = 250, maxUnits = 500;

  static const grounds = {
    'f': Ground.forest,
    'h': Ground.hills,
    'r': Ground.river,
    's': Ground.swamp,
    'd': Ground.desert,
    'm': Ground.mountain,
    'p': Ground.peak,
  };

  final int width;
  final int height;

  /// Row by row, one letter per field: [sea], [land] or one of [grounds], and
  /// for cities the number of their owner or [freeCity].
  final List<String> cells;
  final RuleSet rules;
  final Sight sight;
  final String name;

  /// What cities are called; all others get an invented name.
  final Map<int, String> names;

  /// The efficiency of cities that are not ordinary ones.
  final Map<int, int> quality;
  final Map<int, UnitType> specialties;

  /// Where there is oil.
  final Set<int> resources;
  final Set<int> roads;
  final List<StartUnit> units;

  /// What lies in the cities at the begin.
  final int supply;

  /// The capitals that were chosen, one for a player at most. They only matter
  /// in rules with capitals, and there everybody without one is given one.
  final Set<int> capitals;

  static bool isCityLetter(String letter) => '*0123'.contains(letter);

  int get cities => cells.where(isCityLetter).length;

  /// How many take part: at least two.
  int get players => [
    2,
    for (final c in cells)
      if (int.tryParse(c) case final p?) p + 1,
    for (final u in units) u.owner + 1,
  ].reduce(max);

  bool get isTooFull =>
      cities > maxCities || units.fold(0, (n, u) => n + 1 + u.count) > maxUnits;

  /// The same without anything a player has written.
  StartMap get unnamed => StartMap(
    width: width,
    height: height,
    cells: cells,
    rules: rules,
    sight: sight,
    quality: quality,
    specialties: specialties,
    resources: resources,
    roads: roads,
    units: units,
    supply: supply,
    capitals: capitals,
  );

  // ------------------------------------------------------------------- Rules

  /// Whether a unit may begin on a field like this. [inOwnCity] is null
  /// outside of cities.
  static bool canStand(
    RuleSet rules,
    UnitType type, {
    required bool? inOwnCity,
    required bool isCoastal,
    required Terrain terrain,
    required Ground ground,
  }) {
    if (!rules.has(type)) return false;
    final stats = rules[type];
    if (stats.goods) return false;
    if (inOwnCity != null) {
      return inOwnCity &&
          !stats.isBuilding &&
          (stats.domain != Domain.sea || isCoastal) &&
          !stats.deep;
    }
    return stats.domain != Domain.orbit &&
        rules.enterCost(
              type,
              terrain,
              rules.usesGround ? ground : Ground.clear,
            ) !=
            null;
  }

  /// How many of [cargo] fit on a [type].
  static int roomFor(RuleSet rules, UnitType type, UnitType cargo, [int? hp]) {
    if (!rules.has(cargo) || !rules.canCarry(type, cargo)) return 0;
    final stats = rules[type];
    final room =
        rules.capacity(type, hp ?? stats.hp) ~/ max(1, rules[cargo].weight);
    return [room, stats.maxGuests ?? room, maxCargo].reduce(min);
  }

  List<Terrain> get _terrain => List.unmodifiable([
    for (final c in cells) c == sea ? Terrain.sea : Terrain.land,
  ]);

  List<Ground> _groundOf(Grid grid, List<Terrain> terrain) {
    final ground = [for (final c in cells) grounds[c] ?? Ground.clear];
    if (rules.depths) addDepths(grid, terrain, ground);
    return ground;
  }

  /// Whether everything is where it may be.
  bool get _isSound {
    final grid = Grid(width, height);
    final terrain = _terrain, ground = _groundOf(grid, terrain);
    bool isCity(int pos) => isCityLetter(cells[pos]);
    final owners = {for (final c in cells) ?int.tryParse(c)};
    if (owners.length != players) return false;
    if (![...names.keys, ...quality.keys, ...specialties.keys].every(isCity) ||
        !specialties.values.every(rules.buildable.contains) ||
        !resources.every(
          (p) => rules.hasEconomy && !isCity(p) && ground[p] != Ground.deep,
        ) ||
        !roads.every((p) => rules.usesGround && !isCity(p)) ||
        supply > 0 && !rules.hasEconomy) {
      return false;
    }
    final capitalsOf = <String>{};
    if (!capitals.every(
      (p) => isCity(p) && cells[p] != freeCity && capitalsOf.add(cells[p]),
    )) {
      return false;
    }
    final taken = <int>{};
    for (final u in units) {
      final city = isCity(u.pos);
      if (!canStand(
            rules,
            u.type,
            inOwnCity: city ? cells[u.pos] == '${u.owner}' : null,
            isCoastal: grid
                .neighbors(u.pos)
                .any((p) => terrain[p] == Terrain.sea),
            terrain: terrain[u.pos],
            ground: ground[u.pos],
          ) ||
          !city && !taken.add(u.pos)) {
        return false;
      }
      final hp = u.hp;
      if (hp != null && (hp < 1 || hp > rules[u.type].hp)) return false;
      final cargo = u.cargo;
      if (cargo != null && u.count > roomFor(rules, u.type, cargo, hp)) {
        return false;
      }
    }
    return true;
  }

  // ------------------------------------------------------------------ Begin

  /// Puts everything in its place. Only the dice differ with the [seed].
  /// Before it can be played, `putInPlay` has to be called. [onUnit] is told
  /// the id each of the [units] has got, and everybody on board. Only the
  /// cities of the [supplied] players begin with supplies.
  GameState place(
    int seed, {
    int? players,
    bool skipIdle = true,
    List<Efficiency> efficiencies = const [],
    Set<int>? supplied,
    void Function(int index, int id, {required bool isCargo})? onUnit,
  }) {
    final grid = Grid(width, height);
    final terrain = _terrain, ground = _groundOf(grid, terrain);
    final state = GameState(
      rules: rules,
      sight: sight,
      grid: grid,
      terrain: terrain,
      ground: rules.usesGround ? List.unmodifiable(ground) : const [],
      resources: {...resources},
      roads: {...roads},
      cities: {
        for (final (pos, c) in cells.indexed)
          if (isCityLetter(c))
            pos: City(
              pos: pos,
              owner: int.tryParse(c),
              specialty: specialties[pos],
            ),
      },
      units: {},
      players: [
        for (var p = 0; p < (players ?? this.players); p++)
          PlayerState(
            explored: Uint8List(grid.size),
            efficiency: efficiencies.elementAtOrNull(p) ?? const Efficiency(),
          ),
      ],
      rng: Rng(seed),
      skipIdle: skipIdle,
    );
    quality.forEach((pos, value) => state.cities[pos]!.efficiency = value);
    for (final city in state.cities.values) {
      final owner = city.owner;
      if (owner != null && (supplied?.contains(owner) ?? true)) {
        city.supply = supply;
      }
    }
    int add(StartUnit u, UnitType type, {int? hp, int? host}) {
      final stats = rules[type];
      final id =
          state.players[u.owner].nextUnit++ * GameState.maxPlayers + u.owner;
      state.units[id] = Unit(
        id: id,
        owner: u.owner,
        type: type,
        pos: u.pos,
        hp: hp ?? stats.hp,
        movesLeft: rules.speed(type, hp ?? stats.hp),
        fuel: stats.fuel,
        host: host,
      );
      return id;
    }

    for (final (i, u) in units.indexed) {
      final id = add(u, u.type, hp: u.hp);
      onUnit?.call(i, id, isCargo: false);
      for (var n = 0; n < u.count; n++) {
        final guest = add(u, u.cargo!, host: id);
        onUnit?.call(i, guest, isCargo: true);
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
    for (final (i, p) in state.players.indexed) {
      p.roads.addAll(state.roads);
      if (rules.hasCapitals) p.capital = _capitalOf(i, state);
    }
    return state;
  }

  /// The chosen capital of [player], or else their best city, and among equals
  /// the one furthest from everybody else.
  int? _capitalOf(int player, GameState state) {
    final own = [
      for (final c in state.cities.values)
        if (c.owner == player) c,
    ];
    if (own.isEmpty) return null;
    final others = [
      for (final c in state.cities.values)
        if (c.owner != null && c.owner != player) c.pos,
    ];
    int safety(City c) => others.fold(
      width + height,
      (best, o) => min(best, state.grid.distance(c.pos, o)),
    );
    own.sort((a, b) {
      final chosen =
          (capitals.contains(b.pos) ? 1 : 0) -
          (capitals.contains(a.pos) ? 1 : 0);
      if (chosen != 0) return chosen;
      if (a.efficiency != b.efficiency) return b.efficiency - a.efficiency;
      final safe = safety(b) - safety(a);
      return safe != 0 ? safe : a.pos - b.pos;
    });
    return own.first.pos;
  }

  /// A game for everybody on the map.
  GameState begin(
    int seed, {
    bool skipIdle = true,
    List<Efficiency> efficiencies = const [],
  }) {
    final state = place(seed, skipIdle: skipIdle, efficiencies: efficiencies);
    putInPlay(state);
    return state;
  }

  // ---------------------------------------------------------------- Keeping

  Map<String, dynamic> toJson() => {
    'width': width,
    'height': height,
    'map': pack(cells),
    'rules': rules.id,
    'sight': sight.name,
    'name': name,
    'names': [
      for (final e in names.entries) [e.key, e.value],
    ],
    'quality': [
      for (final e in quality.entries) [e.key, e.value],
    ],
    'specialties': [
      for (final e in specialties.entries) [e.key, e.value.name],
    ],
    'resources': [...resources],
    'roads': [...roads],
    'units': [
      for (final u in units)
        {
          'owner': u.owner,
          'type': u.type.name,
          'at': u.pos,
          'hp': ?u.hp,
          if (u.cargo != null) ...{'cargo': u.cargo!.name, 'count': u.count},
        },
    ],
    'supply': supply,
    if (capitals.isNotEmpty) 'capitals': [...capitals],
  };

  /// Cities of players get letters, as digits say how often a field follows.
  static const _written = {'0': 'A', '1': 'B', '2': 'C', '3': 'D'};
  static final _read = {for (final e in _written.entries) e.value: e.key};

  /// All fields as one short text.
  static String pack(List<String> cells) {
    final text = StringBuffer();
    for (var i = 0, end = 0; i < cells.length; i = end) {
      end = i + 1;
      while (end < cells.length && cells[end] == cells[i]) {
        end++;
      }
      if (end - i > 1) text.write(end - i);
      text.write(_written[cells[i]] ?? cells[i]);
    }
    return '$text';
  }

  /// Throws a [FormatException] unless there are exactly [size] fields.
  static List<String> unpack(String text, int size) {
    final cells = <String>[];
    for (final m in RegExp(r'(\d*)(\D)').allMatches(text)) {
      final count = m[1]!.isEmpty ? 1 : int.parse(m[1]!);
      final letter = _read[m[2]!] ?? m[2]!;
      _check(
        count <= size - cells.length &&
            (letter == sea ||
                letter == land ||
                isCityLetter(letter) ||
                grounds.containsKey(letter)),
      );
      cells.addAll(List.filled(count, letter));
    }
    _check(cells.length == size);
    return cells;
  }

  /// A name in one line, which may be empty.
  static String tidyName(Object? value) {
    final text = (value as String)
        .replaceAll(RegExp(r'[\p{C}\p{Z}]+', unicode: true), ' ')
        .trim();
    final runes = text.runes;
    return runes.length <= maxName
        ? text
        : String.fromCharCodes(runes.take(maxName)).trim();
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
