// Lets two variants of the hard computer player fight each other on many
// maps, each map twice with swapped sides, on several cores.
// dart run tool/compare.dart <variant> [against] [maps] [size] [land] [cores]
// [first seed] [maxTurns] [other build times, e.g. carrier:30,cruiser:40]
// [fog, map or all]
// Instead of build times, "basic", "advanced" or "expert" chooses other rules.
// Variants: "normal", "hard" or names joined by "+": "plain" is hard without
// carriers and air routes, "carrier8" adds one carrier for every 8 cities,
// "wing6" gives it 6 fighters, "production60" builds faster, "only-destroyer"
// builds no other warships, "none-warship" builds none at all. For
// "gift-cruiser" see [_gift].
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_ai/src/strategy.dart';
import 'package:empire_core/empire_core.dart';

const _hard = Strategy.hard;

int _number(List<String> parts, String key, int or) {
  for (final p in parts) {
    if (p.startsWith(key)) return int.parse(p.substring(key.length));
  }
  return or;
}

Strategy _variant(String name) {
  if (name == 'normal') return Strategy.normal;
  if (name == 'hard') return _hard;
  final parts = name.split('+');
  int number(String key, int or) => _number(parts, key, or);
  return Strategy(
    warships: !parts.contains('none-warship'),
    fleet: [
      for (final p in parts)
        if (p.startsWith('only-')) UnitType.values.byName(p.substring(5)),
      if (!name.contains('only-')) ..._hard.fleet,
    ],
    explorers: _hard.explorers,
    landGain: _hard.landGain,
    seaGain: _hard.seaGain,
    attackRange: _hard.attackRange,
    fullLoad: _hard.fullLoad,
    escorts: _hard.escorts,
    dangerCost: _hard.dangerCost,
    smartRaids: _hard.smartRaids,
    coastGuard: _hard.coastGuard,
    emergencies: _hard.emergencies,
    citiesPerCarrier: number(
      'carrier',
      parts.contains('plain') ? 0 : _hard.citiesPerCarrier,
    ),
    airWing: number('wing', 4),
    airRoutes: !parts.contains('plain'),
    tankShare: number('tanks', _hard.tankShare),
    citiesPerBomber: number('bomber', _hard.citiesPerBomber),
    crowd: number('crowd', _hard.crowd),
    brakedTanks: parts.contains('braked') || _hard.brakedTanks,
    wreckValue: number('wreck', _hard.wreckValue),
    airBases: number('bases', _hard.airBases),
    fires: !parts.contains('nofire'),
    digsIn: !parts.contains('nodig'),
    gunShare: number('guns', _hard.gunShare),
    citiesPerBattery: number('flak', _hard.citiesPerBattery),
    siegeGuns: number('siege', _hard.siegeGuns),
    trucks: !parts.contains('notrucks'),
    boats: !parts.contains('noboats'),
    citiesPerLift: number('lift', _hard.citiesPerLift),
    divers: number('divers', _hard.divers),
    citiesPerEngineer: number('engineers', _hard.citiesPerEngineer),
    mines: !parts.contains('nomines'),
    roads: !parts.contains('noroads') && _hard.roads,
    forts: number('forts', _hard.forts),
    citiesPerPort: number('ports', _hard.citiesPerPort),
    citiesForOil: number('oil', _hard.citiesForOil),
    citiesPerSatellite: number('satellites', _hard.citiesPerSatellite),
    citiesPerMissile: number('missiles', _hard.citiesPerMissile),
    citiesPerNuke: number('nukes', _hard.citiesPerNuke),
    usesSpecialties: parts.contains('special') || _hard.usesSpecialties,
  );
}

typedef _Result = ({
  int winner,
  int turns,
  List<int> built,
  int refused,
  int crashed,
  int routes,
  int raids,
  int slowest,
  int early,
  int salvos,
  int shot,
  int trenches,
  bool clear,
});

/// Units that a side gets for free in turn 80. "gift-cruiser" is as many
/// cruisers as 150 turns of work bring.
List<UnitType> _gift(String variant, RuleSet rules) {
  for (final p in variant.split('+')) {
    if (!p.startsWith('gift-')) continue;
    final type = UnitType.values.byName(p.substring(5));
    final cost = rules.buildTime(type, repeat: true);
    return List.filled((150 / cost).round(), type);
  }
  return const [];
}

