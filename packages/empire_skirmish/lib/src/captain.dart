import 'package:empire_core/empire_core.dart' show Rng;

import 'battle.dart';
import 'troops.dart';

/// Leads the troops of the computer. Knows no more than its side sees.
class Captain {
  Captain(this.battle, {this.isStrong = true, int seed = 1}) : _rng = Rng(seed);

  final Battle battle;
  final bool isStrong;
  final Rng _rng;

  /// The next command, or the end of the turn.
  Command next() {
    final me = battle.player;
    final foes = battle.foesSeenBy(me);
    _prepare(me, foes);
    Move? best;
    var most = double.negativeInfinity;
    for (final t in battle.of(me)) {
      if (t.done || t.host != null) continue;
      final (move, score) = _bestOf(t, foes);
      // Guns first, then whoever gains most.
      final rank = score + (t.type.isIndirect ? 25 : 0);
      if (rank > most) (best, most) = (move, rank);
    }
    return best ?? _shop(me, foes) ?? const EndTurn();
  }

  final _threat = <int, double Function(Troop t)>{};
  late Map<Gait, Map<int, int>> _toFoe, _toPlace;
  Set<int> _claimed = const {};

  void _prepare(int me, List<Troop> foes) {
    final home = [
      for (final MapEntry(key: pos, value: owner) in battle.owners.entries)
        if (owner == 1 - me && battle.fields[pos] == Field.headquarters) pos,
    ];
    // Places somebody is already busy with.
    _claimed = {
      for (final t in battle.of(me))
        if (t.done && t.type.isOnFoot && battle.canTake(t, t.pos)) t.pos,
    };
    final places = [
      for (final MapEntry(key: pos, value: owner) in battle.owners.entries)
        if (owner != me && !_claimed.contains(pos)) pos,
    ];
    _toFoe = {
      for (final g in Gait.values)
        g: _distances([...foes.map((f) => f.pos), ...home], g),
    };
    _toPlace = {for (final g in Gait.values) g: _distances(places, g)};

    // Who could hit which field next turn.
    _threat.clear();
    final hits = <int, List<Troop>>{};
    for (final f in foes) {
      if (!f.type.fights) continue;
      final fields = <int>{};
      if (f.type.isIndirect) {
        fields.addAll([
          for (var p = 0; p < battle.grid.size; p++)
            if (battle.distance(p, f.pos) case final d
                when d >= f.type.nearest && d <= f.type.farthest)
              p,
        ]);
      } else {
        for (final p in battle.reachOf(f).keys) {
          fields.addAll(battle.around(p));
        }
      }
      for (final p in fields) {
        (hits[p] ??= []).add(f);
      }
    }
    for (final MapEntry(key: pos, value: who) in hits.entries) {
      _threat[pos] = (t) {
        final there = Troop(
          id: -1,
          owner: me,
          type: t.type,
          pos: pos,
          health: t.health,
        );
        var sum = 0.0;
        for (final f in who) {
          sum += battle.damageOf(f, there).least;
        }
        return sum.clamp(0, t.health.toDouble());
      };
    }
  }

  /// Movement from everywhere to the closest of [goals].
  Map<int, int> _distances(List<int> goals, Gait gait) {
    final cost = {for (final g in goals) g: 0};
    var edge = goals;
    while (edge.isNotEmpty) {
      final next = <int>{};
      for (final pos in edge) {
        final step = battle.fields[pos].costFor(gait) ?? 1;
        for (final n in battle.around(pos)) {
          if (battle.fields[n].costFor(gait) == null) continue;
          final sum = cost[pos]! + step;
          if (sum < (cost[n] ?? 1 << 30)) {
            cost[n] = sum;
            next.add(n);
          }
        }
      }
      edge = next.toList();
    }
    return cost;
  }

