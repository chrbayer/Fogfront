import 'command.dart';
import 'event.dart';
import 'order.dart';
import 'pathfinding.dart';
import 'ruleset.dart';
import 'state.dart';

sealed class CommandResult {
  const CommandResult();
}

class Applied extends CommandResult {
  const Applied(this.state, this._events);

  final GameState state;
  final List<List<GameEvent>> _events;

  /// What [player] noticed, in order.
  List<GameEvent> eventsFor(int player) => List.unmodifiable(_events[player]);
}

class Rejected extends CommandResult {
  const Rejected(this.reason);
  final Violation reason;
}

/// Carries out [command] for [player]. Never changes [state] itself.
CommandResult applyCommand(GameState state, int player, Command command) {
  if (state.winner != null) return const Rejected(Violation.gameOver);
  if (player < 0 ||
      player >= state.players.length ||
      !state.players[player].alive ||
      (state.currentPlayer != player && command is! Resign)) {
    return const Rejected(Violation.notYourTurn);
  }
  final engine = _Engine(state.clone());
  try {
    engine.execute(player, command);
  } on _Reject catch (r) {
    return Rejected(r.reason);
  }
  return Applied(engine.s, engine.events);
}

/// Brings the knowledge of all players up to date after creating a state.
void updateKnowledge(GameState state) => _Engine(state).look();

class _Reject implements Exception {
  const _Reject(this.reason);
  final Violation reason;
}

class _Engine {
  _Engine(this.s) : events = [for (final _ in s.players) <GameEvent>[]];

  final GameState s;
  final List<List<GameEvent>> events;

  RuleSet get rules => s.rules;

  Never _reject(Violation reason) => throw _Reject(reason);

  void _tell(int player, GameEvent event) => events[player].add(event);

  void _tellAll(GameEvent event) {
    for (final list in events) {
      list.add(event);
    }
  }

  // ---------------------------------------------------------------- Commands

  void execute(int player, Command command) {
    switch (command) {
      case MoveUnit(:final unit, :final to):
        final u = _ownUnit(player, unit);
        _checkPos(to);
        if (u.movesLeft < 1) _reject(Violation.noMovesLeft);
        if (s.grid.distance(u.pos, to) != 1) _reject(Violation.notAdjacent);
        u.order = null;
        _step(u, to);
      case SetOrder(:final unit, :final order):
        final u = _ownUnit(player, unit);
        switch (order) {
          case GoTo(:final target):
            _checkPos(target);
            if (target == u.pos) _reject(Violation.invalidTarget);
          case Patrol(:final target, :final back):
            _checkPos(target);
            _checkPos(back);
            if (target == back) _reject(Violation.invalidTarget);
          case Sentry() || Explore() || null:
        }
        u.order = order;
        _runOrder(u);
      case Board(:final unit, :final host):
        final u = _ownUnit(player, unit);
        final h = _ownUnit(player, host);
        if (u.host != null || u.pos != h.pos || !s.canHost(h, u)) {
          _reject(Violation.cannotBoard);
        }
        u.host = h.id;
        u.order = null;
      case Unload(:final unit):
        final u = _ownUnit(player, unit);
        if (u.host == null || !s.cities.containsKey(u.pos)) {
          _reject(Violation.notInCity);
        }
        u.host = null;
      case Disband(:final unit):
        _lose(_ownUnit(player, unit), LossReason.disbanded);
        look();
      case SetProduction(:final city, :final type):
        final c = _ownCity(player, city);
        if (type != null &&
            rules[type].domain == Domain.sea &&
            !s.isCoastal(city)) {
          _reject(Violation.notCoastal);
        }
        if (c.production != type) {
          c
            ..production = type
            ..progress = 0
            ..repeat = false;
        }
      case SetRallyPoint(:final city, :final to):
        final c = _ownCity(player, city);
        if (to != null) {
          _checkPos(to);
          if (to == city) _reject(Violation.invalidTarget);
        }
        c.rallyPoint = to;
      case RunOrders():
        _runOrders(player);
      case EndTurn():
        _endTurn(player);
      case Resign():
        _eliminate(player);
    }
    _checkSurvival();
  }

