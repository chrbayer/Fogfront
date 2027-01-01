import 'dart:math';

import 'package:empire_core/empire_core.dart' show Grid, Rng;

import 'troops.dart';

class Troop {
  Troop({
    required this.id,
    required this.owner,
    required this.type,
    required this.pos,
    this.health = 100,
    this.done = false,
    this.taken = 0,
    this.host,
  });

  Troop.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      owner = j['owner'] as int,
      type = TroopType.values.byName(j['type'] as String),
      pos = j['pos'] as int,
      health = j['health'] as int,
      done = j['done'] as bool? ?? false,
      taken = j['taken'] as int? ?? 0,
      host = j['host'] as int?;

  final int id, owner;
  final TroopType type;
  int pos;

  /// 1 to 100.
  int health;

  /// Whether it has had its turn.
  bool done;

  /// How much of the place it stands on is taken, out of [Battle.toTake].
  int taken;

  /// The truck it is on.
  int? host;

  /// As it is shown, 1 to 10. Also how much it takes of a city in one turn.
  int get strength => (health + 9) ~/ 10;

  Troop copy() => Troop.fromJson(toJson());

  Map<String, dynamic> toJson() => {
    'id': id,
    'owner': owner,
    'type': type.name,
    'pos': pos,
    'health': health,
    if (done) 'done': true,
    if (taken > 0) 'taken': taken,
    'host': ?host,
  };
}

/// What a troop does once it has arrived.
sealed class Deed {
  const Deed();
}

class Stay extends Deed {
  const Stay();
}

class Attack extends Deed {
  const Attack(this.target);
  final int target;
}

class Take extends Deed {
  const Take();
}

/// Get on the truck, or make one out of two damaged troops, where it arrives.
class Join extends Deed {
  const Join();
}

/// Let the passenger off on a field next to it.
class Unload extends Deed {
  const Unload(this.at);
  final int at;
}

sealed class Command {
  const Command();
}

class Move extends Command {
  const Move(this.troop, this.to, [this.deed = const Stay()]);
  final int troop, to;
  final Deed deed;
}

class Buy extends Command {
  const Buy(this.at, this.type);
  final int at;
  final TroopType type;
}

class EndTurn extends Command {
  const EndTurn();
}

class GiveUp extends Command {
  const GiveUp();
}

/// The range of the damage of an attack, in percent of a healthy troop.
typedef Damage = ({int least, int most});

/// What came of a command, for showing it.
class Report {
  List<int> way = const [];

  /// Somebody hidden was in the way.
  bool isAmbush = false;
  int? target;
  int dealt = 0, suffered = 0;
  bool targetLost = false, attackerLost = false;

  /// The place that changed hands.
  int? taken;
}

/// A battle between two players. Commands change it; those that are not
/// possible are refused and change nothing.
class Battle {
  Battle({
    required this.grid,
    required this.fields,
    required this.owners,
    required this.troops,
    required this.rng,
    required this.fog,
    this.turn = 1,
    this.player = 0,
    this.winner,
    List<int>? funds,
    this.nextId = 0,
  }) : funds = funds ?? [0, 0];

  factory Battle.fromJson(Map<String, dynamic> j) {
    final troops = [
      for (final t in j['troops'] as List)
        Troop.fromJson(t as Map<String, dynamic>),
    ];
    return Battle(
      grid: Grid(j['width'] as int, j['height'] as int),
      fields: [
        for (final f in j['fields'] as List) Field.values.byName(f as String),
      ],
      owners: {
        for (final o in j['owners'] as List)
          (o as List)[0] as int: o[1] as int?,
      },
      troops: {for (final t in troops) t.id: t},
      rng: Rng.fromJson(j['rng'] as List),
      fog: j['fog'] as bool,
      turn: j['turn'] as int,
      player: j['player'] as int,
      winner: j['winner'] as int?,
      funds: (j['funds'] as List).cast<int>().toList(),
      nextId: j['nextId'] as int,
    );
  }

  /// A city is worth this much each turn.
  static const income = 10;
  static const toTake = 20;
  static const mostTroops = 40;

  final Grid grid;
  final List<Field> fields;