void _give(GameState s, int player, String variant) {
  final gift = _gift(variant, s.rules);
  final port = s.cities.values
      .where((c) => c.owner == player && s.isCoastal(c.pos))
      .firstOrNull;
  if (port == null) return;
  for (final type in gift) {
    final id = s.players[player].nextUnit++ * GameState.maxPlayers + player;
    s.units[id] = Unit(
      id: id,
      owner: player,
      type: type,
      pos: port.pos,
      hp: s.rules[type].hp,
      movesLeft: s.rules[type].speed,
      fuel: s.rules[type].fuel,
    );
  }
}

_Result _play(
  int seed,
  List<Strategy> sides,
  List<String> names,
  int w,
  int h,
  int land,
  int max,
  RuleSet rules,
  Sight sight,
) {
  var s = newGame(
    GameConfig(
      seed: seed,
      width: w,
      height: h,
      landPercent: land,
      rules: rules,
      sight: sight,
      efficiencies: [
        for (final n in names)
          Efficiency(production: _number(n.split('+'), 'production', 50)),
      ],
    ),
  );
  var refused = 0, crashed = 0, routes = 0, raids = 0, slowest = 0;
  var salvos = 0, shot = 0, trenches = 0;
  // Who has more cities in turn 100, and whether at least twice as many.
  var early = -1;
  var clear = false;
  final given = [false, false];
  final built = List.filled(UnitType.values.length, 0);
  while (s.winner == null && s.turn <= max) {
    final p = s.currentPlayer;
    if (s.turn == 100 && p == 0) {
      final own = [
        for (var i = 0; i < 2; i++)
          s.cities.values.where((c) => c.owner == i).length,
      ];
      early = own[0] == own[1] ? -1 : (own[0] > own[1] ? 0 : 1);
      clear = max2(own[0], own[1]) >= 2 * min(own[0], own[1]);
    }
    // Reading a game back in would also bring back the usual build times.
    if (s.turn >= 80 && !given[p] && _gift(names[p], rules).isNotEmpty) {
      given[p] = true;
      s = GameState.fromJson(s.toJson());
      _give(s, p, names[p]);
    }
    final watch = Stopwatch()..start();
    final turn = ComputerTurn(
      s,
      ComputerLevel.hard,
      strategy: sides[p],
      onApplied: (step) {
        if (p != 0) return;
        for (final e in step.eventsFor(0)) {
          if (e is UnitLost && e.reason == LossReason.outOfFuel) crashed++;
          if (e is CityAttacked && e.attacker == UnitType.fighter) raids++;
          if (e is Shelled && e.shooterOwner == 0) {
            salvos++;
            if (e.destroyed) shot++;
          }
          if (e is CityAttacked &&
              e.attackerOwner == 0 &&
              rules[e.attacker].shellsCities) {
            salvos++;
          }
        }
      },
    );
    while (!turn.isOver) {
      final before = turn.state;
      turn.step();
      if (p == 0 && identical(before, turn.state)) refused++;
    }
    slowest = max2(slowest, watch.elapsedMilliseconds);
    final old = s.units.keys.toSet();
    s = turn.state;
    for (final u in s.units.values) {
      if (u.owner == 0 && !old.contains(u.id)) built[u.type.index]++;
    }
    if (p == 0) {
      trenches += s.unitsOf(0).where((u) => u.isDugIn).length;
      routes += s.cities.values.where((c) => c.airRoute != null).length;
    }
  }
  return (
    winner: s.winner ?? -1,
    turns: s.turn,
    built: built,
    refused: refused,
    crashed: crashed,
    routes: routes,
    raids: raids,
    slowest: slowest,
    early: early,
    salvos: salvos,
    shot: shot,
    trenches: trenches,
    clear: clear,
  );
}

/// The standard rules with other build times, for both sides.
RuleSet _rules(String changes) {
  if (changes == 'basic') return RuleSet.basic;
  if (changes == 'advanced') return RuleSet.advanced;
  if (changes == 'expert') return RuleSet.fullExpert;
  // For example "expert-3+airborne", with only one of the options.
  if (changes.startsWith('expert-')) return RuleSet.byId(changes);
  const r = RuleSet.standard;
  final times = {
    for (final c in changes.split(','))
      if (c.contains(':')) c.split(':').first: int.parse(c.split(':').last),
  };
  if (times.isEmpty) return r;
  return RuleSet(
    id: r.id,
    units: {
      for (final MapEntry(key: type, value: u) in r.units.entries)
        type: UnitStats(
          domain: u.domain,
          buildTime: times[type.name] ?? u.buildTime,
          speed: u.speed,
          hp: u.hp,
          damage: u.damage,
          sight: u.sight,
          attack: u.attack,
          defense: u.defense,
          shelledDefense: u.shelledDefense,
          fuel: u.fuel,
          hosts: u.hosts,
          capacity: u.capacity,
          stealth: u.stealth,
          detectsStealth: u.detectsStealth,
          attacksLand: u.attacksLand,
          capturesCities: u.capturesCities,
          bombsCities: u.bombsCities,
          scoutsCities: u.scoutsCities,
        ),
    },
  );
}