  Unit _ownUnit(int player, int id) {
    final u = s.units[id];
    // The same answer for foreign and missing units, so nothing leaks.
    if (u == null || u.owner != player) _reject(Violation.unknownUnit);
    return u;
  }

  City _ownCity(int player, int pos) {
    final c = s.cities[pos];
    if (c == null || c.owner != player) _reject(Violation.unknownCity);
    return c;
  }

  void _checkPos(int pos) {
    if (!s.grid.contains(pos)) _reject(Violation.invalidTarget);
  }

  // ------------------------------------------------------ Movement and combat

  /// One step to a neighbouring field, including attacks.
  void _step(Unit u, int to) {
    final city = s.cities[to];
    if (city != null && city.owner != u.owner) return _attackCity(u, city);
    final enemy = s.unitsAt(to).where((o) => o.owner != u.owner).firstOrNull;
    if (enemy != null) return _attackUnit(u, enemy);

    final host = _hostAt(u, to);
    if (host == null) {
      if (!_terrainAllows(u, to)) _reject(Violation.impassable);
      if (city == null && s.unitsAt(to).isNotEmpty) {
        // Aircraft may pass over own units but not stay there.
        final overflight =
            rules[u.type].domain == Domain.air && u.movesLeft > 1;
        if (!overflight) _reject(Violation.occupied);
      }
    }
    u.movesLeft--;
    _relocate(u, to, host);
    look();
  }

  Unit? _hostAt(Unit u, int pos) => s.cities.containsKey(pos)
      ? null
      : s.unitsAt(pos).where((h) => s.canHost(h, u)).firstOrNull;

  bool _terrainAllows(Unit u, int pos) => switch (rules[u.type].domain) {
    Domain.air => true,
    Domain.land => s.terrain[pos] == Terrain.land,
    Domain.sea =>
      s.terrain[pos] == Terrain.sea || s.cities[pos]?.owner == u.owner,
  };

  void _relocate(Unit u, int to, Unit? host) {
    final from = u.pos;
    final stealth = rules[u.type].stealth;
    final sawFrom = [
      for (var p = 0; p < s.players.length; p++)
        p == u.owner || s.sees(p, from, stealth: stealth),
    ];
    u
      ..pos = to
      ..host = host?.id;
    for (final c in s.cargoOf(u)) {
      c.pos = to;
    }
    for (var p = 0; p < s.players.length; p++) {
      final seesTo = p == u.owner || s.sees(p, to, stealth: stealth);
      if (!sawFrom[p] && !seesTo) continue;
      _tell(
        p,
        UnitMoved(
          u.owner,
          u.type,
          sawFrom[p] ? from : null,
          seesTo ? to : null,
          unit: p == u.owner ? u.id : null,
        ),
      );
    }
  }

  void _attackUnit(Unit att, Unit def) {
    if (!rules.canAttack(att.type, def.type)) _reject(Violation.cannotAttack);
    att.movesLeft--;
    final chance = rules.hitChanceFor(att.type, def.type);
    while (att.hp > 0 && def.hp > 0) {
      if (s.rng.chance(chance)) {
        def.hp -= rules[att.type].damage;
      } else {
        att.hp -= rules[def.type].damage;
      }
    }
    final won = att.hp > 0;
    final pos = def.pos;
    final event = Combat(
      pos: pos,
      attackerOwner: att.owner,
      attacker: att.type,
      defenderOwner: def.owner,
      defender: def.type,
      attackerWon: won,
      survivorHp: won ? att.hp : def.hp,
    );
    for (var p = 0; p < s.players.length; p++) {
      if (p == att.owner || p == def.owner || s.sees(p, pos)) _tell(p, event);
    }
    _destroy(won ? def : att);
    if (won && _terrainAllows(att, pos) && s.unitsAt(pos).isEmpty) {
      _relocate(att, pos, null);
    }
    look();
  }