  /// Of every place that can be taken; null if nobody has it.
  final Map<int, int?> owners;
  final Map<int, Troop> troops;
  final Rng rng;
  final bool fog;
  final List<int> funds;
  int turn, player, nextId;
  int? winner;

  Map<String, dynamic> toJson() => {
    'width': grid.width,
    'height': grid.height,
    'fields': [for (final f in fields) f.name],
    'owners': [
      for (final MapEntry(:key, :value) in owners.entries) [key, value],
    ],
    'troops': [for (final t in troops.values) t.toJson()],
    'rng': rng.toJson(),
    'fog': fog,
    'turn': turn,
    'player': player,
    'winner': winner,
    'funds': funds,
    'nextId': nextId,
  };

  // ------------------------------------------------------------- Geometry

  /// Steps between two fields; there are no diagonal ones.
  int distance(int a, int b) =>
      (grid.x(a) - grid.x(b)).abs() + (grid.y(a) - grid.y(b)).abs();

  Iterable<int> around(int pos) =>
      grid.neighbors(pos).take(4).where((p) => distance(pos, p) == 1);

  Troop? at(int pos) {
    for (final t in troops.values) {
      if (t.pos == pos && t.host == null) return t;
    }
    return null;
  }

  Troop? passengerOf(Troop truck) =>
      troops.values.where((t) => t.host == truck.id).firstOrNull;

  Iterable<Troop> of(int player) =>
      troops.values.where((t) => t.owner == player);

  int incomeOf(int player) =>
      owners.values.where((o) => o == player).length * income;

  // ---------------------------------------------------------------- Sight

  int sightOf(Troop t) =>
      t.type.sight +
      (!t.type.isOnFoot
          ? 0
          : switch (fields[t.pos]) {
              Field.hills => 1,
              Field.mountain => 2,
              _ => 0,
            });

  /// All fields [player] sees now.
  Set<int> visibleTo(int player) {
    if (!fog) return {for (var p = 0; p < grid.size; p++) p};
    final seen = <int>{};
    void look(int pos, int reach) {
      for (final p in grid.within(pos, reach)) {
        if (distance(pos, p) <= reach) seen.add(p);
      }
    }

    for (final MapEntry(key: pos, value: owner) in owners.entries) {
      if (owner == player) look(pos, 1);
    }
    for (final t in of(player)) {
      if (t.host == null) look(t.pos, sightOf(t));
    }
    return seen;
  }

  /// Whether [player] knows about [t]. Woods hide troops from everybody who is
  /// not next to them.
  bool notices(int player, Troop t, Set<int> visible) {
    if (t.owner == player) return true;
    if (t.host != null) return false;
    if (!fog) return true;
    if (!visible.contains(t.pos)) return false;
    return fields[t.pos] != Field.forest ||
        around(t.pos).any((p) => at(p)?.owner == player);
  }

  List<Troop> foesSeenBy(int player) {
    final visible = visibleTo(player);
    return [
      for (final t in troops.values)
        if (t.owner != player && t.host == null && notices(player, t, visible))
          t,
    ];
  }

  // ------------------------------------------------------------- Movement

  /// Every field [t] can get to, as far as its owner knows, with the field
  /// before it on the way. Others of the same player can be passed, but only
  /// some can be joined.
  Map<int, int> reachOf(Troop t) {
    final foes = {for (final f in foesSeenBy(t.owner)) f.pos};
    final cost = {t.pos: 0}, from = {t.pos: t.pos};
    final open = [t.pos];
    while (open.isNotEmpty) {
      var best = 0;
      for (var i = 1; i < open.length; i++) {
        if (cost[open[i]]! < cost[open[best]]!) best = i;
      }
      final pos = open.removeAt(best);
      for (final next in around(pos)) {
        final step = fields[next].costFor(t.type.gait);
        if (step == null || foes.contains(next)) continue;
        final sum = cost[pos]! + step;
        if (sum > t.type.speed || sum >= (cost[next] ?? 1 << 30)) continue;
        cost[next] = sum;
        from[next] = pos;
        if (!open.contains(next)) open.add(next);
      }
    }
    return from;
  }

