import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

/// Order-independent of the platform: only small integers are involved.
int checksum(String text) {
  var a = 1, b = 0;
  for (final c in text.codeUnits) {
    a = (a + c) % 65521;
    b = (b + a) % 65521;
  }
  return b * 65536 + a;
}

Command randomCommand(GameState s, Rng rng) {
  final me = s.currentPlayer;
  final units = s.unitsOf(me).toList();
  final cities = s.cities.values.where((c) => c.owner == me).toList();
  final any = rng.nextInt(s.grid.size);
  if (cities.isNotEmpty && rng.chance(15)) {
    final city = cities[rng.nextInt(cities.length)];
    if (city.production == null) {
      // Mostly armies and fighters, or nothing would happen for a long time.
      final type = rng.chance(60)
          ? UnitType.values[rng.nextInt(2)]
          : UnitType.values[rng.nextInt(UnitType.values.length)];
      return SetProduction(city.pos, type);
    }
    if (rng.chance(50)) {
      return SetAirRoute(city.pos, cities[rng.nextInt(cities.length)].pos);
    }
    return SetRallyPoint(city.pos, rng.chance(50) ? any : null);
  }
  if (units.isEmpty || rng.chance(15)) {
    return EndTurn(untilEvent: rng.chance(30));
  }
  final u = units[rng.nextInt(units.length)];
  final near = s.grid.neighbors(u.pos).toList();
  if (s.rules[u.type].domain == Domain.orbit && rng.chance(60)) {
    if (u.flight == null) return Launch(u.id);
    final far = s.grid.within(u.pos, 4).toList();
    return u.flight == Flight.reentry
        ? Detonate(u.id, far[rng.nextInt(far.length)])
        : rng.chance(30)
        ? Reenter(u.id)
        : MoveUnit(u.id, near[rng.nextInt(near.length)]);
  }
  if (s.rules.builds && rng.chance(20)) {
    if (s.rules[u.type].engineers) {
      return SetOrder(
        u.id,
        rng.chance(30)
            ? RoadTo(any)
            : Construct(Work.values[rng.nextInt(Work.values.length)]),
      );
    }
    return rng.chance(20) ? RazeRoad(u.id) : ChangeDepth(u.id, UnitType.army);
  }
  if (s.rules.digsIn && rng.chance(25)) {
    final far = s.grid.within(u.pos, 3).toList();
    final (:up, :down) = s.rules.depthsOf(u.type);
    if ((rng.chance(50) ? up : down) case final to? when rng.chance(60)) {
      return ChangeDepth(u.id, to);
    }
    return rng.chance(80)
        ? Fire(u.id, far[rng.nextInt(far.length)])
        : SetOrder(u.id, const DigIn());
  }
  return switch (rng.nextInt(14)) {
    0 => SetOrder(u.id, GoTo(any)),
    1 => SetOrder(u.id, const Explore()),
    2 => SetOrder(u.id, Patrol(any, rng.nextInt(s.grid.size))),
    3 => SetOrder(u.id, const Sentry()),
    4 => Board(u.id, units[rng.nextInt(units.length)].id),
    5 => Unload(u.id),
    6 => const RunOrders(),
    7 => SetOrder(u.id, const GoHome()),
    8 => SetOrder(u.id, const Loading()),
    _ => MoveUnit(u.id, near[rng.nextInt(near.length)]),
  };
}

