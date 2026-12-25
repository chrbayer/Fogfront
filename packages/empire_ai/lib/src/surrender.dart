import 'package:empire_core/empire_core.dart';

/// Lets the last computer opponent offer to give up once it can no longer win.
/// Null if there is no reason to. [computers] tells who is a computer for good.
///
/// Call it after the computers have moved. This is a judgement about the whole
/// game and not a decision of the computer player, so it may look at everything.
Applied? surrenderOffer(GameState state, List<bool> computers) {
  if (state.winner != null) return null;
  final alive = [
    for (final (i, p) in state.players.indexed)
      if (p.alive) i,
  ];
  if (alive.length != 2) return null;
  final losers = alive.where((p) => computers[p]).toList();
  if (losers.length != 1) return null;
  final loser = losers.single;
  final winner = alive.firstWhere((p) => p != loser);
  if (state.players[loser].surrender != Surrender.none ||
      !_isHopeless(state, loser, winner)) {
    return null;
  }
  return offerSurrender(state, loser);
}

/// The opponent holds most of the world, has at least five times the cities
/// and four times the forces.
bool _isHopeless(GameState state, int loser, int winner) {
  int cities(int player) =>
      state.cities.values.where((c) => c.owner == player).length;
  // In turns it took to build them.
  double forces(int player) => state
      .unitsOf(player)
      .fold(
        0,
        (sum, u) =>
            sum + state.statsOf(u).buildTime * u.hp / state.statsOf(u).hp,
      );
  final mine = cities(loser), theirs = cities(winner);
  return theirs * 2 > state.cities.length &&
      mine * 5 <= theirs &&
      forces(loser) * 4 <= forces(winner);
}
