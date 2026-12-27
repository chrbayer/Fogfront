/// A standing order that a unit follows over several turns.
///
/// Orders never attack. They end when an enemy comes into the unit's sight.
sealed class Order {
  const Order();

  Map<String, dynamic> toJson();

  static Order fromJson(Map<String, dynamic> j) => switch (j['order']) {
    'sentry' => const Sentry(),
    'digIn' => const DigIn(),
    'explore' => const Explore(),
    'home' => const GoHome(),
    'load' => const Loading(),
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

/// Move to the nearest place that borders unexplored territory.
class Explore extends Order {
  const Explore();
  @override
  Map<String, dynamic> toJson() => {'order': 'explore'};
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