void checkInvariants(GameState s) {
  final open = <int, int>{}, above = <int>{};
  for (final u in s.units.values) {
    final stats = s.rules[u.type];
    expect(u.hp, inInclusiveRange(1, stats.hp));
    expect(u.movesLeft, inInclusiveRange(0, stats.speed));
    expect(s.players[u.owner].alive, isTrue);
    expect(u.readiness, inInclusiveRange(0, RuleSet.maxReadiness(u.xp)));
    if (u.flight != null) {
      expect(stats.domain, Domain.orbit);
      expect(u.host, isNull);
      expect(above.add(u.pos), isTrue);
      continue;
    }
    if (stats.domain == Domain.orbit && u.host == null) {
      expect(s.cities, contains(u.pos));
    }
    if (u.isDugIn) {
      expect(stats.domain, Domain.land);
      expect(u.host, isNull);
      expect(s.cities, isNot(contains(u.pos)));
    }
    if (u.host != null) {
      final host = s.units[u.host]!;
      expect(host.pos, u.pos);
      expect(host.owner, u.owner);
      if (host.host != null) expect(s.units, contains(host.host));
      expect(s.rules[host.type].hosts, contains(u.type));
      expect(s.loadOf(host), lessThanOrEqualTo(s.capacityOf(host)));
      continue;
    }
    final city = s.cities[u.pos];
    if (city != null) {
      expect(city.owner, u.owner);
      continue;
    }
    // Roads lead anywhere.
    if (!s.rules.builds || stats.domain != Domain.land) {
      expect(
        s.rules.enterCost(u.type, s.terrain[u.pos], s.groundAt(u.pos)),
        isNotNull,
      );
    }
    // Aircraft may be above other own units during their own turn.
    // Deep down there is room below them.
    if (!stats.deep &&
        (stats.domain != Domain.air || u.owner != s.currentPlayer)) {
      open.update(u.pos, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  expect(open.values.every((n) => n == 1), isTrue);
}

GameState playRandomly(GameConfig config, int commands, {bool check = false}) {
  var s = newGame(config);
  final rng = Rng(config.seed + 1);
  if (config.rules.builds) {
    // Engineers would come too late to do much.
    for (final city in s.cities.values.where((c) => c.owner != null)) {
      for (final type in [
        for (var i = 0; i < 4; i++) UnitType.engineer,
        if (s.isCoastal(city.pos)) UnitType.seaBee,
        UnitType.tank,
        UnitType.army,
        if (config.rules.has(UnitType.shortNuke)) ...[
          UnitType.scoutSatellite,
          UnitType.armedSatellite,
          UnitType.longMissile,
          UnitType.shortNuke,
          UnitType.shortNuke,
        ],
      ]) {
        final id =
            s.players[city.owner!].nextUnit++ * GameState.maxPlayers +
            city.owner!;
        s.units[id] = Unit(
          id: id,
          owner: city.owner!,
          type: type,
          pos: city.pos,
          hp: s.rules[type].hp,
          movesLeft: s.rules[type].speed,
        );
      }
    }
  }
  for (var i = 0; i < commands && s.winner == null; i++) {
    final command = randomCommand(s, rng);
    final wire = Command.fromJson(
      jsonDecode(jsonEncode(command.toJson())) as Map<String, dynamic>,
    );
    if (applyCommand(s, s.currentPlayer, wire) case final Applied result) {
      final state = result.state;
      s = state;
      if (check) {
        checkInvariants(s);
        for (var p = 0; p < s.players.length; p++) {
          for (final event in result.eventsFor(p)) {
            final json = jsonEncode(event.toJson());
            final copy = GameEvent.fromJson(
              jsonDecode(json) as Map<String, dynamic>,
            );
            expect(copy.runtimeType, event.runtimeType);
            expect(jsonEncode(copy.toJson()), json);
          }
        }
      }
    }
  }
  return s;
}

/// Simple player that only builds armies and only uses its own view.
Command simpleCommand(PlayerView v, Set<int> done) {
  for (final c in v.ownCities.values) {
    if (c.production == null) return SetProduction(c.pos, UnitType.army);
  }
  for (final u in v.units.values) {
    if (u.movesLeft == 0 || !done.add(u.id)) continue;
    for (final n in v.grid.neighbors(u.pos)) {
      final foreignCity =
          v.knownCities.containsKey(n) && v.knownCities[n] != v.player;
      if (foreignCity || v.sightings.containsKey(n)) return MoveUnit(u.id, n);
    }
    final targets = [
      for (final e in v.knownCities.entries)
        if (e.value != v.player) e.key,
    ]..sort((a, b) => v.grid.distance(u.pos, a) - v.grid.distance(u.pos, b));
    for (final t in targets) {
      for (final n in v.grid.neighbors(t)) {
        final path = findPath(
          v.grid,
          u.pos,
          n,
          (p) =>
              v.terrain[p] == Terrain.land &&
              (!v.knownCities.containsKey(p) || v.ownCities.containsKey(p)),
        );
        if (path != null) return SetOrder(u.id, GoTo(n));
      }
    }
    return SetOrder(u.id, const Explore());
  }
  return const EndTurn();
}

void main() {
  for (final rules in [RuleSet.standard, RuleSet.fullExpert]) {
    test('random games never break the basic rules, ${rules.id}', () {
      var built = 0, roads = 0, wiped = 0;
      for (var seed = 0; seed < 12; seed++) {
        final s = playRandomly(
          GameConfig(
            seed: seed,
            players: 2 + seed % 3,
            width: 24,
            height: 24,
            landPercent: 45,
            cities: 14,
            rules: rules,
          ),
          2500,
          check: true,
        );
        roads += s.roads.length;
        wiped += s.ground.where((g) => g == Ground.waste).length;
        expect(s.allCities.toSet(), hasLength(14));
        built += s.units.values.where((u) => rules[u.type].isBuilding).length;
      }
      expect((built > 0, roads > 0), (rules.builds, rules.builds));
      expect(wiped > 0, rules.has(UnitType.shortNuke));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('saving and loading in between changes nothing', () {
    const config = GameConfig(seed: 5, width: 24, height: 24);
    var a = playRandomly(config, 1500);
    var b = GameState.fromJson(
      jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>,
    );
    expect(jsonEncode(b.toJson()), jsonEncode(a.toJson()));
    final rng = Rng(9);
    for (var i = 0; i < 500 && a.winner == null; i++) {
      final command = randomCommand(a, rng);
      final ra = applyCommand(a, a.currentPlayer, command);
      final rb = applyCommand(b, b.currentPlayer, command);
      expect(ra.runtimeType, rb.runtimeType);
      if (ra is Applied && rb is Applied) (a, b) = (ra.state, rb.state);
    }
    expect(jsonEncode(b.toJson()), jsonEncode(a.toJson()));
  });

  test('the same game has the same result on every platform', () {
    final s = playRandomly(const GameConfig(seed: 123456789012), 3000);
    // What is only recorded for the review does not count.
    // Update this value only after a deliberate change of rules or maps.
    expect(
      checksum(
        jsonEncode(s.toJson(withHistory: false))
            .replaceAll(RegExp(r',"losses":\d+'), '')
            .replaceAll(RegExp(r',"record":\{[^}]*\}'), ''),
      ),
      2128860121,
    );
  });

  test('two simple players finish a game', () {
    var finished = 0;
    // Seeds whose starting cities are connected by land: these players build
    // no ships.
    const seeds = [0, 2, 4, 5, 6, 7];
    for (final seed in seeds) {
      var s = newGame(
        GameConfig(
          seed: seed,
          width: 20,
          height: 20,
          landPercent: 60,
          cities: 8,
        ),
      );
      var done = <int>{};
      while (s.winner == null && s.turn < 300) {
        final command = simpleCommand(viewFor(s, s.currentPlayer), done);
        if (command is EndTurn) done = {};
        if (applyCommand(s, s.currentPlayer, command) case Applied(
          :final state,
        )) {
          s = state;
        }
      }
      if (s.winner != null) finished++;
    }
    expect(finished, seeds.length);
  }, timeout: const Timeout(Duration(minutes: 3)));

  group('maps', () {
    test('are reproducible and fair in many configurations', () {
      for (var seed = 0; seed < 40; seed++) {
        final config = GameConfig(
          seed: seed,
          players: 2 + seed % 3,
          width: 40 + seed % 21,
          height: 30,
          landPercent: 21 + seed,
        );
        final s = newGame(config);
        expect(jsonEncode(newGame(config).toJson()), jsonEncode(s.toJson()));
        expect(s.cities, hasLength(config.width * 30 ~/ 80));
        for (var p = 0; p < config.players; p++) {
          final start = s.cities.values.singleWhere((c) => c.owner == p);
          expect(s.isCoastal(start.pos), isTrue);
        }
      }
    });

    test('invalid configurations are refused', () {
      expect(
        () => newGame(const GameConfig(seed: 1, players: 5)),
        throwsArgumentError,
      );
      expect(
        () => newGame(const GameConfig(seed: 1, width: 10)),
        throwsArgumentError,
      );
    });
  });
}
