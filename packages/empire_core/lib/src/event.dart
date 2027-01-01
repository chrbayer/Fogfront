import 'ruleset.dart';
import 'work.dart';

/// Something a particular player noticed.
///
/// Events are created per player and contain only what that player may know.
sealed class GameEvent {
  const GameEvent();

  Map<String, dynamic> toJson();

  static GameEvent fromJson(Map<String, dynamic> j) {
    UnitType type(String key) => UnitType.values.byName(j[key] as String);
    int number(String key) => j[key] as int;
    int? optional(String key) => j[key] as int?;
    return switch (j['event']) {
      'moved' => UnitMoved(
        number('owner'),
        type('type'),
        optional('from'),
        optional('to'),
        unit: optional('unit'),
      ),
      'combat' => Combat(
        pos: number('pos'),
        attackerOwner: number('attackerOwner'),
        attacker: type('attacker'),
        defenderOwner: number('defenderOwner'),
        defender: type('defender'),
        attackerWon: j['attackerWon'] as bool,
        survivorHp: number('hp'),
        survivorDamage: optional('damage'),
      ),
      'city' => CityAttacked(
        number('city'),
        number('attackerOwner'),
        type('attacker'),
        optional('previousOwner'),
        CityAttackResult.values.byName(j['result'] as String),
      ),
      'shelled' => Shelled(
        pos: number('pos'),
        from: optional('from'),
        shooterOwner: number('shooterOwner'),
        shooter: type('shooter'),
        targetOwner: optional('targetOwner'),
        target: j['target'] == null ? null : type('target'),
        damage: number('damage'),
        hpLeft: number('hp'),
        defensive: j['defensive'] == true,
      ),
      'worked' => WorkDone(
        number('unit'),
        Work.values.byName(j['work'] as String),
        number('pos'),
      ),
      'mine' => MineStruck(
        pos: number('pos'),
        owner: number('owner'),
        type: type('type'),
        hpLeft: number('hp'),
      ),
      'nuke' => NuclearStrike(
        pos: number('pos'),
        owner: number('owner'),
        worked: j['worked'] == true,
        hadCity: j['city'] == true,
        cityOwner: optional('cityOwner'),
        units: number('units'),
      ),
      'supplied' => SupplyUsed(
        relief: number('relief'),
        hurried: number('hurried'),
      ),
      'suppliesLost' => SuppliesLost(number('city'), number('amount')),
      'siege' => SiegeChanged(
        number('city'),
        number('owner'),
        SiegeStage.values.byName(j['stage'] as String),
      ),
      'recovered' => CityRecovered(number('city'), number('efficiency')),
      'built' => UnitBuilt(number('unit'), type('type'), number('city')),
      'lost' => UnitLost(
        number('unit'),
        type('type'),
        number('pos'),
        LossReason.values.byName(j['reason'] as String),
      ),
      'halted' => OrderHalted(
        number('unit'),
        number('pos'),
        HaltReason.values.byName(j['reason'] as String),
      ),
      'gathered' => AreaReady(
        number('area'),
        number('pos'),
        number('count'),
        ships: j['ships'] == true,
      ),
      'sighted' => EnemySighted(number('owner'), type('type'), number('pos')),
      'discovered' => CityDiscovered(number('city'), optional('owner')),
      'turn' => TurnStarted(number('player'), number('turn')),
      'skipped' => TurnsSkipped(number('count')),
      'surrender' => SurrenderOffered(number('player')),
      'eliminated' => PlayerEliminated(number('player')),
      'won' => GameWon(number('player')),
      final other => throw FormatException('Unknown event "$other"'),
    };
  }
}

/// An own engineer has finished a road or something with a mine. Buildings are
/// told as [UnitBuilt].
class WorkDone extends GameEvent {
  const WorkDone(this.unit, this.work, this.pos);
  final int unit;
  final Work work;
  final int pos;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'worked',
    'unit': unit,
    'work': work.name,
    'pos': pos,
  };
}

/// What supplies were good for at the beginning of a turn.
class SupplyUsed extends GameEvent {
  const SupplyUsed({required this.relief, required this.hurried});

  /// Supplies spent because there were too many units.
  final int relief;

