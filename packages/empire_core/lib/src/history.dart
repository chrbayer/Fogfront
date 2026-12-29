import 'grid.dart';
import 'record.dart';
import 'ruleset.dart';
import 'state.dart';

/// A unit on the map, without anything that only matters while playing.
typedef Marker = ({int pos, int owner, UnitType type});

/// What one player had at some time.
typedef Tally = ({int cities, int units, int losses});

/// The whole map at the begin of a round, for looking back after the game.
///
/// Tells everything, so it must never reach a player before the game is over.
class Frame {
  const Frame(this.turn, this.owners, this.units, this.tallies);

  /// Units in cities and on ships are counted but not on the map.
  factory Frame.of(GameState s) => Frame(
    s.turn,
    [
      for (final pos in s.allCities)
        s.cities.containsKey(pos) ? s.cities[pos]!.owner : gone,
    ],
    [
      for (final u in s.units.values)
        if (u.flight != null || u.host == null && !s.cities.containsKey(u.pos))
          (pos: u.pos, owner: u.owner, type: u.type),
    ],
    [
      for (final (p, player) in s.players.indexed)
        (
          cities: s.cities.values.where((c) => c.owner == p).length,
          units: s.unitsOf(p).length,
          losses: player.losses,
        ),
    ],
  );

  /// Everything is written as short as possible, as there is one for every
  /// round: a digit per city, and five characters per unit for its position,
  /// owner and type.
  factory Frame.fromJson(Map<String, dynamic> j) {
    final cities = j['c'] as String, units = j['u'] as String;
    return Frame(
      j['t'] as int,
      [for (final c in cities.split('')) _owner(c)],
      [
        for (var i = 0; i < units.length; i += 5)
          (
            pos: int.parse(units.substring(i, i + 3), radix: 36),
            owner: int.parse(units[i + 3]),
            type: UnitType.values[int.parse(units[i + 4], radix: 36)],
          ),
      ],
      [
        for (final n in j['n'] as List)
          switch (n) {
            [final int cities, final int units, final int losses] => (
              cities: cities,
              units: units,
              losses: losses,
            ),
            _ => throw const FormatException('Invalid tally'),
          },
      ],
    );
  }

  /// The owner of a city that was wiped out.
  static const gone = -1;

  static int? _owner(String c) => switch (c) {
    '-' => null,
    'x' => gone,
    _ => int.parse(c),
  };

  final int turn;

  /// By city, in the order of the game. Null means neutral, [gone] that there
  /// is no city any more.
  final List<int?> owners;
  final List<Marker> units;

  /// By player.
  final List<Tally> tallies;

  Map<String, dynamic> toJson() => {
    't': turn,
    'c': [for (final o in owners) o == gone ? 'x' : o ?? '-'].join(),
    'u': [
      for (final u in units)
        '${u.pos.toRadixString(36).padLeft(3, '0')}${u.owner}'
            '${u.type.index.toRadixString(36)}',
    ].join(),
    'n': [
      for (final n in tallies) [n.cities, n.units, n.losses],
    ],
  };
}

/// A finished game from its begin to its end.
class Review {
  const Review({
    required this.grid,
    required this.terrain,
    required this.cities,
    required this.frames,
    this.records = const [],
  });

  /// The present state is always the last frame.
  factory Review.of(GameState s) => Review(
    grid: s.grid,
    terrain: s.terrain,
    cities: s.allCities,
    frames: [...s.history, Frame.of(s)],
    records: [for (final p in s.players) p.record],
  );

  factory Review.fromJson(Map<String, dynamic> j) {
    final review = Review(
      grid: Grid(j['width'] as int, j['height'] as int),
      terrain: [
        for (final c in (j['terrain'] as String).codeUnits)
          c == 0x31 ? Terrain.land : Terrain.sea,
      ],
      cities: (j['cities'] as List).cast<int>().toList(),
      frames: [
        for (final f in j['frames'] as List)
          Frame.fromJson(f as Map<String, dynamic>),
      ],
      records: [
        for (final r in j['records'] as List? ?? const [])
          FightRecord.fromJson(r as Map<String, dynamic>),
      ],
    );
    if (review.frames.isEmpty) throw const FormatException('Empty review');
    return review;
  }

  final Grid grid;
  final List<Terrain> terrain;

  /// Positions, in the order of [Frame.owners].
  final List<int> cities;
  final List<Frame> frames;

  /// Fights by player. Empty if the server is older than 0.41.0.
  final List<FightRecord> records;

  Map<String, dynamic> toJson() => {
    'width': grid.width,
    'height': grid.height,
    'terrain': [for (final t in terrain) t == Terrain.land ? '1' : '0'].join(),
    'cities': cities,
    'frames': [for (final f in frames) f.toJson()],
    'records': [for (final r in records) r.toJson()],
  };
}