  void _attackCity(Unit att, City city) {
    final stats = rules[att.type];
    final previous = city.owner;
    if (!stats.capturesCities && (!stats.bombsCities || previous == null)) {
      _reject(Violation.cannotAttack);
    }
    att.movesLeft--;
    var result = CityAttackResult.repelled;
    if (stats.capturesCities) {
      if (s.rng.chance(rules.captureChance)) {
        result = CityAttackResult.captured;
        for (final u in s.unitsAt(city.pos).toList()) {
          _lose(u, LossReason.lostInCity);
        }
        city
          ..owner = att.owner
          ..production = null
          ..progress = 0
          ..repeat = false
          ..rallyPoint = null;
        // The loser may have no unit nearby to see it.
        if (previous != null) {
          s.players[previous].knownCities[city.pos] = att.owner;
        }
      }
      // Win or lose, the attacking army is used up.
      _destroy(att);
    } else if (s.rng.chance(rules.bombChance)) {
      final targets = s.unitsAt(city.pos).toList();
      if (targets.isNotEmpty && s.rng.chance(rules.bombHitsUnitChance)) {
        result = CityAttackResult.unitDestroyed;
        _lose(targets[s.rng.nextInt(targets.length)], LossReason.lostInCity);
      } else {
        result = CityAttackResult.productionReset;
        city.progress = 0;
      }
    } else {
      _destroy(att);
    }
    final event = CityAttacked(city.pos, att.owner, att.type, previous, result);
    for (var p = 0; p < s.players.length; p++) {
      if (p == att.owner || p == previous || s.sees(p, city.pos)) {
        _tell(p, event);
      }
    }
    look();
  }

  /// Removes a unit beaten in combat. Its cargo is lost with it.
  void _destroy(Unit u) {
    s.units.remove(u.id);
    for (final c in s.cargoOf(u).toList()) {
      _lose(c, LossReason.lostWithShip);
    }
  }

  void _lose(Unit u, LossReason reason) {
    _tell(u.owner, UnitLost(u.id, u.type, u.pos, reason));
    _destroy(u);
  }

  // --------------------------------------------------------- Standing orders

  void _runOrders(int player) {
    for (final id in [for (final u in s.unitsOf(player)) u.id]) {
      final u = s.units[id];
      if (u != null) _runOrder(u);
    }
  }

  void _halt(Unit u, HaltReason reason) {
    u.order = null;
    _tell(u.owner, OrderHalted(u.id, u.pos, reason));
  }

  void _runOrder(Unit u) {
    while (u.movesLeft > 0) {
      final int next;
      switch (u.order) {
        case null || Sentry():
          return;
        case Explore():
          final path = _pathToUnexplored(u);
          if (path == null) return _halt(u, HaltReason.nothingToExplore);
          next = path.first;
        case GoTo(:final target) || Patrol(:final target):
          if (target == u.pos) {
            _arrived(u);
            continue;
          }
          final path =
              _path(u, target, avoidOwn: true) ??
              _path(u, target, avoidOwn: false);
          if (path == null) return _halt(u, HaltReason.noRoute);
          next = path.first;
      }
      if (_strandsAircraft(u, next)) return _halt(u, HaltReason.lowFuel);

      // An enemy the player did not know about, such as a submarine.
      final hidden = s.unitsAt(next).where((o) => o.owner != u.owner);
      if (hidden.isNotEmpty) {
        final e = hidden.first;
        _tell(u.owner, EnemySighted(e.owner, e.type, next));
        return _halt(u, HaltReason.enemySighted);
      }
      try {
        _step(u, next);
      } on _Reject {
        return; // Blocked by an own unit: wait and try again next turn.
      }
      if (u.order case GoTo(:final target) || Patrol(:final target)
          when target == u.pos) {
        _arrived(u);
      }
    }
  }

  void _arrived(Unit u) {
    u.order = switch (u.order) {
      Patrol(:final target, :final back) => Patrol(back, target),
      _ => null,
    };
  }

  /// Which fields the owner believes [u] can enter. Uses only what the owner
  /// knows, so that routes do not reveal hidden information.
  bool Function(int) _passableFor(Unit u, {required bool avoidOwn}) {
    final me = s.players[u.owner];
    final blocked = <int>{
      // Outdated sightings do not block: the enemy has probably moved on.
      for (final e in me.sightings.entries)
        if (s.sees(u.owner, e.key, stealth: rules[e.value.type].stealth)) e.key,
      if (avoidOwn && rules[u.type].domain != Domain.air)
        for (final o in s.unitsOf(u.owner))
          if (o.host == null && !s.cities.containsKey(o.pos)) o.pos,
    };
    return (pos) {
      if (me.explored[pos] == 0) return true;
      if (blocked.contains(pos)) return false;
      if (me.knownCities.containsKey(pos)) {
        return me.knownCities[pos] == u.owner;
      }
      return _terrainAllows(u, pos);
    };
  }

