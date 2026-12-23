import 'ruleset.dart';

/// Something a particular player noticed.
///
/// Events are created per player and contain only what that player may know.
sealed class GameEvent {
  const GameEvent();
}

/// A unit moved. [from] or [to] is null if the player cannot see that field.
/// [unit] is only set for own units.
class UnitMoved extends GameEvent {
  const UnitMoved(this.owner, this.type, this.from, this.to, {this.unit});
  final int owner;
  final UnitType type;
  final int? from;
  final int? to;
  final int? unit;
}

class Combat extends GameEvent {
  const Combat({
    required this.pos,
    required this.attackerOwner,
    required this.attacker,
    required this.defenderOwner,
    required this.defender,
    required this.attackerWon,
    required this.survivorHp,
  });
  final int pos;
  final int attackerOwner;
  final UnitType attacker;
  final int defenderOwner;
  final UnitType defender;
  final bool attackerWon;
  final int survivorHp;
}

enum CityAttackResult { repelled, captured, unitDestroyed, productionReset }

class CityAttacked extends GameEvent {
  const CityAttacked(
    this.city,
    this.attackerOwner,
    this.attacker,
    this.previousOwner,
    this.result,
  );
  final int city;
  final int attackerOwner;
  final UnitType attacker;

  /// Null for a neutral city.
  final int? previousOwner;
  final CityAttackResult result;
}

class UnitBuilt extends GameEvent {
  const UnitBuilt(this.unit, this.type, this.city);
  final int unit;
  final UnitType type;
  final int city;
}

enum LossReason {
  outOfFuel,
  noLandingSpace,
  lostWithShip,
  lostInCity,
  disbanded,
}

/// An own unit was lost other than in direct combat.
class UnitLost extends GameEvent {
  const UnitLost(this.unit, this.type, this.pos, this.reason);
  final int unit;
  final UnitType type;
  final int pos;
  final LossReason reason;
}

enum HaltReason { enemySighted, noRoute, nothingToExplore, lowFuel }

/// The standing order of an own unit ended early.
class OrderHalted extends GameEvent {
  const OrderHalted(this.unit, this.pos, this.reason);
  final int unit;
  final int pos;
  final HaltReason reason;
}

class EnemySighted extends GameEvent {
  const EnemySighted(this.owner, this.type, this.pos);
  final int owner;
  final UnitType type;
  final int pos;
}

class CityDiscovered extends GameEvent {
  const CityDiscovered(this.city, this.owner);
  final int city;
  final int? owner;
}

class TurnStarted extends GameEvent {
  const TurnStarted(this.player, this.turn);
  final int player;
  final int turn;
}

class PlayerEliminated extends GameEvent {
  const PlayerEliminated(this.player);
  final int player;
}

class GameWon extends GameEvent {
  const GameWon(this.player);
  final int player;
}