int max2(int a, int b) => a > b ? a : b;

Future<void> main(List<String> args) async {
  String arg(int i, String or) => args.length > i ? args[i] : or;
  final names = [arg(0, 'hard'), arg(1, 'hard')];
  final maps = int.parse(arg(2, '40'));
  final [w, h] = arg(3, '44x32').split('x').map(int.parse).toList();
  final land = int.parse(arg(4, '35')), cores = int.parse(arg(5, '4'));
  final first = int.parse(arg(6, '0')), maxTurns = int.parse(arg(7, '400'));
  final changes = arg(8, '');
  final sight = Sight.values.byName(arg(9, 'fog'));
  final watch = Stopwatch()..start();
  var next = first;
  var wins = 0, losses = 0, draws = 0, turns = 0;
  var refused = 0, crashed = 0, routes = 0, raids = 0, slowest = 0;
  var salvos = 0, shot = 0, trenches = 0;
  final built = List.filled(UnitType.values.length, 0);
  // Per map +1, 0 or -1 for each of both games: they are not independent.
  final scores = <double>[];
  var seat = 0, decided = 0, leads = 0, kept = 0, clearLeads = 0, clearKept = 0;
  Future<void> worker() async {
    while (next < first + maps) {
      final seed = next++;
      final results = await Isolate.run(() {
        final rules = _rules(changes);
        final a = _variant(names[0]), b = _variant(names[1]);
        final one = _play(
          seed,
          [a, b],
          names,
          w,
          h,
          land,
          maxTurns,
          rules,
          sight,
        );
        final two = _play(
          seed,
          [b, a],
          [names[1], names[0]],
          w,
          h,
          land,
          maxTurns,
          rules,
          sight,
        );
        return (one, two);
      });
      final (one, two) = results;
      double score(int winner, int me) =>
          winner < 0 ? 0.5 : (winner == me ? 1 : 0);
      final s1 = score(one.winner, 0), s2 = score(two.winner, 1);
      scores.add((s1 + s2) / 2);
      for (final s in [s1, s2]) {
        s == 1 ? wins++ : (s == 0 ? losses++ : draws++);
      }
      for (final r in [one, if (names[0] != names[1]) two]) {
        if (r.winner < 0) continue;
        decided++;
        if (r.winner == 0) seat++;
        if (r.early < 0) continue;
        leads++;
        if (r.early == r.winner) kept++;
        if (!r.clear) continue;
        clearLeads++;
        if (r.early == r.winner) clearKept++;
      }
      turns += one.turns + two.turns;
      refused += one.refused;
      crashed += one.crashed;
      routes += one.routes;
      raids += one.raids;
      salvos += one.salvos;
      shot += one.shot;
      trenches += one.trenches;
      slowest = max2(slowest, one.slowest);
      for (var i = 0; i < built.length; i++) {
        built[i] += one.built[i];
      }
    }
  }

  await Future.wait([for (var i = 0; i < cores; i++) worker()]);
  final n = scores.length;
  final mean = scores.reduce((a, b) => a + b) / n;
  final sd = sqrt(
    scores.map((s) => pow(s - mean, 2)).reduce((a, b) => a + b) / (n - 1),
  );
  final error = 196 * sd / sqrt(n);
  stdout.writeln(
    '${names[0]} vs ${names[1]} $w x $h land $land: '
    '${(mean * 100).toStringAsFixed(1)} % ± ${error.toStringAsFixed(1)} '
    '($wins:$losses, $draws open, ${2 * n} games, ${turns ~/ (2 * n)} turns) '
    'per game: raids ${(raids / n).toStringAsFixed(1)} '
    'crashed ${(crashed / n).toStringAsFixed(2)} '
    'salvos ${(salvos / n).toStringAsFixed(1)} '
    'shot ${(shot / n).toStringAsFixed(1)} '
    'trenches ${(trenches / n).toStringAsFixed(0)} '
    'refused ${(refused / n).toStringAsFixed(1)} '
    'built ${[for (final t in UnitType.values) '${t.name} ${(built[t.index] / n).toStringAsFixed(1)}'].join(' ')}'
    ' first player won $seat of $decided, leader of turn 100 $kept of $leads,'
    ' with twice the cities $clearKept of $clearLeads'
    ' routes ${(routes / n).toStringAsFixed(0)} slowest $slowest ms, '
    '${watch.elapsed.inSeconds} s',
  );
}
