import 'grid.dart';
import 'route.dart';
import 'ruleset.dart';
import 'state.dart';

/// Everything one player is allowed to know.
///
/// Contains copies only, so changing it never affects the game.
class PlayerView {
  PlayerView._({
    required this.player,
    required this.rules,
    required this.grid,
    required this.turn,
    required this.currentPlayer,
    required this.winner,
    required this.alive,
    required this.terrain,
    required this.visible,
    required this.units,
    required this.ownCities,
    required this.knownCities,
    required this.sightings,
    required this.contacts,
  });

  final int player;
  final RuleSet rules;
  final Grid grid;
  final int turn;
  final int currentPlayer;
  final int? winner;

  /// For each player whether they are still in the game.
  final List<bool> alive;

  /// Null for unexplored fields.
  final List<Terrain?> terrain;

  /// Fields in sight right now.
  final Set<int> visible;

  /// Own units by id.
  final Map<int, Unit> units;

  /// Own cities by position.
  final Map<int, City> ownCities;

  /// All discovered cities with their last known owner; null means neutral.
  final Map<int, int?> knownCities;

  /// Last known enemy units by position. Outdated unless the field is visible.
  final Map<int, Sighting> sightings;

  /// Fields where an enemy is in sight right now.
  final Set<int> contacts;

  late final RoutePlanner routes = RoutePlanner(
    rules: rules,
    grid: grid,
    player: player,
    terrainAt: (pos) => terrain[pos],
    knownCities: knownCities,
    contacts: contacts,
    units: units.values.toList(),
  );

  bool isCoastal(int pos) =>
      grid.neighbors(pos).any((n) => terrain[n] == Terrain.sea);

  bool get isMyTurn => winner == null && currentPlayer == player;
}

PlayerView viewFor(GameState state, int player) {
  final me = state.players[player];
  final vision = state.visionOf(player);
  return PlayerView._(
    player: player,
    rules: state.rules,
    grid: state.grid,
    turn: state.turn,
    currentPlayer: state.currentPlayer,
    winner: state.winner,
    alive: [for (final p in state.players) p.alive],
    terrain: [
      for (var i = 0; i < state.grid.size; i++)
        me.explored[i] == 1 ? state.terrain[i] : null,
    ],
    visible: {
      for (var i = 0; i < vision.length; i++)
        if (vision[i] != 0) i,
    },
    units: {for (final u in state.unitsOf(player)) u.id: u.clone()},
    ownCities: {
      for (final c in state.cities.values)
        if (c.owner == player) c.pos: c.clone(),
    },
    knownCities: {...me.knownCities},
    sightings: {...me.sightings},
    contacts: state.contactsOf(player),
  );
}