  List<int>? _path(Unit u, int target, {required bool avoidOwn}) {
    if (_hostAt(u, target) != null) {
      final passable = _passableFor(u, avoidOwn: avoidOwn);
      return findPath(
        s.grid,
        u.pos,
        target,
        (pos) => pos == target || passable(pos),
      );
    }
    return findPath(s.grid, u.pos, target, _passableFor(u, avoidOwn: avoidOwn));
  }

  List<int>? _pathToUnexplored(Unit u) {
    final explored = s.players[u.owner].explored;
    final passable = _passableFor(u, avoidOwn: true);
    return findNearest(
      s.grid,
      u.pos,
      (pos) => explored[pos] == 1 && passable(pos),
      (pos) => s.grid.neighbors(pos).any((n) => explored[n] == 0),
    );
  }

  /// Whether a step to [next] gives up the last chance to land safely.
  bool _strandsAircraft(Unit u, int next) {
    final fuel = u.fuel;
    if (fuel == null) return false;
    final range = u.movesLeft + (fuel - 1) * rules[u.type].speed;
    int? home(int from) {
      int? best;
      for (final pos in [
        for (final c in s.cities.values)
          if (c.owner == u.owner) c.pos,
        for (final h in s.unitsOf(u.owner))
          if (h.id == u.host || s.canHost(h, u)) h.pos,
      ]) {
        final d = s.grid.distance(from, pos);
        if (best == null || d < best) best = d;
      }
      return best;
    }

    final now = home(u.pos), then = home(next);
    return now != null && now <= range && then! > range - 1;
  }

  // --------------------------------------------------------------- Knowledge

  /// Updates what every player sees. Newly seen enemies stop nearby orders.
  void look() {
    for (var p = 0; p < s.players.length; p++) {
      final me = s.players[p];
      if (!me.alive) continue;
      final vision = s.visionOf(p);
      final seen = <int, Unit>{
        for (final u in s.units.values)
          if (u.owner != p &&
              u.host == null &&
              vision[u.pos] >= (rules[u.type].stealth ? 3 : 1))
            u.pos: u,
      };
      for (var pos = 0; pos < vision.length; pos++) {
        if (vision[pos] == 0) continue;
        me.explored[pos] = 1;
        final city = s.cities[pos];
        if (city != null) {
          if (!me.knownCities.containsKey(pos)) {
            if (city.owner != p) _tell(p, CityDiscovered(pos, city.owner));
          }
          me.knownCities[pos] = city.owner;
        }
        // Units inside foreign cities stay hidden.
        final enemy = city == null ? seen[pos] : null;
        final before = me.sightings[pos];
        if (enemy == null) {
          me.sightings.remove(pos);
          continue;
        }
        me.sightings[pos] = Sighting(enemy.owner, enemy.type, s.turn);
        if (before?.owner == enemy.owner && before?.type == enemy.type) {
          continue;
        }
        _tell(p, EnemySighted(enemy.owner, enemy.type, pos));
        for (final u in s.unitsOf(p).toList()) {
          if (u.order != null &&
              u.host == null &&
              s.grid.distance(u.pos, pos) <= rules[u.type].sight) {
            _halt(u, HaltReason.enemySighted);
          }
        }
      }
    }
  }

  // ------------------------------------------------------------------- Turns

  void _endTurn(int player) {
    _runOrders(player);
    for (final u in s.unitsOf(player).toList()) {
      if (u.fuel != null) _landOrBurnFuel(u);
    }
    look();
    _checkSurvival();
    // Losing the last units already passes the turn on.
    if (s.winner == null && s.currentPlayer == player) _nextPlayer();
  }