  /// Turns that cities saved in building.
  final int hurried;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'supplied',
    'relief': relief,
    'hurried': hurried,
  };
}

/// Supplies were on their way to a city that is no longer there or lost.
class SuppliesLost extends GameEvent {
  const SuppliesLost(this.city, this.amount);
  final int city;
  final int amount;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'suppliesLost',
    'city': city,
    'amount': amount,
  };
}

/// A unit has run into a mine.
class MineStruck extends GameEvent {
  const MineStruck({
    required this.pos,
    required this.owner,
    required this.type,
    required this.hpLeft,
  });
  final int pos;
  final int owner;
  final UnitType type;

  /// 0 if it is destroyed.
  final int hpLeft;

  bool get destroyed => hpLeft <= 0;

  @override
  Map<String, dynamic> toJson() => {
    'event': 'mine',
    'pos': pos,
    'owner': owner,
    'type': type.name,
    'hp': hpLeft,
  };
}

/// A nuclear missile has come down. Everybody notices that.
class NuclearStrike extends GameEvent {
  const NuclearStrike({
    required this.pos,
    required this.owner,
    required this.worked,
    this.hadCity = false,
    this.cityOwner,
    this.units = 0,
  });
  final int pos;
  final int owner;

  /// Whether it went off. Otherwise nothing has happened.
  final bool worked;

  /// Whether a city was wiped out, and whose it was, null for a neutral one.
  final bool hadCity;
  final int? cityOwner;

  /// How many units were destroyed.
  final int units;

  @override
  Map<String, dynamic> toJson() => {
    'event': 'nuke',
    'pos': pos,
    'owner': owner,
    'worked': worked,
    if (hadCity) 'city': true,
    'cityOwner': ?cityOwner,
    'units': units,
  };
}

/// Somebody fired at a field from a distance.
class Shelled extends GameEvent {
  const Shelled({
    required this.pos,
    this.from,
    required this.shooterOwner,
    required this.shooter,
    this.targetOwner,
    this.target,
    required this.damage,
    required this.hpLeft,
    this.defensive = false,
  });
  final int pos;

  /// Null if the player does not see who fired.
  final int? from;
  final int shooterOwner;
  final UnitType shooter;

  /// Null, as [target], if there was nobody or nothing was noticed of them.
  final int? targetOwner;
  final UnitType? target;
  final int damage;
  final int hpLeft;

  /// Whether it was an answer to a move.
  final bool defensive;

  bool get destroyed => target != null && hpLeft <= 0;

  @override
  Map<String, dynamic> toJson() => {
    'event': 'shelled',
    'pos': pos,
    'from': ?from,
    'shooterOwner': shooterOwner,
    'shooter': shooter.name,
    'targetOwner': ?targetOwner,
    'target': ?target?.name,
    'damage': damage,
    'hp': hpLeft,
    if (defensive) 'defensive': true,
  };
}

enum SiegeStage {
  /// Nothing gets into the capital any more.
  begun,

  /// Its walls no longer help, and its troops begin to die.
  starving,

  /// It is supplied again.
  broken,
}

/// The siege of a capital has begun, went on or is over.
class SiegeChanged extends GameEvent {
  const SiegeChanged(this.city, this.owner, this.stage);
  final int city;
  final int owner;
  final SiegeStage stage;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'siege',
    'city': city,
    'owner': owner,
    'stage': stage.name,
  };
}

/// A city of the player has rested long enough to be asked for again.
class CityRecovered extends GameEvent {
  const CityRecovered(this.city, this.efficiency);
  final int city;
  final int efficiency;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'recovered',
    'city': city,
    'efficiency': efficiency,
  };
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
  @override
  Map<String, dynamic> toJson() => {
    'event': 'moved',
    'owner': owner,
    'type': type.name,
    'from': from,
    'to': to,
    'unit': unit,
  };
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
    this.survivorDamage,
  });
  final int pos;
  final int attackerOwner;
  final UnitType attacker;
  final int defenderOwner;
  final UnitType defender;
  final bool attackerWon;
  final int survivorHp;

  /// Hit points the survivor lost in this fight. Null in reports from before
  /// 0.4.1.
  final int? survivorDamage;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'combat',
    'pos': pos,
    'attackerOwner': attackerOwner,
    'attacker': attacker.name,
    'defenderOwner': defenderOwner,
    'defender': defender.name,
    'attackerWon': attackerWon,
    'hp': survivorHp,
    'damage': survivorDamage,
  };
}

