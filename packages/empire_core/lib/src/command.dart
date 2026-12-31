import 'area.dart';
import 'order.dart';
import 'ruleset.dart';

/// Something a player wants to do. The only way to change a game.
sealed class Command {
  const Command();

  Map<String, dynamic> toJson();

  static Command fromJson(Map<String, dynamic> j) => switch (j['cmd']) {
    'move' => MoveUnit(j['unit'] as int, j['to'] as int),
    'order' => SetOrder(j['unit'] as int, switch (j['order']) {
      null => null,
      final o => Order.fromJson(o as Map<String, dynamic>),
    }),
    'board' => Board(j['unit'] as int, j['host'] as int),
    'unload' => Unload(j['unit'] as int),
    'depth' => ChangeDepth(
      j['unit'] as int,
      UnitType.values.byName(j['to'] as String),
    ),
    'launch' => Launch(j['unit'] as int),
    'reenter' => Reenter(j['unit'] as int),
    'detonate' => Detonate(j['unit'] as int, j['at'] as int),
    'raze' => RazeRoad(j['unit'] as int),
    'fire' => Fire(j['unit'] as int, j['at'] as int),
    'disband' => Disband(j['unit'] as int),
    'settle' => BuildAirbase(j['unit'] as int),
    'produce' => SetProduction(j['city'] as int, switch (j['type']) {
      null => null,
      final t => _unitType(t as String),
    }),
    'rally' => SetRallyPoint(j['city'] as int, j['to'] as int?),
    'keep' => KeepUnits(j['city'] as int, j['on'] as bool),
    'area' => SetArea(
      id: j['id'] as int?,
      center: j['center'] as int,
      radius: j['radius'] as int,
      calls: j['calls'] as int?,
      only: RallyArea.domainOf(j),
    ),
    'removeArea' => RemoveArea(j['id'] as int),
    'airRoute' => SetAirRoute(j['city'] as int, j['to'] as int?),
    'supply' => SetSupply(
      j['city'] as int,
      saves: j['saves'] == true,
      to: j['to'] as int?,
    ),
    'oilTo' => SetOilRoute(j['unit'] as int, j['to'] as int?),
    'autoCargo' => SetAutoCargo(j['on'] as bool),
    'runOrders' => const RunOrders(),
    'endTurn' => EndTurn(untilEvent: j['untilEvent'] == true),
    'surrender' => AnswerSurrender(j['accept'] as bool),
    'resign' => const Resign(),
    final other => throw FormatException('Unknown command "$other"'),
  };

  static UnitType _unitType(String name) =>
      UnitType.values.asNameMap()[name] ??
      (throw FormatException('Unknown unit type "$name"'));
}

/// Move one step to a neighbouring field, attack it, or board a ship there.
class MoveUnit extends Command {
  const MoveUnit(this.unit, this.to);
  final int unit;
  final int to;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'move', 'unit': unit, 'to': to};
}

/// Give a standing order and carry it out as far as possible this turn.
class SetOrder extends Command {
  const SetOrder(this.unit, this.order);
  final int unit;
  final Order? order;
  @override
  Map<String, dynamic> toJson() => {
    'cmd': 'order',
    'unit': unit,
    'order': order?.toJson(),
  };
}

/// Load a unit onto a ship on the same field, usually in a city.
class Board extends Command {
  const Board(this.unit, this.host);
  final int unit;
  final int host;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'board', 'unit': unit, 'host': host};
}

/// Put a carried unit ashore in the city its ship is in.
class Unload extends Command {
  const Unload(this.unit);
  final int unit;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'unload', 'unit': unit};
}

/// Remove an own unit, including everything it carries.
class Disband extends Command {
  const Disband(this.unit);
  final int unit;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'disband', 'unit': unit};
}

/// Turn troops into an air base on the spot. Takes their whole turn.
class BuildAirbase extends Command {
  const BuildAirbase(this.unit);
  final int unit;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'settle', 'unit': unit};
}

/// Destroy the road a unit stands on.
class RazeRoad extends Command {
  const RazeRoad(this.unit);
  final int unit;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'raze', 'unit': unit};
}

/// Let a submarine dive or rise by one level, or the crew of a tank go on as
/// an army.
class ChangeDepth extends Command {
  const ChangeDepth(this.unit, this.to);
  final int unit;
  final UnitType to;
  @override
  Map<String, dynamic> toJson() => {
    'cmd': 'depth',
    'unit': unit,
    'to': to.name,
  };
}

/// Bring a satellite or missile into orbit from a city or an air base.
class Launch extends Command {
  const Launch(this.unit);
  final int unit;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'launch', 'unit': unit};
}