  /// The fields from where it stands to [to], both included.
  static List<int> wayTo(int to, Map<int, int> reach) {
    final way = [to];
    while (reach[way.last] != way.last) {
      way.add(reach[way.last]!);
    }
    return way.reversed.toList();
  }

  /// Whether [t] can end its move there. Who is unseen is not considered.
  bool canStopAt(Troop t, int pos) {
    final there = at(pos);
    return there == null || there == t || !_isKnown(t.owner, there);
  }

  bool _isKnown(int player, Troop t) => notices(player, t, visibleTo(player));

  bool canJoinAt(Troop t, int pos) {
    final there = at(pos);
    if (there == null || there == t || there.owner != t.owner) return false;
    if (there.type.carries && t.type.isOnFoot) {
      return passengerOf(there) == null;
    }
    return there.type == t.type &&
        there.strength < 10 &&
        passengerOf(there) == null &&
        passengerOf(t) == null;
  }

  // --------------------------------------------------------------- Attack

  /// Whom [t] can attack from [from].
  List<Troop> targetsOf(Troop t, int from) => [
    if (t.type.fights && (from == t.pos || !t.type.isIndirect))
      for (final foe in foesSeenBy(t.owner))
        if (distance(from, foe.pos) case final d
            when d >= t.type.nearest && d <= t.type.farthest)
          foe,
  ];

  /// Without the luck, which adds up to [_luck] for a healthy attacker.
  int _damage(TroopType type, int health, Troop foe, int foeHealth) {
    final cover = fields[foe.pos].cover * foeHealth;
    return type.weapon.against(foe.type.armor) *
        health *
        (1000 - cover) ~/
        100000;
  }

  static const _luck = 9;

  Damage damageOf(Troop t, Troop foe, {int? health, int? foeHealth}) {
    final h = health ?? t.health, f = foeHealth ?? foe.health;
    final least = _damage(t.type, h, foe, f);
    return (least: min(least, f), most: min(least + _luck * h ~/ 100, f));
  }

  bool strikesBack(Troop foe, int from) =>
      foe.type.fights && !foe.type.isIndirect && distance(foe.pos, from) == 1;

  /// What [foe] may do in return after an attack of [t] from [from].
  Damage returnOf(Troop t, Troop foe, int from) {
    if (!strikesBack(foe, from)) return (least: 0, most: 0);
    final hit = damageOf(t, foe);
    final there = Troop(id: t.id, owner: t.owner, type: t.type, pos: from);
    Damage back(int left) => left <= 0
        ? (least: 0, most: 0)
        : damageOf(foe, there, health: left, foeHealth: t.health);
    return (
      least: back(foe.health - hit.most).least,
      most: back(foe.health - hit.least).most,
    );
  }

  int _roll(Troop t, Troop foe) => min(
    foe.health,
    _damage(t.type, t.health, foe, foe.health) +
        rng.nextInt(_luck * t.health ~/ 100 + 1),
  );

  // ------------------------------------------------------------- Commands

  /// Null if it is not possible.
  Report? apply(Command command) {
    if (winner != null) return null;
    return switch (command) {
      Move() => _move(command),
      Buy() => _buy(command),
      EndTurn() => _endTurn(),
      GiveUp() => _win(1 - player),
    };
  }

  Report _win(int who) {
    winner = who;
    return Report();
  }