  void _landOrBurnFuel(Unit u) {
    bool isBase(int pos) => s.cities[pos]?.owner == u.owner;
    if (u.host == null && !isBase(u.pos) && s.unitsAt(u.pos).length > 1) {
      // Above an own unit: move aside to the nearest free field.
      final spots =
          [
            for (final pos in s.grid.within(u.pos, u.movesLeft))
              if (isBase(pos) ||
                  _hostAt(u, pos) != null ||
                  (!s.cities.containsKey(pos) && s.unitsAt(pos).isEmpty))
                pos,
          ]..sort((a, b) {
            final d = s.grid.distance(u.pos, a) - s.grid.distance(u.pos, b);
            return d != 0 ? d : a.compareTo(b);
          });
      if (spots.isEmpty) return _lose(u, LossReason.noLandingSpace);
      _relocate(u, spots.first, _hostAt(u, spots.first));
    }
    if (u.host != null || isBase(u.pos)) {
      u.fuel = rules[u.type].fuel;
      return;
    }
    u.fuel = u.fuel! - 1;
    if (u.fuel! <= 0) _lose(u, LossReason.outOfFuel);
  }

  void _nextPlayer() {
    do {
      s.currentPlayer++;
      if (s.currentPlayer == s.players.length) {
        s.currentPlayer = 0;
        s.turn++;
      }
    } while (!s.players[s.currentPlayer].alive);
    _tellAll(TurnStarted(s.currentPlayer, s.turn));
    _beginTurn(s.currentPlayer);
  }

  void _beginTurn(int player) {
    for (final u in s.unitsOf(player)) {
      final stats = rules[u.type];
      final rested = u.movesLeft == stats.speed;
      if (rested && u.hp < stats.hp && s.cities.containsKey(u.pos)) {
        final hp = u.hp + rules.repairPerTurn;
        u.hp = hp > stats.hp ? stats.hp : hp;
      }
      u.movesLeft = stats.speed;
    }
    // In the first round there was no time to build anything yet.
    if (s.turn > 1) {
      for (final c in s.cities.values) {
        if (c.owner == player) _produce(c, player);
      }
    }
    look();
  }

  void _produce(City c, int player) {
    final type = c.production;
    if (type == null) return;
    c.progress++;
    if (c.progress < rules.buildTime(type, repeat: c.repeat)) return;
    final stats = rules[type];
    // Ids are counted per player, so they reveal nothing about others.
    final id = s.players[player].nextUnit++ * GameState.maxPlayers + player;
    s.units[id] = Unit(
      id: id,
      owner: player,
      type: type,
      pos: c.pos,
      hp: stats.hp,
      movesLeft: stats.speed,
      fuel: stats.fuel,
      order: c.rallyPoint == null ? null : GoTo(c.rallyPoint!),
    );
    c
      ..progress = 0
      ..repeat = true;
    _tell(player, UnitBuilt(id, type, c.pos));
  }

  // ----------------------------------------------------------------- Victory

  /// Players who can no longer take a city are out of the game.
  void _checkSurvival() {
    if (s.winner != null) return;
    for (var p = 0; p < s.players.length; p++) {
      if (s.winner != null) return;
      if (!s.players[p].alive) continue;
      final canGoOn =
          s.cities.values.any((c) => c.owner == p) ||
          s.unitsOf(p).any((u) => rules[u.type].capturesCities);
      if (!canGoOn) _eliminate(p);
    }
  }

  void _eliminate(int player) {
    s.players[player].alive = false;
    s.units.removeWhere((_, u) => u.owner == player);
    for (final c in s.cities.values.where((c) => c.owner == player)) {
      c
        ..owner = null
        ..production = null
        ..progress = 0
        ..repeat = false
        ..rallyPoint = null;
    }
    for (final p in s.players) {
      p.sightings.removeWhere((_, e) => e.owner == player);
      p.knownCities.updateAll((_, owner) => owner == player ? null : owner);
    }
    _tellAll(PlayerEliminated(player));
    look();
    final left = [
      for (var p = 0; p < s.players.length; p++)
        if (s.players[p].alive) p,
    ];
    if (left.length == 1) {
      s.winner = left.single;
      _tellAll(GameWon(left.single));
    } else if (s.currentPlayer == player) {
      _nextPlayer();
    }
  }
}