/// Bring a missile down from orbit. It can strike in the next turn.
class Reenter extends Command {
  const Reenter(this.unit);
  final int unit;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'reenter', 'unit': unit};
}

/// Let a missile strike a field within its reach.
class Detonate extends Command {
  const Detonate(this.unit, this.at);
  final int unit;
  final int at;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'detonate', 'unit': unit, 'at': at};
}

/// Shell a field from a distance. Takes the whole turn of the unit.
class Fire extends Command {
  const Fire(this.unit, this.at);
  final int unit;
  final int at;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'fire', 'unit': unit, 'at': at};
}

/// Choose what a city builds. Changing the type discards all progress.
class SetProduction extends Command {
  const SetProduction(this.city, this.type);
  final int city;
  final UnitType? type;
  @override
  Map<String, dynamic> toJson() => {
    'cmd': 'produce',
    'city': city,
    'type': type?.name,
  };
}

/// Send every new unit of a city to [to].
class SetRallyPoint extends Command {
  const SetRallyPoint(this.city, this.to);
  final int city;
  final int? to;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'rally', 'city': city, 'to': to};
}

/// Whether new units of a city stay there although there are rally areas.
/// Takes the place of a rally point.
class KeepUnits extends Command {
  const KeepUnits(this.city, this.on);
  final int city;
  final bool on;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'keep', 'city': city, 'on': on};
}

/// Mark a new rally area, or change the one called [id].
class SetArea extends Command {
  const SetArea({
    this.id,
    required this.center,
    required this.radius,
    this.calls,
    this.only,
  });
  final int? id;
  final int center;
  final int radius;

  /// How many units have to be there for the player to be told.
  final int? calls;

  /// Either land or sea if only troops or only ships are to gather there.
  final Domain? only;
  @override
  Map<String, dynamic> toJson() => {
    'cmd': 'area',
    'id': ?id,
    'center': center,
    'radius': radius,
    'calls': ?calls,
    'only': ?only?.name,
  };
}

class RemoveArea extends Command {
  const RemoveArea(this.id);
  final int id;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'removeArea', 'id': id};
}

/// Send fighters built in a city or landing there on to the own city [to].
class SetAirRoute extends Command {
  const SetAirRoute(this.city, this.to);
  final int city;
  final int? to;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'airRoute', 'city': city, 'to': to};
}

/// What a city does with its supplies: build faster, save them for when there
/// are too many units, or send them to the own city [to].
class SetSupply extends Command {
  const SetSupply(this.city, {this.saves = false, this.to});
  final int city;
  final bool saves;
  final int? to;
  @override
  Map<String, dynamic> toJson() => {
    'cmd': 'supply',
    'city': city,
    if (saves) 'saves': true,
    'to': ?to,
  };
}

/// Send the supplies of an oil field to the own city [to], or to the nearest.
class SetOilRoute extends Command {
  const SetOilRoute(this.unit, this.to);
  final int unit;
  final int? to;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'oilTo', 'unit': unit, 'to': to};
}

/// Whether transports load and unload by themselves in own cities.
class SetAutoCargo extends Command {
  const SetAutoCargo(this.on);
  final bool on;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'autoCargo', 'on': on};
}

/// Carry out all standing orders now. [EndTurn] does this as well.
class RunOrders extends Command {
  const RunOrders();
  @override
  Map<String, dynamic> toJson() => {'cmd': 'runOrders'};
}

class EndTurn extends Command {
  const EndTurn({this.untilEvent = false});

  /// Also play the following turns with standing orders only, until something
  /// happens or a unit or city needs an order.
  final bool untilEvent;
  @override
  Map<String, dynamic> toJson() => {
    'cmd': 'endTurn',
    if (untilEvent) 'untilEvent': true,
  };
}

/// Accept or refuse the surrender offered by the last opponent.
class AnswerSurrender extends Command {
  const AnswerSurrender(this.accept);
  final bool accept;
  @override
  Map<String, dynamic> toJson() => {'cmd': 'surrender', 'accept': accept};
}

/// Give up. The only command allowed outside the own turn.
class Resign extends Command {
  const Resign();
  @override
  Map<String, dynamic> toJson() => {'cmd': 'resign'};
}

/// Why a command was rejected.
enum Violation {
  gameOver,
  notYourTurn,
  unknownUnit,
  unknownCity,
  noMovesLeft,
  notAdjacent,
  impassable,
  occupied,
  cannotAttack,
  cannotBoard,
  notInCity,
  notCoastal,
  invalidTarget,
  outOfRange,

  /// The land is no good for it.
  wrongGround,

  /// Only possible outside of cities and ships.
  notInTheOpen,

  /// Has to leave its trench first.
  dugIn,

  /// Has to be launched into orbit first.
  notLaunched,
}