  Report? _move(Move m) {
    final t = troops[m.troop];
    if (t == null || t.owner != player || t.done || t.host != null) return null;
    final reach = reachOf(t);
    if (!reach.containsKey(m.to)) return null;
    final deed = m.deed;
    if (deed is Join ? !canJoinAt(t, m.to) : !canStopAt(t, m.to)) return null;
    final Troop? foe;
    switch (deed) {
      case Stay() || Join():
        foe = null;
      case Attack(:final target):
        foe = targetsOf(t, m.to).where((f) => f.pos == target).firstOrNull;
        if (foe == null) return null;
      case Take():
        foe = null;
        if (!canTake(t, m.to)) return null;
      case Unload(:final at):
        foe = null;
        if (!canUnload(t, m.to, at)) return null;
    }

    final report = Report();
    // Somebody unseen may stand in the way.
    final way = wayTo(m.to, reach);
    var end = 0;
    for (var i = 1; i < way.length; i++) {
      final there = at(way[i]);
      if (there != null && there.owner != player) {
        report.isAmbush = true;
        break;
      }
      if (there == null || i == way.length - 1) end = i;
    }
    report.way = way.sublist(0, end + 1);
    if (end > 0) t.taken = 0;
    final other = deed is Join && !report.isAmbush ? at(way[end]) : null;
    t
      ..pos = way[end]
      ..done = true;
    passengerOf(t)?.pos = t.pos;
    if (report.isAmbush) return report;

    switch (deed) {
      case Stay():
        t.taken = 0;
      case Join():
        if (other!.type.carries && t.type.isOnFoot) {
          t.host = other.id;
        } else {
          final sum = (t.strength + other.strength) * 10;
          // What is too much goes back.
          if (sum > 100) funds[player] += t.type.price * (sum - 100) ~/ 100;
          other
            ..health = min(100, sum)
            ..done = true;
          troops.remove(t.id);
        }
      case Attack():
        t.taken = 0;
        _fight(t, foe!, report);
      case Take():
        t.taken += t.strength;
        if (t.taken >= toTake) {
          t.taken = 0;
          final was = owners[t.pos];
          owners[t.pos] = player;
          report.taken = t.pos;
          if (fields[t.pos] == Field.headquarters && was != null) {
            winner = player;
          }
        }
      case Unload(:final at):
        final guest = passengerOf(t)!;
        // Whoever hides there is noticed in time.
        if (this.at(at) != null) {
          report.isAmbush = true;
        } else {
          guest
            ..host = null
            ..pos = at
            ..done = true;
        }
    }
    return report;
  }

  bool canTake(Troop t, int pos) =>
      t.type.isOnFoot && fields[pos].canBeTaken && owners[pos] != t.owner;

  bool canUnload(Troop t, int from, int pos) {
    final guest = passengerOf(t);
    return guest != null &&
        distance(from, pos) == 1 &&
        fields[pos].costFor(guest.type.gait) != null &&
        (pos == t.pos || canStopAt(t, pos));
  }

  void _fight(Troop t, Troop foe, Report report) {
    report
      ..target = foe.pos
      ..dealt = _roll(t, foe);
    foe.health -= report.dealt;
    if (foe.health <= 0) {
      report.targetLost = true;
      _remove(foe);
    } else if (strikesBack(foe, t.pos)) {
      report.suffered = _roll(foe, t);
      t.health -= report.suffered;
      if (t.health <= 0) {
        report.attackerLost = true;
        _remove(t);
      }
    }
    for (final p in const [0, 1]) {
      if (of(p).isEmpty) winner = 1 - p;
    }
  }

  void _remove(Troop t) =>
      troops.removeWhere((id, other) => id == t.id || other.host == t.id);

  bool canBuy(int pos, TroopType type) =>
      fields[pos] == Field.barracks &&
      owners[pos] == player &&
      at(pos) == null &&
      funds[player] >= type.price &&
      of(player).length < mostTroops;

  Report? _buy(Buy b) {
    if (!canBuy(b.at, b.type)) return null;
    funds[player] -= b.type.price;
    final id = nextId++;
    troops[id] = Troop(
      id: id,
      owner: player,
      type: b.type,
      pos: b.at,
      done: true,
    );
    return Report();
  }

  Report _endTurn() {
    for (final t in of(player)) {
      t.done = false;
    }
    player = 1 - player;
    if (player == 0) turn++;
    beginTurn();
    return Report();
  }

  /// Income, then repairs for a tenth of the price per point of strength.
  void beginTurn() {
    funds[player] += incomeOf(player);
    for (final t in of(player)) {
      if (t.host != null || owners[t.pos] != player) continue;
      for (var i = 0; i < 2 && t.health < 100; i++) {
        final cost = t.type.price ~/ 10;
        if (funds[player] < cost) return;
        funds[player] -= cost;
        t.health = min(100, t.health + 10);
      }
    }
  }
}
