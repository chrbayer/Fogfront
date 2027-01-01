import 'dart:math' show min;

import 'grid.dart';
import 'ruleset.dart';

/// The fields around a capital, in rules with sieges. Whoever holds them
/// decides whether it is still supplied.
class SiegeRing {
  /// [isPlace] tells where troops can stand, [hasBesieger] where enemies of the
  /// owner do, and [hasRelief] where troops or ships of the owner are.
  factory SiegeRing(
    Grid grid,
    int capital, {
    required bool Function(int pos) isPlace,
    required bool Function(int pos) hasBesieger,
    required bool Function(int pos) hasRelief,
  }) {
    final around = [...grid.neighbors(capital)];
    final places = {...around.where(isPlace)};
    final own = {...around.where(hasRelief)};
    final besiegers = {...places.where(hasBesieger)};
    return SiegeRing._(
      places: places,
      besiegers: besiegers,
      relief: own.difference(places),
      open: {
        for (final p in places)
          if (own.contains(p) ||
              !besiegers.contains(p) &&
                  !grid.neighbors(p).any(besiegers.contains))
            p,
      },
    );
  }

  const SiegeRing._({
    required this.places,
    required this.besiegers,
    required this.relief,
    required this.open,
  });

  /// Land next to the capital.
  final Set<int> places;

  /// Those of them that enemies stand on. Each also blocks the ones beside it.
  final Set<int> besiegers;

  /// Water with a ship of the owner, which brings supplies.
  final Set<int> relief;

  /// Land that nobody blocks. Troops of the owner keep their own field open.
  final Set<int> open;

  /// How many besiegers it takes at least.
  int get needed => min(RuleSet.besiegers, places.length);

  /// How many more it takes, even if nothing is [open].
  int get missing => needed > besiegers.length ? needed - besiegers.length : 0;

  /// A capital without any land around it cannot be besieged.
  bool get isPossible => places.isNotEmpty;

  /// Whether nothing gets in on land.
  bool get isClosedOnLand => isPossible && open.isEmpty && missing == 0;
  bool get isClosed => isClosedOnLand && relief.isEmpty;
}
