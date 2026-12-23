/// A standing order that a unit follows over several turns.
///
/// Orders never attack. They end when an enemy comes into the unit's sight.
sealed class Order {
  const Order();

  Map<String, dynamic> toJson();

  static Order fromJson(Map<String, dynamic> j) => switch (j['order']) {
    'sentry' => const Sentry(),
    'explore' => const Explore(),
    'goTo' => GoTo(j['target'] as int),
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

/// Move to the nearest place that borders unexplored territory.
class Explore extends Order {
  const Explore();
  @override
  Map<String, dynamic> toJson() => {'order': 'explore'};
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