  (Move, double) _bestOf(Troop t, List<Troop> foes) {
    final type = t.type, price = type.price.toDouble();
    final reach = battle.reachOf(t);
    Move best = Move(t.id, t.pos);
    var most = double.negativeInfinity;
    void offer(Move m, double score) {
      // The weak one overlooks things.
      final s = isStrong ? score : score + _rng.nextInt(30);
      if (s > most) (best, most) = (m, s);
    }

    final wantsRest = t.health <= 40;
    for (final pos in reach.keys) {
      if (!battle.canStopAt(t, pos)) {
        if (battle.canJoinAt(t, pos) && !battle.at(pos)!.type.carries) {
          final other = battle.at(pos)!;
          if (t.strength + other.strength <= 11) {
            offer(Move(t.id, pos, const Join()), price * 0.12);
          }
        }
        continue;
      }
      final field = battle.fields[pos];
      var worth = 0.0;
      final danger = (_threat[pos]?.call(t) ?? 0) / 100 * price;
      worth -= danger * (isStrong ? (type.isIndirect ? 0.9 : 0.45) : 0.1);
      worth += field.cover * 0.6;
      // Others need the barracks.
      if (field == Field.barracks && battle.owners[pos] == t.owner) worth -= 6;
      if (battle.owners[pos] == t.owner && t.health <= 80) {
        worth += price * (wantsRest ? 0.35 : 0.1);
      }
      if (!wantsRest) {
        final way = type.isOnFoot
            ? [
                _toPlace[type.gait]![pos],
                _toFoe[type.gait]![pos]?.let((d) => d + 6),
              ].nonNulls.fold(99, (a, b) => a < b ? a : b)
            : _toFoe[type.gait]![pos] ?? 99;
        // Guns wait where they just reach.
        final ideal = type.isIndirect ? type.farthest - 1 : 0;
        worth -= (way - ideal).abs() * 1.6;
      }

      if (battle.canTake(t, pos)) {
        final value = switch (field) {
          Field.headquarters => 400.0,
          Field.barracks => 90.0,
          _ => battle.owners[pos] == null ? 45.0 : 60.0,
        };
        final had = pos == t.pos ? t.taken : 0;
        final share = (had + t.strength) / Battle.toTake;
        offer(
          Move(t.id, pos, const Take()),
          worth + value * (share >= 1 ? 1.3 : share),
        );
      }
      for (final foe in battle.targetsOf(t, pos)) {
        final hit = battle.damageOf(t, foe);
        final back = battle.returnOf(t, foe, pos);
        final mean = (hit.least + hit.most) / 2;
        var gain = mean / 100 * foe.type.price;
        if (hit.least >= foe.health) gain += foe.type.price * 0.25;
        // Keep them from taking a place.
        if (foe.type.isOnFoot && battle.owners[foe.pos] == t.owner) {
          gain += battle.fields[foe.pos] == Field.headquarters ? 300 : 25;
        }
        final loss = (back.least + back.most) / 200 * price;
        offer(
          Move(t.id, pos, Attack(foe.pos)),
          worth + gain * 1.3 - loss * (isStrong ? 1 : 0.5),
        );
      }
      offer(Move(t.id, pos), worth);
    }
    return (best, most);
  }

  Buy? _shop(int me, List<Troop> foes) {
    final free = [
      for (final MapEntry(key: pos, value: owner) in battle.owners.entries)
        if (owner == me &&
            battle.fields[pos] == Field.barracks &&
            battle.at(pos) == null)
          pos,
    ];
    if (free.isEmpty) return null;
    final mine = [...battle.of(me)];
    int count(bool Function(TroopType t) test) =>
        mine.where((t) => test(t.type)).length;
    final funds = battle.funds[me];
    final open = battle.owners.values.where((o) => o != me).length;
    final onFoot = count((t) => t.isOnFoot);
    final wantsFeet = onFoot < (open + 1) ~/ 2 + 1 && onFoot < 9;

    TroopType? choice;
    if (wantsFeet && (onFoot < 4 || _rng.chance(45))) {
      choice = TroopType.infantry;
    } else {
      var most = double.negativeInfinity;
      for (final type in TroopType.values) {
        if (!type.fights || type.price > funds) continue;
        var score = type.price * 0.25 + _rng.nextInt(isStrong ? 14 : 50);
        // What it does to those who are there, and they to it.
        for (final f in foes) {
          score +=
              (type.weapon.against(f.type.armor) * f.type.price / type.price -
                  f.type.weapon.against(type.armor)) *
              0.5 /
              foes.length;
        }
        final same = count((t) => t == type);
        score -= same * 7;
        if (type.isIndirect) {
          score -= count((t) => t.isIndirect) * 3 > count((t) => !t.isIndirect)
              ? 60
              : 10;
        }
        if (type == TroopType.scout) score -= 12;
        if (type == TroopType.infantry) score -= 10;
        if (score > most) (choice, most) = (type, score);
      }
      // Something better next time.
      if (choice == TroopType.infantry && onFoot >= 6 && funds < 60) {
        return null;
      }
    }
    if (choice == null || !battle.canBuy(free.first, choice)) return null;
    // Where the front is closest.
    free.sort(
      (a, b) =>
          (_toFoe[Gait.tracks]![a] ?? 99) - (_toFoe[Gait.tracks]![b] ?? 99),
    );
    return Buy(free.first, choice);
  }
}

extension<T> on T {
  R let<R>(R Function(T value) f) => f(this);
}