enum CityAttackResult {
  repelled,
  captured,
  unitDestroyed,
  productionReset,

  /// Fired from a distance without hitting anything.
  missed,
}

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
  @override
  Map<String, dynamic> toJson() => {
    'event': 'city',
    'city': city,
    'attackerOwner': attackerOwner,
    'attacker': attacker.name,
    'previousOwner': previousOwner,
    'result': result.name,
  };
}

class UnitBuilt extends GameEvent {
  const UnitBuilt(this.unit, this.type, this.city);
  final int unit;
  final UnitType type;
  final int city;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'built',
    'unit': unit,
    'type': type.name,
    'city': city,
  };
}

enum LossReason {
  outOfFuel,
  noLandingSpace,
  lostWithShip,
  shipDamaged,
  lostInCity,
  disbanded,

  /// Wiped out by a nuclear missile.
  nuked,

  /// There was nothing left to eat in a besieged capital.
  starved,
}

/// An own unit was lost other than in direct combat.
class UnitLost extends GameEvent {
  const UnitLost(this.unit, this.type, this.pos, this.reason);
  final int unit;
  final UnitType type;
  final int pos;
  final LossReason reason;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'lost',
    'unit': unit,
    'type': type.name,
    'pos': pos,
    'reason': reason.name,
  };
}

enum HaltReason {
  enemySighted,
  noRoute,
  nothingToExplore,
  lowFuel,
  repaired,
  loaded,
  cityDiscovered,
  escortedLost,
  noRoom,
}

/// The standing order of an own unit ended early.
class OrderHalted extends GameEvent {
  const OrderHalted(this.unit, this.pos, this.reason);
  final int unit;
  final int pos;
  final HaltReason reason;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'halted',
    'unit': unit,
    'pos': pos,
    'reason': reason.name,
  };
}

/// As many units as wanted have gathered in the rally area [area].
class AreaReady extends GameEvent {
  const AreaReady(this.area, this.pos, this.count, {this.ships = false});
  final int area;
  final int pos;
  final int count;

  /// Whether ships were counted, or else troops.
  final bool ships;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'gathered',
    'area': area,
    'pos': pos,
    'count': count,
    if (ships) 'ships': true,
  };
}

class EnemySighted extends GameEvent {
  const EnemySighted(this.owner, this.type, this.pos);
  final int owner;
  final UnitType type;
  final int pos;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'sighted',
    'owner': owner,
    'type': type.name,
    'pos': pos,
  };
}

class CityDiscovered extends GameEvent {
  const CityDiscovered(this.city, this.owner);
  final int city;
  final int? owner;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'discovered',
    'city': city,
    'owner': owner,
  };
}

class TurnStarted extends GameEvent {
  const TurnStarted(this.player, this.turn);
  final int player;
  final int turn;
  @override
  Map<String, dynamic> toJson() => {
    'event': 'turn',
    'player': player,
    'turn': turn,
  };
}

/// The player's last [count] turns were played without them.
class TurnsSkipped extends GameEvent {
  const TurnsSkipped(this.count);
  final int count;
  @override
  Map<String, dynamic> toJson() => {'event': 'skipped', 'count': count};
}

/// The last opponent sees no chance any more and offers to give up.
class SurrenderOffered extends GameEvent {
  const SurrenderOffered(this.player);
  final int player;
  @override
  Map<String, dynamic> toJson() => {'event': 'surrender', 'player': player};
}

class PlayerEliminated extends GameEvent {
  const PlayerEliminated(this.player);
  final int player;
  @override
  Map<String, dynamic> toJson() => {'event': 'eliminated', 'player': player};
}

class GameWon extends GameEvent {
  const GameWon(this.player);
  final int player;
  @override
  Map<String, dynamic> toJson() => {'event': 'won', 'player': player};
}
