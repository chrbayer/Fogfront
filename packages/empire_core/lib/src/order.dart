import 'work.dart';

/// A standing order that a unit follows over several turns.
///
/// Orders never attack. They end when an enemy comes into the unit's sight.
sealed class Order {
  const Order();

  Map<String, dynamic> toJson();

  static Order fromJson(Map<String, dynamic> j) => switch (j['order']) {
    'sentry' => const Sentry(),
    'digIn' => const DigIn(),
    'work' => Construct(Work.values.byName(j['work'] as String)),
    'roadTo' => RoadTo(j['target'] as int),
    'explore' => Explore(j['target'] as int?, j['via'] as int?),
    'home' => const GoHome(),
    'load' => const Loading(),
    'gather' => Gather(j['spot'] as int?),
    'goTo' => GoTo(j['target'] as int),
    'escort' => Escort(j['ship'] as int),
    'patrol' => Patrol(j['target'] as int, j['back'] as int),
    final other => throw FormatException('Unknown order "$other"'),
  };
}

/// Stay until an enemy comes into sight.
class Sentry extends Order {
  const Sentry();
  @override
  Map<String, dynamic> toJson() => {'order': 'sentry'};
}

/// Stay in a trench, whoever comes. Digging takes the rest of the turn, and
/// so does leaving.
class DigIn extends Order {
  const DigIn();
  @override
  Map<String, dynamic> toJson() => {'order': 'digIn'};
}

/// Stay and work on this field. Takes several whole turns.
class Construct extends Order {
  const Construct(this.work);
  final Work work;
  @override
  Map<String, dynamic> toJson() => {'order': 'work', 'work': work.name};
}

/// Build a road on every field from here to [target].
class RoadTo extends Order {
  const RoadTo(this.target);
  final int target;
  @override
  Map<String, dynamic> toJson() => {'order': 'roadTo', 'target': target};
}

/// Move to the nearest place that borders unexplored territory. Aircraft fly
/// home for fuel in between.
class Explore extends Order {
  const Explore([this.target, this.via]);

  /// Where the unit is heading, so that others go elsewhere. The engine keeps
  /// it up to date; null if it has not decided yet.
  final int? target;

  /// The base an aircraft moves to first, null if it needs no other one.
  final int? via;
  @override
  Map<String, dynamic> toJson() => {
    'order': 'explore',
    'target': ?target,
    'via': ?via,
  };
}

/// Move to the nearest own city, aircraft also to a carrier with room.
class GoHome extends Order {
  const GoHome();
  @override
  Map<String, dynamic> toJson() => {'order': 'home'};
}

/// Stay and take aboard idle units on the same field or next to it until the
/// ship is full.
class Loading extends Order {
  const Loading();
  @override
  Map<String, dynamic> toJson() => {'order': 'load'};
}

/// Follow another own ship and stay next to it.
class Escort extends Order {
  const Escort(this.ship);

  /// Id of the ship to follow.
  final int ship;
  @override
  Map<String, dynamic> toJson() => {'order': 'escort', 'ship': ship};
}

/// Move to a free field of the nearest rally area and wait there.
class Gather extends Order {
  const Gather([this.spot]);

  /// The field the unit is heading for, so that others go elsewhere. The
  /// engine keeps it up to date; null if it has not decided yet.
  final int? spot;
  @override
  Map<String, dynamic> toJson() => {'order': 'gather', 'spot': ?spot};
}

class GoTo extends Order {
  const GoTo(this.target);
  final int target;
  @override
  Map<String, dynamic> toJson() => {'order': 'goTo', 'target': target};
}

/// Move to [target], then to [back], and so on.
class Patrol extends Order {
  const Patrol(this.target, this.back);
  final int target;
  final int back;
  @override
  Map<String, dynamic> toJson() => {
    'order': 'patrol',
    'target': target,
    'back': back,
  };
}
