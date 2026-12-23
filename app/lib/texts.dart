import 'package:empire_core/empire_core.dart';

import 'l10n/app_localizations.dart';

extension GameTexts on AppLocalizations {
  String unitName(UnitType type) => switch (type) {
    UnitType.army => army,
    UnitType.fighter => fighter,
    UnitType.destroyer => destroyer,
    UnitType.submarine => submarine,
    UnitType.transport => transport,
    UnitType.cruiser => cruiser,
    UnitType.carrier => carrier,
    UnitType.battleship => battleship,
  };

  String orderName(Order order) => switch (order) {
    Sentry() => orderSentry,
    Explore() => orderExplore,
    GoTo() => orderGoTo,
    Patrol() => orderPatrol,
  };

  String violation(Violation reason) => switch (reason) {
    Violation.noMovesLeft => errNoMoves,
    Violation.impassable => errImpassable,
    Violation.occupied => errOccupied,
    Violation.cannotAttack => errCannotAttack,
    _ => errOther,
  };

  /// A line for the report, or null if the event is not worth one.
  String? describe(GameEvent event, int viewer, List<String> names) {
    switch (event) {
      case UnitMoved() || TurnStarted() || GameWon():
        return null;
      case Combat():
        final a = unitName(event.attacker), b = unitName(event.defender);
        if (event.attackerOwner == viewer) {
          final enemy = names[event.defenderOwner];
          return event.attackerWon
              ? evAttackWon(a, b, enemy)
              : evAttackLost(a, b, enemy);
        }
        if (event.defenderOwner == viewer) {
          final enemy = names[event.attackerOwner];
          return event.attackerWon
              ? evDefenseLost(b, a, enemy)
              : evDefenseWon(b, a, enemy);
        }
        return evBattleSeen(
          names[event.attackerOwner],
          names[event.defenderOwner],
        );
      case CityAttacked(:final result):
        final mine = event.attackerOwner == viewer;
        final attacker = names[event.attackerOwner];
        if (!mine && event.previousOwner != viewer) return evCitySeen(attacker);
        return switch (result) {
          CityAttackResult.captured =>
            mine ? evCityCaptured : evCityLost(attacker),
          CityAttackResult.repelled =>
            mine ? evCityRepelled : evCityHeld(attacker),
          CityAttackResult.unitDestroyed => evRaidUnit,
          CityAttackResult.productionReset => evRaidProduction,
        };
      case UnitBuilt(:final type):
        return evBuilt(unitName(type));
      case UnitLost(:final type, :final reason):
        final unit = unitName(type);
        return switch (reason) {
          LossReason.outOfFuel => evLostFuel(unit),
          LossReason.noLandingSpace => evLostSpace(unit),
          LossReason.lostWithShip => evLostShip(unit),
          LossReason.lostInCity => evLostCity(unit),
          LossReason.disbanded => null,
        };
      case OrderHalted(:final reason):
        // The unit may be gone by now, so the text stays general.
        return switch (reason) {
          HaltReason.enemySighted => evHaltEnemy(unit),
          HaltReason.noRoute => evHaltRoute(unit),
          HaltReason.nothingToExplore => evHaltExplored(unit),
          HaltReason.lowFuel => evHaltFuel(unit),
        };
      case EnemySighted(:final type, :final owner):
        return evSighted(unitName(type), names[owner]);
      case CityDiscovered():
        return evDiscovered;
      case TurnsSkipped(:final count):
        return evSkipped(count);
      case PlayerEliminated(:final player):
        return evEliminated(names[player]);
    }
  }
}

/// Where an event took place, if anywhere.
int? positionOf(GameEvent event) => switch (event) {
  UnitMoved(:final from, :final to) => to ?? from,
  Combat(:final pos) => pos,
  CityAttacked(:final city) => city,
  UnitBuilt(:final city) => city,
  UnitLost(:final pos) => pos,
  OrderHalted(:final pos) => pos,
  EnemySighted(:final pos) => pos,
  CityDiscovered(:final city) => city,
  TurnStarted() || TurnsSkipped() || PlayerEliminated() || GameWon() => null,
};
