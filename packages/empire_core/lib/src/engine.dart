import 'dart:typed_data';

import 'area.dart';
import 'command.dart';
import 'event.dart';
import 'ground.dart';
import 'history.dart';
import 'order.dart';
import 'route.dart';
import 'ruleset.dart';
import 'state.dart';
import 'work.dart';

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
///
/// Computer players switch [autoCargo] off, as they load ships on their own.
CommandResult applyCommand(
  GameState state,
  int player,
  Command command, {
  bool autoCargo = true,
}) {
  if (state.winner != null) return const Rejected(Violation.gameOver);
  if (player < 0 ||
      player >= state.players.length ||
      !state.players[player].alive ||
      (state.currentPlayer != player && command is! Resign)) {
    return const Rejected(Violation.notYourTurn);
  }
  final engine = _Engine(
    state.clone(),
    withoutCargo: autoCargo ? null : player,
  );
  try {
    engine.execute(player, command);
  } on _Reject catch (r) {
    return Rejected(r.reason);
  }
  return Applied(engine.s, engine.events);
}

/// Lets [player] offer to give up. Only possible once and to a single
/// opponent; otherwise nothing changes.
Applied offerSurrender(GameState state, int player) {
  final engine = _Engine(state.clone())..offerSurrender(player);
  return Applied(engine.s, engine.events);
}

/// Brings the knowledge of all players up to date after creating a state.
void updateKnowledge(GameState state) => _Engine(state).look();

class _Reject implements Exception {
  const _Reject(this.reason);
  final Violation reason;
}

class _Engine {
  _Engine(this.s, {this.withoutCargo})
    : events = [for (final _ in s.players) <GameEvent>[]];

  final GameState s;
  final List<List<GameEvent>> events;

  /// The player whose transports never load or unload by themselves.
  final int? withoutCargo;

  RuleSet get rules => s.rules;

  Never _reject(Violation reason) => throw _Reject(reason);

  void _tell(int player, GameEvent event) {
    events[player].add(event);
    final p = s.players[player];
    if (_isLoss(event, player)) p.losses++;
    p.record = p.record.after(event, player);
    // A new unit asks for an order itself unless the city gave it one.
    if (event is! UnitMoved &&
        event is! UnitBuilt &&
        event is! TurnStarted &&
        event is! TurnsSkipped &&
        event is! SupplyUsed) {
      s.players[player].news = true;
    }
  }

  /// Whether [event] tells [player] about the end of one of their units.
  static bool _isLoss(GameEvent event, int player) => switch (event) {
    Combat() =>
      (event.attackerWon ? event.defenderOwner : event.attackerOwner) == player,
    CityAttacked(:final attackerOwner, :final result) =>
      attackerOwner == player && result == CityAttackResult.repelled,
    Shelled(:final targetOwner, :final destroyed) =>
      destroyed && targetOwner == player,
    MineStruck(:final owner, :final destroyed) => destroyed && owner == player,
    UnitLost(:final reason) => reason != LossReason.disbanded,
    _ => false,
  };

  void _tellAll(GameEvent event) {
    for (var p = 0; p < s.players.length; p++) {
      _tell(p, event);
    }
  }

  // ---------------------------------------------------------------- Commands

  void execute(int player, Command command) {
    switch (command) {
      case MoveUnit(:final unit, :final to):
        final u = _ownUnit(player, unit);
        _checkPos(to);
        if (u.isDugIn) _reject(Violation.dugIn);
        if (_isOrbital(u)) return _moveInOrbit(u, to);
        final towed = rules[u.type].towed;
        if (towed ? u.fired : u.movesLeft < 1) {
          _reject(Violation.noMovesLeft);
        }
        if (s.grid.distance(u.pos, to) != 1) _reject(Violation.notAdjacent);
        if (towed && !_sheltered(u) && _hostAt(u, to) == null) {
          if (s.cities[to]?.owner != player) _reject(Violation.impassable);
        }
        _interrupt(u);
        _step(u, to);
        if (towed) u.fired = true;
        _runEscorts(player);
      case SetOrder(:final unit, :final order):
        final u = _ownUnit(player, unit);
        // A gun without wheels would wait forever.
        if (rules[u.type].towed &&
            (order is GoTo ||
                order is Patrol ||
                order is Explore ||
                order is Gather)) {
          _reject(Violation.invalidTarget);
        }
        if (_isOrbital(u) &&
            switch (order) {
              null || Sentry() => false,
              GoTo() => u.flight != Flight.orbit,
              // Missiles see nothing and do not come back.
              Patrol() ||
              Explore() => u.flight != Flight.orbit || rules[u.type].explodes,
              _ => true,
            }) {
          _reject(
            u.flight == null ? Violation.notLaunched : Violation.invalidTarget,
          );
        }
        switch (order) {
          case DigIn():
            if (!rules.canDigIn(u.type)) _reject(Violation.invalidTarget);
            if (_sheltered(u)) _reject(Violation.notInTheOpen);
            if (u.isDugIn) return;
            // It takes the whole turn.
            if (u.fired || u.movesLeft < s.speedOf(u)) {
              _reject(Violation.noMovesLeft);
            }
          case Construct(:final work):
            _checkWork(u, work);
          case RoadTo(:final target):
            _checkPos(target);
            if (!rules[u.type].engineers) _reject(Violation.invalidTarget);
          case GoTo(:final target):
            _checkPos(target);
            if (target == u.pos) _reject(Violation.invalidTarget);
          case Patrol(:final target, :final back):
            _checkPos(target);
            _checkPos(back);
            if (target == back) _reject(Violation.invalidTarget);
          case GoHome():
            if (rules[u.type].domain == Domain.land ||
                _plannerFor(u).isHome(u)) {
              _reject(Violation.invalidTarget);
            }
          case Loading():
            if (rules[u.type].hosts.isEmpty ||
                rules[u.type].speed == 0 ||
                s.loadOf(u) >= s.capacityOf(u)) {
              _reject(Violation.cannotBoard);
            }
          case Escort(:final ship):
            _checkEscort(u, _ownUnit(player, ship));
          case Gather():
            // Whatever it did before no longer counts.
            final idle = u.clone()..order = null;
            final areas = s.players[player].areas;
            if (_plannerFor(u).gather(idle, areas) == null) {
              _reject(Violation.invalidTarget);
            }
          case Sentry() || Explore() || null:
        }
        if (u.isDugIn || order is DigIn) u.movesLeft = 0;
        u.guards = null;
        // It decides for itself where to go.
        u.order = switch (order) {
          Explore() => const Explore(),
          Gather() => const Gather(),
          _ => order,
        };
        _runOrder(u);
        _runEscorts(player);
      case Board(:final unit, :final host):
        final u = _ownUnit(player, unit);
        final h = _ownUnit(player, host);
        // In an air base, both are guests of it.
        if (u.host != null && u.host != h.host ||
            u.pos != h.pos ||
            !s.canHost(h, u)) {
          _reject(Violation.cannotBoard);
        }
        u
          ..host = h.id
          ..order = null
          ..guards = null
          ..stays = false;
      case Unload(:final unit):
        final u = _ownUnit(player, unit);
        final base = s.units[s.units[u.host]?.host];
        final inCity = s.cities.containsKey(u.pos);
        if (u.host == null ||
            !inCity && (base == null || !s.canHost(base, u))) {
          _reject(Violation.notInCity);
        }
        u
          ..host = inCity ? null : base!.id
          ..stays = true;
      case Launch(:final unit):
        _launch(_ownUnit(player, unit));
      case Reenter(:final unit):
        _reenter(_ownUnit(player, unit));
      case Detonate(:final unit, :final at):
        _checkPos(at);
        _strike(_ownUnit(player, unit), at);
      case RazeRoad(:final unit):
        _razeRoad(_ownUnit(player, unit));
      case ChangeDepth(:final unit, :final to):
        _changeDepth(_ownUnit(player, unit), to);
      case Fire(:final unit, :final at):
        _checkPos(at);
        _fire(_ownUnit(player, unit), at);
      case Disband(:final unit):
        final u = _ownUnit(player, unit);
        if (rules.hasEconomy) s.cities[u.pos]?.scrap += _scrapOf(u);
        _lose(u, LossReason.disbanded);
        look();
        _runEscorts(player);
      case BuildAirbase(:final unit):
        final u = _ownUnit(player, unit);
        if (!rules[u.type].canSettle || !rules.has(UnitType.airbase)) {
          _reject(Violation.cannotBoard);
        }
        if (u.host != null ||
            s.cities.containsKey(u.pos) ||
            !rules.canSettleOn(s.groundAt(u.pos))) {
          _reject(Violation.wrongGround);
        }
        if (u.isDugIn) _reject(Violation.dugIn);
        if (u.movesLeft < s.speedOf(u)) _reject(Violation.noMovesLeft);
        s.units[u.id] = Unit(
          id: u.id,
          owner: player,
          type: UnitType.airbase,
          pos: u.pos,
          hp: rules[UnitType.airbase].hp,
          movesLeft: 0,
        );
        _tell(player, UnitBuilt(u.id, UnitType.airbase, u.pos));
        look();
      case SetProduction(:final city, :final type):
        final c = _ownCity(player, city);
        if (type != null && !rules.buildable.contains(type)) {
          _reject(Violation.invalidTarget);
        }
        if (type != null &&
            rules[type].domain == Domain.sea &&
            !s.isCoastal(city)) {
          _reject(Violation.notCoastal);
        }
        if (c.production != type) {
          if (c.production case final old? when c.progress > 0 || c.repeat) {
            c.former = (
              type: old,
              progress: c.progress,
              repeat: c.repeat,
              drain: c.drain,
            );
          }
          final back = type != null && type == c.former?.type ? c.former : null;
          c
            ..production = type
            ..progress = back?.progress ?? 0
            ..repeat = back?.repeat ?? false
            ..drain = type == null ? 100 : back?.drain ?? _drain(player);
        }
        c.resting = type == null && rules.citiesDiffer;
      case SetRallyPoint(:final city, :final to):
        final c = _ownCity(player, city);
        if (to != null) {
          _checkPos(to);
          if (to == city) _reject(Violation.invalidTarget);
        }
        c
          ..rallyPoint = to
          ..keeps = false;
      case KeepUnits(:final city, :final on):
        _ownCity(player, city)
          ..rallyPoint = null
          ..keeps = on;
      case SetArea(
        :final id,
        :final center,
        :final radius,
        :final calls,
        :final only,
      ):
        _checkPos(center);
        final p = s.players[player];
        if (radius < RallyArea.minRadius ||
            radius > RallyArea.maxRadius ||
            calls != null && calls < 1 ||
            only != null && only != Domain.land && only != Domain.sea ||
            id != null && p.areas.every((a) => a.id != id) ||
            id == null && p.areas.length >= RallyArea.most) {
          _reject(Violation.invalidTarget);
        }
        final used = {for (final a in p.areas) a.id};
        var free = 0;
        while (used.contains(free)) {
          free++;
        }
        p.areas = [
          for (final a in p.areas)
            if (a.id != id) a,
          RallyArea(
            id: id ?? free,
            center: center,
            radius: radius,
            calls: calls,
            only: only,
          ),
        ]..sort((a, b) => a.id - b.id);
      case RemoveArea(:final id):
        final p = s.players[player];
        if (p.areas.every((a) => a.id != id)) {
          _reject(Violation.invalidTarget);
        }
        p.areas = [
          for (final a in p.areas)
            if (a.id != id) a,
        ];
      case SetAirRoute(:final city, :final to):
        final c = _ownCity(player, city);
        if (to != null) {
          _checkPos(to);
          if (!rules.has(UnitType.fighter) ||
              to == city ||
              s.cities[to]?.owner != player) {
            _reject(Violation.invalidTarget);
          }
          if (s.grid.distance(city, to) > rules[UnitType.fighter].range!) {
            _reject(Violation.outOfRange);
          }
        }
        c.airRoute = to;
      case SetSupply(:final city, :final saves, :final to):
        final c = _ownCity(player, city);
        _checkSupplyRoute(player, to);
        // Never in a circle.
        for (int? next = to; next != null; next = s.cities[next]?.supplyRoute) {
          if (next == city) _reject(Violation.invalidTarget);
        }
        c
          ..saves = saves && to == null
          ..supplyRoute = to;
      case SetOilRoute(:final unit, :final to):
        final u = _ownUnit(player, unit);
        if (u.type != UnitType.oilfield) _reject(Violation.invalidTarget);
        _checkSupplyRoute(player, to);
        u.supplyRoute = to;
      case SetAutoCargo(:final on):
        s.players[player].autoCargo = on;
      case RunOrders():
        _runOrders(player);
      case EndTurn(:final untilEvent):
        s.players[player]
          ..untilEvent = untilEvent
          ..news = false;
        _finishTurn(player);
        _checkSiege(player, begins: false);
        // Losing the last units already passes the turn on.
        if (s.winner == null && s.currentPlayer == player) _nextPlayer();
      case AnswerSurrender(:final accept):
        final offers = [
          for (final (i, p) in s.players.indexed)
            if (i != player && p.alive && p.surrender == Surrender.offered) i,
        ];
        if (offers.isEmpty) _reject(Violation.invalidTarget);
        for (final p in offers) {
          s.players[p].surrender = Surrender.refused;
          if (accept) _eliminate(p);
        }
      case Resign():
        _eliminate(player);
    }
    _checkSurvival();
  }

  void _checkSupplyRoute(int player, int? to) {
    if (!rules.hasEconomy || to != null && s.cities[to]?.owner != player) {
      _reject(Violation.invalidTarget);
    }
  }

  /// What is left of [u] and everybody inside.
  int _scrapOf(Unit u) => s
      .cargoOf(u)
      .fold(rules.scrapOf(u.type), (sum, guest) => sum + _scrapOf(guest));

  void offerSurrender(int player) {
    final me = s.players[player];
    final others = [
      for (final (i, p) in s.players.indexed)
        if (i != player && p.alive) i,
    ];
    if (s.winner != null ||
        !me.alive ||
        me.surrender != Surrender.none ||
        others.length != 1) {
      return;
    }
    me.surrender = Surrender.offered;
    _tell(others.single, SurrenderOffered(player));
  }

  /// Ships must not follow each other in a circle: none would ever move.
  void _checkEscort(Unit u, Unit ship) {
    if (rules[u.type].domain != Domain.sea ||
        rules[ship.type].domain != Domain.sea) {
      _reject(Violation.invalidTarget);
    }
    for (Unit? next = ship; next != null; next = _escortedBy(next)) {
      if (next.id == u.id) _reject(Violation.invalidTarget);
    }
  }

  /// Lets the player decide about [u]. An escort comes back afterwards.
  void _interrupt(Unit u) {
    if (u.order case Escort(:final ship)) u.guards = ship;
    u.order = null;
  }

  /// Sends the escorts of [player] back to their ships, unless they got
  /// something else to do.
  void _resumeEscorts(int player) {
    for (final u in s.unitsOf(player)) {
      final ship = s.units[u.guards];
      u.guards = null;
      if (ship == null || ship.owner != player || u.order != null) continue;
      // Whoever was sent to a port stays there, for example for repairs.
      if (s.cities.containsKey(u.pos) && s.grid.distance(u.pos, ship.pos) > 1) {
        continue;
      }
      // In the meantime, that ship may have been told to follow this one.
      Unit? next = ship;
      while (next != null && next.id != u.id) {
        next = _escortedBy(next);
      }
      if (next == null) u.order = Escort(ship.id);
    }
  }

  Unit? _escortedBy(Unit u) => switch (u.order) {
    Escort(:final ship) => s.units[ship],
    _ => null,
  };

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

  void _checkWork(Unit u, Work work) {
    if (!rules[u.type].engineers) _reject(Violation.invalidTarget);
    if (_sheltered(u)) _reject(Violation.notInTheOpen);
    final pos = u.pos, me = s.players[u.owner];
    if (_workTime(u, work) == null) {
      _reject(Violation.wrongGround);
    }
    final sensible = switch (work) {
      Work.road => !s.roads.contains(pos),
      Work.clearMine => me.mines.contains(pos),
      _ => !me.mines.contains(pos),
    };
    if (!sensible) _reject(Violation.invalidTarget);
  }

  void _razeRoad(Unit u) {
    if (!s.roads.contains(u.pos) || rules[u.type].domain != Domain.land) {
      _reject(Violation.invalidTarget);
    }
    if (_sheltered(u)) _reject(Violation.notInTheOpen);
    if (u.isDugIn) _reject(Violation.dugIn);
    if (u.movesLeft < 1) _reject(Violation.noMovesLeft);
    u
      ..movesLeft -= 1
      ..order = null;
    s.roads.remove(u.pos);
    look();
  }

  /// What [u] works on where it is, if anything.
  Work? _workOf(Unit u) => switch (u.order) {
    Construct(:final work) => work,
    RoadTo() when _wantsRoad(u) => Work.road,
    _ => null,
  };

  bool _wantsRoad(Unit u) =>
      !_sheltered(u) &&
      !s.roads.contains(u.pos) &&
      _workTime(u, Work.road) != null;

  int? _workTime(Unit u, Work work) => rules.workTime(
    u.type,
    work,
    s.terrain[u.pos],
    s.groundAt(u.pos),
    resource: s.hasResource(u.pos),
  );

  /// One turn of work, for those who stayed all the time.
  void _work(Unit u) {
    final work = _workOf(u);
    if (work == null || u.fired || u.movesLeft < s.speedOf(u)) return;
    if (u.work != work) {
      u
        ..work = work
        ..worked = 0;
    }
    u.worked++;
    final pos = u.pos;
    final time = _workTime(u, work);
    if (time == null || u.worked < time) return;
    u
      ..work = null
      ..worked = 0;
    if (u.order is Construct) u.order = null;
    switch (work) {
      case Work.road:
        s.roads.add(pos);
        // Whoever builds a longer one tells at the end.
        if (u.order case RoadTo(:final target) when target != pos) return;
        u.order = null;
      case Work.mine:
        s.mines[pos] = RuleSet.mineCharges;
        s.players[u.owner].mines.add(pos);
      case Work.clearMine:
        s.mines.remove(pos);
      case Work.airbase || Work.port || Work.fort || Work.oilfield:
        final type = work.building!;
        final id =
            s.players[u.owner].nextUnit++ * GameState.maxPlayers + u.owner;
        s.mines.remove(pos);
        s.units[id] = Unit(
          id: id,
          owner: u.owner,
          type: type,
          pos: pos,
          hp: rules[type].hp,
          movesLeft: 0,
        );
        u.host = id;
        _tell(u.owner, UnitBuilt(id, type, pos));
        s.players[u.owner].news = true;
        return;
    }
    _tell(u.owner, WorkDone(u.id, work, pos));
  }

  /// A mine under [u] goes off, if there is one. It fights like an army.
  void _strikeMine(Unit u) {
    final pos = u.pos, charges = s.mines[pos];
    if (charges == null || _sheltered(u) || !rules.strikesMines(u.type)) return;
    final speed = s.speedOf(u);
    final chance = rules.hitChanceFor(
      u.type,
      UnitType.army,
      attack: _combat(u),
      shift: rules.readinessShift(u.readiness, RuleSet.startReadiness),
    );
    while (u.hp > 0 && !s.rng.chance(chance)) {
      u.hp -= rules[UnitType.army].damage;
    }
    if (charges > 1) {
      s.mines[pos] = charges - 1;
      s.players[u.owner].mines.add(pos);
    } else {
      s.mines.remove(pos);
      s.players[u.owner].mines.remove(pos);
    }
    final event = MineStruck(
      pos: pos,
      owner: u.owner,
      type: u.type,
      hpLeft: u.hp,
    );
    for (var p = 0; p < s.players.length; p++) {
      if (p != u.owner && !s.notices(p, u.type, pos, near: true)) continue;
      _tell(p, event);
      if (u.hp <= 0) _forget(p, u);
    }
    if (u.hp <= 0) return _destroy(u);
    _tire(u);
    _slowDown(u, speed);
    _dropExcess(u);
  }

  /// Whether [u] leaves an aircraft in the air. It can do no more this turn.
  bool _isDropped(Unit u) {
    final host = s.units[u.host];
    if (host == null || s.cities.containsKey(u.pos)) return false;
    // Whoever is inside of somebody on board has to get out there first.
    if (host.host != null) _reject(Violation.notInTheOpen);
    return !rules.canLandOn(host.type, s.terrain[u.pos], s.groundAt(u.pos));
  }

  // --------------------------------------------------- Satellites and missiles

  bool _isOrbital(Unit u) => rules[u.type].domain == Domain.orbit;

  void _launch(Unit u) {
    if (!_isOrbital(u) || u.flight != null) _reject(Violation.invalidTarget);
    final host = s.units[u.host];
    if (host == null
        ? !s.cities.containsKey(u.pos)
        : !rules[host.type].launches) {
      _reject(Violation.notInCity);
    }
    if (u.movesLeft < 1) _reject(Violation.noMovesLeft);
    if (s.skyAt(u.pos) != null) _reject(Violation.occupied);
    u
      ..host = null
      ..order = null
      ..flight = Flight.orbit
      ..fuel = rules[u.type].fuel
      ..movesLeft -= 1;
    _answer(u);
    look();
  }

  void _moveInOrbit(Unit u, int to) {
    if (u.flight == null) _reject(Violation.notLaunched);
    if (u.flight != Flight.orbit) _reject(Violation.impassable);
    if (u.movesLeft < 1) _reject(Violation.noMovesLeft);
    if (s.grid.distance(u.pos, to) != 1) _reject(Violation.notAdjacent);
    u.order = null;
    _step(u, to);
  }

  /// One step in orbit. Whoever is on the ground or in the air does not matter.
  void _stepInOrbit(Unit u, int to) {
    final other = s.skyAt(to);
    if (other != null && other.owner != u.owner) {
      return _attackUnit(u, other);
    }
    if (other != null) _reject(Violation.occupied);
    u.movesLeft--;
    _relocate(u, to, null);
    _answer(u);
    look();
  }

  void _reenter(Unit u) {
    if (!rules[u.type].explodes || u.flight != Flight.orbit) {
      _reject(Violation.invalidTarget);
    }
    if (u.movesLeft < 1) _reject(Violation.noMovesLeft);
    u
      ..flight = Flight.reentry
      ..order = null
      ..movesLeft = 0
      // This turn and the next one.
      ..fuel = 2;
    _answer(u);
    look();
  }

  /// Flies to [at] while others may fire, and strikes there.
  void _strike(Unit u, int at) {
    final stats = rules[u.type], me = s.players[u.owner];
    if (u.flight != Flight.reentry) _reject(Violation.invalidTarget);
    if (u.movesLeft < 1) _reject(Violation.noMovesLeft);
    if (s.grid.distance(u.pos, at) > u.movesLeft) {
      _reject(Violation.outOfRange);
    }
    if (s.unitsAt(at).any((o) => o.owner == u.owner) ||
        me.knownCities[at] == u.owner) {
      _reject(Violation.invalidTarget);
    }
    // Nothing is gained by bombs on a city without an owner.
    if (!stats.nuclear &&
        me.knownCities.containsKey(at) &&
        me.knownCities[at] == null) {
      _reject(Violation.cannotAttack);
    }
    while (u.pos != at) {
      final next = s.grid
          .neighbors(u.pos)
          .reduce(
            (a, b) => s.grid.distance(a, at) <= s.grid.distance(b, at) ? a : b,
          );
      u.movesLeft--;
      _relocate(u, next, null);
      _answer(u);
      if (!s.units.containsKey(u.id)) return look();
    }
    s.units.remove(u.id);
    final city = s.cities[at];
    if (stats.nuclear) {
      _nuke(u, at);
    } else if (city != null && city.owner != null && city.owner != u.owner) {
      _shellCity(u, city);
    } else {
      _shell(u, at);
    }
    look();
  }

  void _nuke(Unit missile, int at) {
    final city = s.cities[at];
    final worked = s.rng.chance(rules.nukeChanceFor(_combat(missile)));
    final victims = worked ? s.unitsAt(at).toList() : const <Unit>[];
    final hadCity = worked && city != null;
    _tellAll(
      NuclearStrike(
        pos: at,
        owner: missile.owner,
        worked: worked,
        hadCity: hadCity,
        cityOwner: hadCity ? city.owner : null,
        units: worked
            ? s.units.values
                  .where((u) => u.pos == at && u.flight == null)
                  .length
            : 0,
      ),
    );
    if (!worked) return;
    for (final u in victims) {
      _lose(u, LossReason.nuked);
    }
    if (hadCity) {
      s.ruins[at] = s.allCities.indexOf(at);
      s.cities.remove(at);
      for (final c in s.cities.values) {
        if (c.airRoute == at) c.airRoute = null;
        if (c.rallyPoint == at) c.rallyPoint = null;
      }
      _endSupplyRoutes(at);
    }
    s.ground = [...s.ground]..[at] = Ground.waste;
    s.roads.remove(at);
    s.mines.remove(at);
    for (final p in s.players) {
      p.knownCities.remove(at);
      p.scouted.remove(at);
      p.sightings.remove(at);
      p.roads.remove(at);
      p.mines.remove(at);
    }
  }

  /// One step to a neighbouring field, including attacks.
  void _step(Unit u, int to) {
    if (u.flight != null) return _stepInOrbit(u, to);
    final city = s.cities[to];
    final dropped = _isDropped(u);
    if (city != null && city.owner != u.owner) {
      if (dropped) _reject(Violation.cannotAttack);
      return _attackCity(u, city);
    }
    final foes = _met(u, to).where((o) => o.owner != u.owner);
    // Those on top come first.
    final enemy =
        foes.where((o) => !rules[o.type].deep).firstOrNull ?? foes.firstOrNull;
    if (enemy != null) {
      if (dropped) _reject(Violation.cannotAttack);
      return _attackUnit(u, enemy);
    }

    final host = _hostAt(u, to);
    if (dropped && host != null) _reject(Violation.occupied);
    if (host == null) {
      if (!_terrainAllows(u, to)) _reject(Violation.impassable);
      if (city == null && _met(u, to).isNotEmpty) {
        // Aircraft may pass over own units but not stay there.
        final overflight =
            rules[u.type].domain == Domain.air && u.movesLeft > 1;
        if (!overflight) _reject(Violation.occupied);
      }
    }
    final cost = host == null ? _costOf(u, to) : 1;
    // Whoever is rested gets anywhere, however hard it is.
    if (cost > u.movesLeft && u.movesLeft < s.speedOf(u)) {
      _reject(Violation.noMovesLeft);
    }
    if (s.cities.containsKey(u.pos) && _loadsAlone(u)) _loadAll(u);
    u.movesLeft = u.movesLeft > cost && !dropped ? u.movesLeft - cost : 0;
    if (dropped) u.fired = true;
    _relocate(u, to, host);
    _strikeMine(u);
    if (!s.units.containsKey(u.id)) return look();
    if (city != null && _loadsAlone(u) && _staysAt(u, to)) {
      // Ashore they ask for new orders, whatever they had on board.
      for (final c in s.cargoOf(u).toList()) {
        c
          ..host = null
          ..order = null;
      }
    }
    _answer(u);
    look();
  }

  void _changeDepth(Unit u, UnitType to) {
    final (:up, :down) = rules.depthsOf(u.type);
    final abandons = to == UnitType.army && rules.canAbandon(u.type);
    if (to != up && to != down && !abandons) _reject(Violation.invalidTarget);
    if (_sheltered(u)) _reject(Violation.notInTheOpen);
    // It takes the whole turn.
    if (u.fired || u.movesLeft < s.speedOf(u)) _reject(Violation.noMovesLeft);
    if (rules[to].deep && s.groundAt(u.pos) != Ground.deep) {
      _reject(Violation.wrongGround);
    }
    // Only aircraft can be above.
    if (s.unitsAt(u.pos).length > 1) _reject(Violation.occupied);
    if (u.isDugIn) _reject(Violation.dugIn);
    final hp = u.hp < rules[to].hp ? u.hp : rules[to].hp;
    s.units[u.id] = u.changedTo(to, movesLeft: 0, hp: hp)..fired = true;
    look();
  }

  /// Whether [u] is in a city or on board.
  bool _sheltered(Unit u) =>
      u.host != null || u.flight == null && s.cities.containsKey(u.pos);

  void _tire(Unit u) {
    if (rules.tires && u.readiness > 0) u.readiness--;
  }

  void _fire(Unit u, int at) {
    final stats = rules[u.type], me = s.players[u.owner];
    if (stats.fireRange == 0) _reject(Violation.cannotAttack);
    if (_sheltered(u)) _reject(Violation.notInTheOpen);
    if (u.fired || u.movesLeft < s.speedOf(u)) _reject(Violation.noMovesLeft);
    if (s.grid.distance(u.pos, at) > stats.fireRange) {
      _reject(Violation.outOfRange);
    }
    // Above the map it does not matter who or what is below.
    if (_aimAbove(u, at) != null && me.sky.containsKey(at)) {
      _interrupt(u);
      u
        ..movesLeft = 0
        ..fired = true;
      _shell(u, at);
      return look();
    }
    if (_isOrbital(u)) _reject(Violation.invalidTarget);
    if (at == u.pos || s.unitsAt(at).any((o) => o.owner == u.owner)) {
      _reject(Violation.invalidTarget);
    }
    final city = s.cities[at];
    // Whoever does not know the city must not learn of it by a refusal.
    if (me.knownCities.containsKey(at)) {
      if (city!.owner == u.owner) _reject(Violation.invalidTarget);
      if (city.owner == null || !stats.shellsCities) {
        _reject(Violation.cannotAttack);
      }
    }
    _interrupt(u);
    u
      ..movesLeft = 0
      ..fired = true;
    if (city != null && city.owner != null && stats.shellsCities) {
      _shellCity(u, city);
    } else {
      _shell(u, at);
    }
    look();
  }

  void _shellCity(Unit u, City city) {
    final result = _bomb(u, city) ?? CityAttackResult.missed;
    _tire(u);
    final event = CityAttacked(city.pos, u.owner, u.type, city.owner, result);
    for (var p = 0; p < s.players.length; p++) {
      if (p == u.owner || p == city.owner || s.sees(p, city.pos, near: true)) {
        _tell(p, event);
      }
    }
  }

  /// The satellite or missile above [at] that [u] could hit.
  Unit? _aimAbove(Unit u, int at) {
    final other = s.skyAt(at);
    return other != null &&
            other.owner != u.owner &&
            rules.canFireAtFlight(u.type, other.flight!)
        ? other
        : null;
  }

  /// Whether a missile coming down could hit [target].
  bool _isInTheOpen(Unit missile, Unit target) =>
      rules[missile.type].explodes && !rules[target.type].deep;

  /// Fires at the field [at] until a shot misses. Nobody shoots back. Missiles
  /// fight like that as well: it is over with the first miss.
  void _shell(Unit u, int at, {bool defensive = false}) {
    final city = s.cities[at], explodes = rules[u.type].explodes;
    final above = explodes ? null : _aimAbove(u, at);
    final below = city != null
        ? const <Unit>[]
        : [
            for (final o in s.unitsAt(at))
              if (o.owner != u.owner &&
                  (rules.canFireAt(u.type, o.type) || _isInTheOpen(u, o)))
                o,
          ];
    // Missiles hit whoever is on top.
    final aim =
        above ??
        below
            .where((o) => explodes && rules[o.type].domain == Domain.air)
            .firstOrNull ??
        below.firstOrNull;
    final target = aim == null ? null : _defenderOf(aim);
    // Shells also break up what is on the ground.
    if (city == null &&
        aim == null &&
        !_isOrbitalFire(u) &&
        s.rng.chance(rules.hitChance)) {
      if (s.mines.remove(at) == null) s.roads.remove(at);
    }
    final noticed = target != null && s.spots(u.owner, target, at);
    var damage = 0;
    if (target != null) {
      final speed = s.speedOf(target);
      final chance = (explodes ? rules.hitChanceFor : rules.fireChanceFor)(
        u.type,
        target.type,
        attack: _combat(u),
        defense: _combat(target),
        ground: s.groundAt(at),
        dugIn: _isCovered(target),
        shift: rules.readinessShift(u.readiness, target.readiness),
      );
      final before = target.hp;
      while (target.hp > 0 && s.rng.chance(chance)) {
        target.hp -= explodes ? rules[u.type].damage : rules[u.type].fireDamage;
      }
      if (target.hp < 0) target.hp = 0;
      damage = before - target.hp;
      if (target.hp > 0) _slowDown(target, speed);
      if (rules.tires) u.xp += damage;
    }
    _tire(u);
    final from = u.pos;
    for (var p = 0; p < s.players.length; p++) {
      final near = target == null
          ? s.sees(p, at, near: true)
          : s.spots(p, target, at, near: true);
      if (p != u.owner && p != target?.owner && !near) continue;
      final knows =
          target != null &&
          (p == target.owner || damage > 0 || (p == u.owner ? noticed : near));
      _tell(
        p,
        Shelled(
          pos: at,
          from: p == u.owner || s.spots(p, u, from) ? from : null,
          shooterOwner: u.owner,
          shooter: u.type,
          targetOwner: knows ? target.owner : null,
          target: knows ? target.type : null,
          damage: damage,
          hpLeft: knows ? target.hp : 0,
          defensive: defensive,
        ),
      );
      if (target != null && target.hp == 0) _forget(p, target);
    }
    if (target == null || damage == 0) return;
    if (target.hp == 0) {
      _destroy(target);
    } else {
      _dropExcess(target);
    }
  }

  bool _isOrbitalFire(Unit u) => _isOrbital(u) && !rules[u.type].explodes;

  /// Everyone who can fires at [u], which has just moved.
  void _answer(Unit u) {
    if (_sheltered(u) || !rules.types.any((t) => rules[t].firesBack)) return;
    for (final gun in s.units.values.toList()) {
      final stats = rules[gun.type];
      if (!s.units.containsKey(u.id)) return;
      if (!stats.firesBack ||
          gun.owner == u.owner ||
          gun.fired ||
          _sheltered(gun) ||
          !switch (u.flight) {
            null => rules.canFireAt(gun.type, u.type),
            final f => rules.canFireAtFlight(gun.type, f),
          } ||
          _isOrbital(gun) && gun.flight == null ||
          s.grid.distance(gun.pos, u.pos) > stats.fireRange ||
          !s.spots(gun.owner, u, u.pos)) {
        continue;
      }
      gun.fired = true;
      _shell(gun, u.pos, defensive: true);
    }
  }

  /// Whether troops go aboard and ashore without being told. On patrol the
  /// same ones would travel back and forth forever.
  bool _loadsAlone(Unit u) =>
      rules.carriesTroops(u.type) &&
      u.owner != withoutCargo &&
      s.players[u.owner].autoCargo &&
      (u.order == null || u.order is GoTo || u.order is GoHome);

  /// Whether the ship is not just passing through.
  bool _staysAt(Unit u, int pos) => switch (u.order) {
    GoTo(:final target) => target == pos,
    _ => true,
  };

  /// Takes everyone aboard who has nothing else to do.
  void _loadAll(Unit ship) {
    for (final u in s.unitsAt(ship.pos).toList()) {
      // Missiles are of more use where they can take off.
      if (u.order == null && !u.stays && !_isOrbital(u) && s.canHost(ship, u)) {
        u.host = ship.id;
      }
    }
  }

  Unit? _hostAt(Unit u, int pos) => s.cities.containsKey(pos)
      ? null
      : s
            .unitsAt(pos)
            .where((h) => s.canHost(h, u))
            .where(
              (h) => rules.canLandOn(h.type, s.terrain[pos], s.groundAt(pos)),
            )
            .firstOrNull;

  bool _terrainAllows(Unit u, int pos) => _costFor(u, pos) != null;

  int _costOf(Unit u, int to) => _costFor(u, to) ?? 1;

  /// What [u] needs for the step to [to], null if it cannot take it. Difficult
  /// land can only be entered and left along a road.
  int? _costFor(Unit u, int to) {
    int? without(int pos) =>
        rules.enterCost(u.type, s.terrain[pos], s.groundAt(pos));
    if (s.cities.containsKey(to)) {
      return s.cities[to]!.owner == u.owner ? 1 : without(to);
    }
    final cost = without(to);
    if (s.roads.isEmpty || rules[u.type].domain != Domain.land) return cost;
    final starts = _sheltered(u) || s.roads.contains(u.pos);
    if (s.roads.contains(to)) return cost != null || starts ? 1 : null;
    // Whoever lost the road under them gets out wherever they can.
    return starts && !_sheltered(u) && without(u.pos) == null ? null : cost;
  }

  /// Whoever [u] meets at [pos]. Aircraft pass over submarines down there
  /// without noticing them.
  Iterable<Unit> _met(Unit u, int pos) => u.flight != null
      ? [?s.skyAt(pos)]
      : s
            .unitsAt(pos)
            .where(
              (o) =>
                  o.owner == u.owner ||
                  !rules[o.type].deep ||
                  rules[u.type].domain != Domain.air,
            );

  /// Everybody on board, also inside of others there.
  Iterable<Unit> _aboard(Unit host) sync* {
    for (final u in s.cargoOf(host).toList()) {
      yield u;
      yield* _aboard(u);
    }
  }

  void _relocate(Unit u, int to, Unit? host) {
    final from = u.pos;
    final sawFrom = [
      for (var p = 0; p < s.players.length; p++)
        p == u.owner || s.spots(p, u, from, near: true),
    ];
    u
      ..pos = to
      ..host = host?.id
      ..work = null
      ..worked = 0;
    for (final c in _aboard(u)) {
      c.pos = to;
    }
    for (var p = 0; p < s.players.length; p++) {
      final seesTo = p == u.owner || s.spots(p, u, to, near: true);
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

  int _combat(Unit u) =>
      rules.strength(u.type, u.hp, s.players[u.owner].efficiency.combat);

  int _drain(int player, {int? relief}) => drainOf(
    rules,
    s.unitsOf(player).length,
    _citiesOf(player),
    relief: relief ?? _oilfieldsOf(player).length,
  );

  Iterable<City> _citiesOf(int player) =>
      s.cities.values.where((c) => c.owner == player);

  Iterable<Unit> _oilfieldsOf(int player) =>
      s.unitsOf(player).where((u) => u.type == UnitType.oilfield);

  /// Whoever has to be beaten first: the guests of a fort, in any order.
  Unit _defenderOf(Unit target) {
    if (!rules[target.type].shields) return target;
    final inside = s.cargoOf(target).toList();
    return inside.isEmpty ? target : inside[s.rng.nextInt(inside.length)];
  }

  /// Troops in a fort fight as if from a trench.
  bool _isCovered(Unit u) =>
      u.isDugIn ||
      rules[u.type].capturesCities &&
          (rules[s.units[u.host]?.type ?? u.type].shields);

  void _attackUnit(Unit att, Unit target, {int shift = 0}) {
    final def = rules.canAttack(att.type, target.type)
        ? _defenderOf(target)
        : target;
    if (!rules.canAttack(att.type, def.type)) {
      // Must not give away a submarine the player does not see.
      _reject(
        s.notices(att.owner, def.type, def.pos)
            ? Violation.cannotAttack
            : Violation.impassable,
      );
    }
    if (!rules.canReach(
      att.type,
      def.type,
      aboard:
          !s.cities.containsKey(att.pos) && isAboardShip(rules, s.units, att),
      to: s.terrain[def.pos],
    )) {
      _reject(Violation.cannotAttack);
    }
    final attSpeed = s.speedOf(att), defSpeed = s.speedOf(def);
    att.movesLeft--;
    final chance = rules.hitChanceFor(
      att.type,
      def.type,
      attack: _combat(att),
      defense: _combat(def),
      ground: s.groundAt(def.pos),
      dugIn: _isCovered(def),
      shift: shift + rules.readinessShift(att.readiness, def.readiness),
    );
    final attHp = att.hp, defHp = def.hp;
    while (att.hp > 0 && def.hp > 0) {
      if (s.rng.chance(chance)) {
        def.hp -= rules[att.type].damage;
      } else {
        att.hp -= rules[def.type].damage;
      }
    }
    final won = att.hp > 0;
    // Missiles do not survive a hit either.
    final spent = won && rules[att.type].explodes;
    if (spent) att.hp = 0;
    if (rules.tires) {
      final survivor = won ? att : def, beaten = won ? defHp : attHp;
      survivor.xp += beaten;
      _tire(survivor);
    }
    // Damage may slow the survivor down at once.
    if (won) {
      _slowDown(att, attSpeed);
    } else {
      _slowDown(def, defSpeed);
    }
    final pos = def.pos;
    final event = Combat(
      pos: pos,
      attackerOwner: att.owner,
      attacker: att.type,
      defenderOwner: def.owner,
      defender: def.type,
      attackerWon: won,
      survivorHp: won ? att.hp : def.hp,
      survivorDamage: won ? attHp - att.hp : defHp - def.hp,
    );
    for (var p = 0; p < s.players.length; p++) {
      if (p == att.owner ||
          p == def.owner ||
          s.spots(p, def, pos, near: true)) {
        _tell(p, event);
        _forget(p, won ? def : att);
      }
    }
    _destroy(won ? def : att);
    if (spent) _destroy(att);
    _dropExcess(won ? att : def);
    if (won &&
        !spent &&
        !s.cities.containsKey(pos) &&
        _terrainAllows(att, pos) &&
        _met(att, pos).isEmpty) {
      _relocate(att, pos, null);
      _strikeMine(att);
      if (s.units.containsKey(att.id)) _answer(att);
    }
    look();
  }

  /// Takes away the moves [u] lost since its speed was [before].
  void _slowDown(Unit u, int before) {
    final left = u.movesLeft - (before - s.speedOf(u));
    u.movesLeft = left > 0 ? left : 0;
  }

  void _attackCity(Unit att, City city) {
    final stats = rules[att.type];
    final previous = city.owner;
    if (!stats.capturesCities && (!stats.bombsCities || previous == null)) {
      _reject(Violation.cannotAttack);
    }
    if (stats.capturesCities) {
      if (_guardOf(city) case final guard?) {
        return _attackUnit(att, guard, shift: _siegeShift(city));
      }
    }
    att.movesLeft--;
    var result = CityAttackResult.repelled;
    if (stats.capturesCities) {
      final whole = att.hp == stats.hp;
      // Damage only counts from the next battle on.
      final chance = rules.captureChanceFor(
        _combat(att),
        shift: _siegeShift(city),
      );
      var won = false;
      while (!won && att.hp > 0) {
        won = s.rng.chance(chance);
        if (!won) att.hp--;
      }
      if (won) {
        result = CityAttackResult.captured;
        for (final u in s.unitsAt(city.pos).toList()) {
          _lose(u, LossReason.lostInCity);
        }
        city
          ..owner = att.owner
          ..production = null
          ..progress = 0
          ..repeat = false
          ..rallyPoint = null
          ..keeps = false
          ..airRoute = null
          ..saves = false
          ..supplyRoute = null
          ..former = null
          ..drain = 100
          ..resting = false
          ..encircled = 0;
        if (rules.citiesDiffer) {
          _damage(city, 100 - RuleSet.capturedCity);
        }
        for (final c in s.cities.values) {
          if (c.airRoute == city.pos) c.airRoute = null;
        }
        _endSupplyRoutes(city.pos);
        // The loser may have no unit nearby to see it.
        if (previous != null) {
          s.players[previous].knownCities[city.pos] = att.owner;
        }
      }
      // Win or lose, the attackers are used up.
      final intact = won && whole && att.hp == stats.hp;
      _destroy(att);
      // The crew of a tank without a scratch stays as an army.
      if (intact && stats.wheels) {
        final id =
            s.players[att.owner].nextUnit++ * GameState.maxPlayers + att.owner;
        s.units[id] = Unit(
          id: id,
          owner: att.owner,
          type: UnitType.army,
          pos: city.pos,
          hp: rules[UnitType.army].hp,
          movesLeft: 0,
        );
      }
    } else if (_bomb(att, city) case final hit?) {
      result = hit;
      _tire(att);
    } else {
      _destroy(att);
    }
    final event = CityAttacked(city.pos, att.owner, att.type, previous, result);
    for (var p = 0; p < s.players.length; p++) {
      if (p == att.owner || p == previous || s.sees(p, city.pos, near: true)) {
        _tell(p, event);
        if (!s.units.containsKey(att.id)) _forget(p, att);
      }
    }
    look();
  }

  /// Who has to be beaten before [city] can be taken: the best of the troops in
  /// a capital. All other cities are only as strong as their walls.
  Unit? _guardOf(City city) {
    final owner = city.owner;
    if (owner == null || s.players[owner].capital != city.pos) return null;
    Unit? best;
    for (final u in s.unitsAt(city.pos)) {
      if (!rules[u.type].capturesCities) continue;
      if (best == null ||
          u.hp > best.hp ||
          u.hp == best.hp && _combat(u) > _combat(best)) {
        best = u;
      }
    }
    return best;
  }

  /// What a bomb or shell does to a foreign city, or null if it misses.
  CityAttackResult? _bomb(Unit att, City city) {
    if (!s.rng.chance(rules.bombChanceFor(_combat(att)))) return null;
    final targets = s.unitsAt(city.pos).toList();
    if (targets.isNotEmpty && s.rng.chance(rules.bombHitsUnitChance)) {
      _lose(targets[s.rng.nextInt(targets.length)], LossReason.lostInCity);
      return CityAttackResult.unitDestroyed;
    }
    city.progress = 0;
    if (rules[att.type].wrecksCities) _damage(city, RuleSet.bombDamage);
    if (rules[att.type].explodes) _damage(city, RuleSet.missileDamage);
    return CityAttackResult.productionReset;
  }

  /// Takes [percent] of its efficiency away from a city.
  void _damage(City city, int percent) {
    final left = city.efficiency * (100 - percent) ~/ 100;
    city.efficiency = left < RuleSet.minCity ? RuleSet.minCity : left;
  }

  /// [player] saw the end of [u] and need not look for it any more.
  void _forget(int player, Unit u) =>
      s.players[player].sightings.removeWhere((_, e) => e.unit == u.id);

  /// Removes a unit beaten in combat. Its cargo is lost with it.
  void _destroy(Unit u) {
    s.units.remove(u.id);
    for (final c in s.cargoOf(u).toList()) {
      _lose(c, LossReason.lostWithShip);
    }
  }

  /// A damaged ship cannot keep everyone. In a city they just go ashore.
  void _dropExcess(Unit ship) {
    var room = s.capacityOf(ship);
    for (final c in s.cargoOf(ship).toList()) {
      room -= rules[c.type].weight + s.loadOf(c);
      if (room >= 0) continue;
      if (s.cities.containsKey(ship.pos)) {
        c.host = null;
      } else {
        _lose(c, LossReason.shipDamaged);
      }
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
      if (u != null && u.order is! Loading && u.order is! Escort) _runOrder(u);
    }
    _runEscorts(player);
    // Last, so that they find everyone who has just arrived.
    _runLoading(player);
  }

  /// Escorts follow once the others have moved, the front ones first.
  void _runEscorts(int player) {
    int depth(Unit u) {
      var n = 0;
      for (Unit? next = u; next?.order is Escort; next = _escortedBy(next!)) {
        n++;
      }
      return n;
    }

    final escorts = [
      for (final u in s.unitsOf(player))
        if (u.order is Escort) (depth(u), u.id),
    ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    for (final (_, id) in escorts) {
      if (s.units[id] case final u? when u.order is Escort) _runOrder(u);
    }
  }

  void _runLoading(int player) {
    for (final id in [for (final u in s.unitsOf(player)) u.id]) {
      final u = s.units[id];
      if (u != null && u.order is Loading) _runOrder(u);
    }
  }

  /// Takes aboard idle units in reach. Those next to [ship] need a move.
  void _load(Unit ship) {
    for (final u in s.unitsOf(ship.owner).toList()) {
      // An enemy may have come into sight.
      if (ship.order is! Loading) return;
      if (u.order != null ||
          u.host != null ||
          u.stays ||
          _isOrbital(u) ||
          s.grid.distance(u.pos, ship.pos) > 1 ||
          !s.canHost(ship, u)) {
        continue;
      }
      if (u.pos != ship.pos) {
        if (!s.cities.containsKey(ship.pos) &&
            _hostAt(u, ship.pos)?.id != ship.id) {
          continue;
        }
        final towed = rules[u.type].towed;
        if (towed ? u.fired : u.movesLeft < 1) continue;
        _step(u, ship.pos);
        if (towed) u.fired = true;
      }
      u.host = ship.id;
    }
    if (ship.order is Loading && s.loadOf(ship) >= s.capacityOf(ship)) {
      _halt(ship, HaltReason.loaded);
    }
  }

  /// Whether a player's turn is ending: whoever stops now loses the rest of
  /// the moves.
  bool _ending = false;

  void _halt(Unit u, HaltReason reason) {
    final flees = _ending && _cannotWait(u);
    // Without a way to the ship, asking every turn would not help.
    if (reason == HaltReason.enemySighted ||
        reason == HaltReason.cityDiscovered) {
      _interrupt(u);
    }
    u.order = flees ? const GoHome() : null;
    // What came into sight is reported anyway.
    if (flees &&
        (reason == HaltReason.enemySighted ||
            reason == HaltReason.cityDiscovered)) {
      return;
    }
    _tell(u.owner, OrderHalted(u.id, u.pos, reason));
  }

  /// Whether an aircraft can still get home, but not if it stays here for the
  /// rest of the turn.
  bool _cannotWait(Unit u) {
    final fuel = u.fuel;
    if (fuel == null || u.movesLeft == 0 || _isOrbital(u) || s.isLanded(u)) {
      return false;
    }
    final planner = _plannerFor(u);
    if (planner.routeHome(u) == null) return false;
    final later = u.clone()
      ..fuel = fuel - 1
      ..movesLeft = rules[u.type].speed;
    return planner.routeHome(later) == null;
  }

  void _runOrder(Unit u) {
    final before = u.order;
    _followOrder(u);
    // It has just turned back and must not lose any time.
    if (_ending && before is! GoHome && u.order is GoHome) _followOrder(u);
  }

  void _followOrder(Unit u) {
    if (u.order is Loading) return _load(u);
    if (u.order is Escort && _escortedBy(u) == null) {
      return _halt(u, HaltReason.escortedLost);
    }
    while (u.movesLeft > 0) {
      final int next;
      switch (u.order) {
        case null || Sentry() || DigIn() || Loading() || Construct():
          return;
        case RoadTo(:final target):
          if (_wantsRoad(u)) return;
          if (target == u.pos) {
            _arrived(u);
            continue;
          }
          final path = _plannerFor(u).route(u, target);
          if (path == null) return _halt(u, HaltReason.noRoute);
          next = path.first;
        case Explore():
          final planner = _plannerFor(u);
          final (:path, :target, :via) = planner.explore(u);
          u.order = Explore(target, via);
          if (path == null) {
            // Aircraft wait at home. In the air, home is out of reach.
            final lost = u.fuel != null && !_isOrbital(u) && !planner.isHome(u);
            return _halt(
              u,
              lost ? HaltReason.noRoute : HaltReason.nothingToExplore,
            );
          }
          if (path.isEmpty) return; // Gets fuel at the end of the turn.
          next = path.first;
        case Gather():
          final aim = _plannerFor(u).gather(u, s.players[u.owner].areas);
          if (aim == null) return _halt(u, HaltReason.noRoom);
          u.order = Gather(aim.spot);
          if (aim.path.isEmpty) return _gathered(u);
          next = aim.path.first;
        case Escort():
          final path = _plannerFor(u).routeToShip(u, _escortedBy(u)!);
          if (path == null) return _halt(u, HaltReason.noRoute);
          if (path.isEmpty) return;
          next = path.first;
        case GoHome():
          final path = _plannerFor(u).routeHome(u);
          if (path == null) return _halt(u, HaltReason.noRoute);
          next = path.first;
        case GoTo(:final target) || Patrol(:final target):
          if (target == u.pos) {
            _arrived(u);
            continue;
          }
          final path = _plannerFor(u).route(u, target);
          if (path == null) return _halt(u, HaltReason.noRoute);
          next = path.first;
      }
      // Explorers have planned their way back.
      if ((u.order is! Explore || _isOrbital(u)) && _strandsAircraft(u, next)) {
        return _halt(u, HaltReason.lowFuel);
      }

      // An enemy the player did not know about, such as a submarine.
      final hidden = _met(u, next).where((o) => o.owner != u.owner);
      if (hidden.isNotEmpty) {
        final e = hidden.first;
        _tell(u.owner, EnemySighted(e.owner, e.type, next));
        return _halt(u, HaltReason.enemySighted);
      }
      try {
        _step(u, next);
      } on _Reject catch (e) {
        // The road is gone.
        if (e.reason == Violation.impassable) {
          return _halt(u, HaltReason.noRoute);
        }
        return; // Blocked by an own unit: wait and try again next turn.
      }
      if (!s.units.containsKey(u.id)) return; // Shot down on the way.
      if (u.order case GoTo(:final target) || Patrol(:final target)
          when target == u.pos) {
        _arrived(u);
      }
      if (u.order case Gather(:final spot) when spot == u.pos) _gathered(u);
      if (u.order is GoHome && _plannerFor(u).isHome(u)) u.order = null;
    }
  }

  void _arrived(Unit u) {
    u.order = switch (u.order) {
      Patrol(:final target, :final back) => Patrol(back, target),
      _ => null,
    };
  }

  /// Waits with the others from now on.
  void _gathered(Unit u) {
    u.order = const Sentry();
    final planner = _plannerFor(u);
    final domain = rules[u.type].domain;
    for (final area in s.players[u.owner].areas) {
      final calls = area.calls;
      if (calls == null || !area.takes(domain)) continue;
      if (!area.covers(s.grid, u.pos)) continue;
      final there = planner
          .gatheredIn(area)
          .where((o) => rules[o.type].domain == domain)
          .length;
      if (there == calls) {
        _tell(
          u.owner,
          AreaReady(area.id, area.center, there, ships: domain == Domain.sea),
        );
      }
    }
  }

  RoutePlanner _plannerFor(Unit u) {
    final me = s.players[u.owner];
    return RoutePlanner(
      rules: rules,
      grid: s.grid,
      player: u.owner,
      terrainAt: (pos) => me.explored[pos] == 1 ? s.terrain[pos] : null,
      groundAt: s.groundAt,
      knownCities: me.knownCities,
      contacts: s.contactsOf(u.owner),
      roads: me.roads,
      mines: me.mines,
      units: s.unitsOf(u.owner).toList(),
      sky: me.sky.keys.toSet(),
    );
  }

  /// Whether a step to [next] gives up the last chance to land safely.
  bool _strandsAircraft(Unit u, int next) {
    final fuel = u.fuel;
    if (fuel == null) return false;
    // The last move is for coming down.
    if (_isOrbital(u)) return fuel == 1 && u.movesLeft == 1;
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
      // News are only what happens close by, even if everything is in sight.
      final near = s.sight == Sight.all ? s.visionOf(p, near: true) : vision;
      final seen = <int, Unit>{
        for (final u in s.units.values)
          if (u.owner != p &&
              u.host == null &&
              u.flight == null &&
              !rules[u.type].deep &&
              vision[u.pos] & _neededFor(u.type, u.pos) != 0)
            u.pos: u,
      };
      // Whoever is in sight is no longer where they were seen before. Games
      // from before 0.4.2 do not know who it was and forget these places.
      final present = {
        for (final u in seen.values)
          if (!s.cities.containsKey(u.pos)) u.id,
      };
      me.sightings.removeWhere(
        (pos, e) =>
            vision[pos] == 0 && (e.unit == null || present.contains(e.unit)),
      );
      for (var pos = 0; pos < vision.length; pos++) {
        if (vision[pos] == 0) continue;
        me.explored[pos] = 1;
        final city = s.cities[pos];
        if (city != null) {
          if (!me.knownCities.containsKey(pos)) {
            if (city.owner != p) {
              _tell(p, CityDiscovered(pos, city.owner));
              _haltNear(p, pos, HaltReason.cityDiscovered);
            }
          }
          if (me.knownCities[pos] != city.owner) me.scouted.remove(pos);
          me.knownCities[pos] = city.owner;
        }
        // Units inside foreign cities stay hidden.
        final enemy = city == null ? seen[pos] : null;
        final before = me.sightings[pos];
        if (enemy == null) {
          me.sightings.remove(pos);
          continue;
        }
        me.sightings[pos] = Sighting(
          enemy.owner,
          enemy.type,
          s.turn,
          unit: enemy.id,
          dugIn: enemy.isDugIn,
        );
        if (before?.owner == enemy.owner && before?.type == enemy.type) {
          continue;
        }
        if (near[pos] == 0) continue;
        _tell(p, EnemySighted(enemy.owner, enemy.type, pos));
        _haltNear(p, pos, HaltReason.enemySighted, by: enemy.type);
      }
      if (rules.has(UnitType.scoutSatellite)) _watchSky(p);
      _scout(p);
      if (rules.builds) _survey(p, vision);
    }
  }

  /// The bit of [GameState.visionOf] it takes to notice a unit of [type].
  int _neededFor(UnitType type, int pos) => rules[type].stealth
      ? GameState.seesStealth
      : s.isHidden(type, pos)
      ? GameState.seesHidden
      : rules[type].domain == Domain.air
      ? GameState.seesAir
      : GameState.seesField;

  /// Notes the satellites and missiles in sight.
  void _watchSky(int player) {
    final me = s.players[player];
    final before = {for (final e in me.sky.values) (e.unit, e.reentry)};
    me.sky.clear();
    for (final u in s.units.values) {
      if (u.owner == player || u.flight == null || !s.spots(player, u, u.pos)) {
        continue;
      }
      final reentry = u.flight == Flight.reentry;
      me.sky[u.pos] = Sighting(
        u.owner,
        u.type,
        s.turn,
        unit: u.id,
        reentry: reentry,
      );
      if (before.contains((u.id, reentry)) ||
          !s.spots(player, u, u.pos, near: true)) {
        continue;
      }
      _tell(player, EnemySighted(u.owner, u.type, u.pos));
    }
  }

  /// Notes the roads in sight and the mines next to engineers.
  void _survey(int player, Uint8List vision) {
    final me = s.players[player];
    me.roads.removeWhere((pos) => vision[pos] > 0 && !s.roads.contains(pos));
    me.roads.addAll(s.roads.where((pos) => vision[pos] > 0));
    for (final u in s.unitsOf(player)) {
      if (!rules[u.type].engineers) continue;
      for (final pos in s.grid.within(u.pos, 1)) {
        s.mines.containsKey(pos) ? me.mines.add(pos) : me.mines.remove(pos);
      }
    }
  }

  /// Units of [player] that see [pos] themselves wait for new orders.
  void _haltNear(int player, int pos, HaltReason reason, {UnitType? by}) {
    final air = by != null && rules[by].domain == Domain.air;
    bool sees(Unit u) =>
        (!air || rules[u.type].seesAircraft) &&
        s.grid.distance(u.pos, pos) <= s.sightOf(u);
    final escorted = {for (final u in s.unitsOf(player)) u.id: ?_escortedBy(u)};
    for (final u in s.unitsOf(player).toList()) {
      // Aircraft cannot take a city, so they go on exploring.
      if (reason == HaltReason.cityDiscovered &&
          u.order is Explore &&
          rules[u.type].domain == Domain.air) {
        continue;
      }
      if (u.order != null &&
          !u.isDugIn &&
          u.host == null &&
          // From up there somebody is always in sight.
          u.flight == null &&
          // An escort looks after its ship as well.
          (sees(u) ||
              by != null &&
                  (escorted[u.id] != null && sees(escorted[u.id]!)))) {
        _halt(u, reason);
      }
    }
  }

  /// Notes what foreign cities next to the aircraft of [player] build.
  void _scout(int player) {
    for (final u in s.unitsOf(player)) {
      if (u.host != null || !rules[u.type].scoutsCities) continue;
      for (final pos in s.grid.neighbors(u.pos)) {
        final city = s.cities[pos];
        if (city?.owner == null || city!.owner == player) continue;
        s.players[player].scouted[pos] = ScoutReport(city.production, s.turn);
      }
    }
  }

  // ------------------------------------------------------------------- Turns

  /// Ends the turn of [player]. Without [asked], they had no chance to decide
  /// about escorts that have stopped, and will be asked in the next one.
  void _finishTurn(int player, {bool asked = true}) {
    if (asked) _resumeEscorts(player);
    for (final c in s.cities.values) {
      if (c.owner == player) c.former = null;
    }
    _ending = true;
    _runOrders(player);
    _ending = false;
    for (final u in s.unitsOf(player).toList()) {
      if (u.fuel != null) _landOrBurnFuel(u);
    }
    look();
    _checkSurvival();
  }

  /// Limits how long a player can be away, and keeps players who all wait for
  /// something to happen from waiting forever.
  static const _maxSkipped = 20;

  /// Whether nobody needs to ask [player] for anything this turn. If [moved],
  /// the orders have been carried out already.
  bool _canSkip(int player, {bool moved = false}) {
    final me = s.players[player];
    if (me.news || me.skipped >= _maxSkipped) return false;
    if (s.cities.values.any((c) => c.owner == player && c.isIdle)) {
      return false;
    }
    final units = s.unitsOf(player);
    if (units.isEmpty) return me.untilEvent || s.skipIdle;
    // Cargo travels with its ship and needs no order of its own.
    return me.untilEvent &&
        units.every(
          (u) =>
              u.host != null ||
              rules[u.type].isBuilding ||
              (u.order != null &&
                  (!_falling(u) || !moved && _plannerFor(u).landsAlone(u))),
        );
  }

  /// Whether [player] waits for something to happen, and it did, but there is
  /// nothing left to do about it before the next turn. Then the wait ends
  /// there, with all moves to spend. What happened is in [events] from number
  /// [from] on.
  bool _isTooLate(int player, int from) {
    if (!s.players[player].untilEvent) return false;
    final able = <Unit>[];
    for (final u in s.unitsOf(player)) {
      if (u.movesLeft < 1 || rules[u.type].isBuilding) continue;
      final host = s.units[u.host];
      // Those on board wait for their ship to stop.
      if (host == null ? u.order == null : host.order == null) return false;
      if (host != null) continue;
      if (_falling(u)) return false;
      able.add(u);
    }
    for (final e in events[player].skip(from)) {
      switch (e) {
        case UnitMoved() || CityDiscovered() || AreaReady() || OrderHalted():
          break;
        case EnemySighted(:final type, :final pos):
          final enemy = rules[type];
          bool near(Unit u) =>
              s.grid.distance(u.pos, pos) <=
              [
                u.movesLeft,
                rules[u.type].fireRange,
                enemy.speed,
                enemy.fireRange,
              ].reduce((a, b) => a > b ? a : b);
          if (able.any(near)) return false;
        case _:
          return false;
      }
    }
    return true;
  }

  /// Whether an aircraft crashes unless it lands this turn.
  bool _falling(Unit u) =>
      u.fuel == 1 &&
      (u.flight != null || s.cities[u.pos]?.owner != u.owner && !s.isLanded(u));

  /// Plays the turn of [player] without them if possible. Returns whether the
  /// next player is up.
  bool _playedAlone(int player) {
    final me = s.players[player];
    if (_canSkip(player)) {
      final told = events[player].length;
      _runOrders(player);
      if (_canSkip(player, moved: true) || _isTooLate(player, told)) {
        me.skipped++;
        _finishTurn(player, asked: false);
        return s.winner == null && s.currentPlayer == player;
      }
    }
    if (me.skipped > 0) _tell(player, TurnsSkipped(me.skipped));
    me
      ..skipped = 0
      ..untilEvent = false;
    return false;
  }

  void _landOrBurnFuel(Unit u) {
    if (_isOrbital(u)) {
      if (u.flight == null) return;
      u.fuel = u.fuel! - 1;
      if (u.fuel! <= 0) _lose(u, LossReason.outOfFuel);
      return;
    }
    bool isBase(int pos) => s.cities[pos]?.owner == u.owner;
    if (u.host == null && !isBase(u.pos) && _met(u, u.pos).length > 1) {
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
      // Whoever has just landed flies on. Those who stayed want to.
      final route = u.host == null ? s.cities[u.pos]?.airRoute : null;
      if (route != null &&
          u.order == null &&
          u.movesLeft < rules[u.type].speed) {
        u.order = GoTo(route);
      }
      return;
    }
    if (s.isLanded(u)) return;
    u.fuel = u.fuel! - 1;
    if (u.fuel! <= 0) _lose(u, LossReason.outOfFuel);
  }

  void _nextPlayer() {
    do {
      do {
        s.currentPlayer++;
        if (s.currentPlayer == s.players.length) {
          s.currentPlayer = 0;
          s.turn++;
          s.history = [...s.history, Frame.of(s)];
        }
      } while (!s.players[s.currentPlayer].alive);
      _tellAll(TurnStarted(s.currentPlayer, s.turn));
      _beginTurn(s.currentPlayer);
    } while (_playedAlone(s.currentPlayer));
  }

  /// Whether the capital of [player] is cut off when their turn [begins] or
  /// ends. So they always have a turn to break the siege, and the others one
  /// to take up their places.
  void _checkSiege(int player, {required bool begins}) {
    final city = s.cities[s.players[player].capital];
    if (!rules.hasSieges || city == null || city.owner != player) return;
    final was = city.encircled;
    if (!s.ringAround(city.pos).isClosed) {
      if (was == 0) return;
      city.encircled = 0;
      return _tellSiege(city, SiegeStage.broken);
    }
    if (!begins) return;
    city.encircled++;
    if (was == 0) _tellSiege(city, SiegeStage.begun);
    if (city.encircled == RuleSet.siegeTurns) {
      _tellSiege(city, SiegeStage.starving);
    }
    if (city.encircled > RuleSet.siegeTurns) {
      if (_guardOf(city) case final guard?) _lose(guard, LossReason.starved);
    }
  }

  void _tellSiege(City city, SiegeStage stage) {
    final event = SiegeChanged(city.pos, city.owner!, stage);
    for (var p = 0; p < s.players.length; p++) {
      if (p == city.owner || s.sees(p, city.pos, near: true)) _tell(p, event);
    }
  }

  /// What a siege does to the chances of whoever attacks [city].
  int _siegeShift(City city) {
    final owner = city.owner;
    return rules.hasSieges &&
            owner != null &&
            s.players[owner].capital == city.pos &&
            s.ringAround(city.pos).isPossible
        ? RuleSet.siegeShift(city.encircled)
        : 0;
  }

  void _beginTurn(int player) {
    _checkSiege(player, begins: true);
    for (final u in s.units.values) {
      if (u.owner != player && rules[u.type].firesBack) {
        // Whoever moved or fired in the own turn is not ready.
        u.fired = u.movesLeft < s.speedOf(u);
      }
    }
    if (rules.builds) s.unitsOf(player).toList().forEach(_work);
    for (final u in s.unitsOf(player)) {
      final stats = rules[u.type];
      // Whoever digs in or stays in the trench rests as well.
      final rested = !u.fired && (u.isDugIn || u.movesLeft >= s.speedOf(u));
      if (rules.tires && rested && u.readiness < RuleSet.maxReadiness(u.xp)) {
        u.readiness++;
      }
      final docked =
          stats.domain == Domain.sea &&
          rules[s.units[u.host]?.type ?? u.type].repairsShips;
      if (rested &&
          u.hp < stats.hp &&
          (docked || s.cities.containsKey(u.pos))) {
        final hp = u.hp + rules.repairPerTurn;
        u.hp = hp > stats.hp ? stats.hp : hp;
        if (u.hp == stats.hp && u.order is Sentry) {
          _halt(u, HaltReason.repaired);
        }
      }
      u
        ..movesLeft = s.speedOf(u)
        ..stays = false
        ..fired = false;
    }
    // In the first round there was no time to build anything yet.
    if (s.turn > 1) {
      // Before anything is finished, so the new units do not count yet.
      final fields = rules.hasEconomy ? _runEconomy(player) : 0;
      final spent = rules.hasEconomy ? _relieve(player, fields) : 0;
      final drain = _drain(player, relief: fields + spent);
      for (final c in s.cities.values) {
        if (c.owner == player && c.encircled == 0) {
          _produce(c, player, drain);
        }
      }
      if (rules.hasEconomy) {
        final hurried = _hurry(player);
        if (spent + hurried > 0) {
          _tell(player, SupplyUsed(relief: spent, hurried: hurried));
        }
        _sendOn(player);
      }
    }
    look();
    // New units may be all a ship is waiting for.
    _runLoading(player);
  }

  /// A city without production recovers.
  void _recover(City c, int player) {
    if (!rules.citiesDiffer ||
        c.efficiency >= RuleSet.maxCity ||
        s.turn % RuleSet.recoveryTime(c.efficiency) != 0) {
      return;
    }
    c.efficiency++;
    // Time to think about it again.
    if (c.resting &&
        (c.efficiency == RuleSet.fullCity || c.efficiency == RuleSet.maxCity)) {
      c.resting = false;
      _tell(player, CityRecovered(c.pos, c.efficiency));
    }
  }

  int _timeFor(City c, UnitType type) => rules.buildTime(
    type,
    repeat: c.repeat,
    production: s.players[c.owner!].efficiency.production,
    city: c.efficiency,
    specialty: c.specialty,
    drain: c.drain,
  );

  void _produce(City c, int player, int drain) {
    final type = c.production;
    if (type == null) return _recover(c, player);
    if (drain < c.drain) c.drain = drain;
    c.progress++;
    if (c.progress < _timeFor(c, type)) return;
    final stats = rules[type];
    if (stats.goods) {
      c
        ..supply += 1
        ..progress = 0
        ..repeat = rules.fasterRepeats
        ..drain = drain;
      return;
    }
    final to = switch (c.airRoute) {
      final route? when stats.domain == Domain.air => route,
      _ => c.rallyPoint,
    };
    // Ids are counted per player, so they reveal nothing about others.
    final id = s.players[player].nextUnit++ * GameState.maxPlayers + player;
    final unit = s.units[id] = Unit(
      id: id,
      owner: player,
      type: type,
      pos: c.pos,
      hp: stats.hp,
      movesLeft: stats.speed,
      fuel: stats.fuel,
      order: to == null || stats.towed || stats.domain == Domain.orbit
          ? null
          : GoTo(to),
    );
    // Nobody is sent away without knowing where to.
    if (unit.order == null && !c.keeps) {
      final aim = _plannerFor(unit).gather(unit, s.players[player].areas);
      if (aim != null) unit.order = Gather(aim.spot);
    }
    c
      ..progress = 0
      ..repeat = rules.fasterRepeats
      ..drain = drain;
    _tell(player, UnitBuilt(id, type, c.pos));
  }

  // ----------------------------------------------------------------- Economy

  /// Brings in supplies and lets the oil fields work. Returns how many of them
  /// support units instead, because there are too many.
  int _runEconomy(int player) {
    final me = s.players[player];
    final open = <Delivery>[];
    for (final d in me.deliveries) {
      final city = s.cities[d.to];
      if (city == null || city.owner != player) {
        _tell(player, SuppliesLost(d.to, d.amount));
      } else if (d.turn <= s.turn) {
        city.supply += d.amount;
      } else {
        open.add(d);
      }
    }
    me.deliveries = open;
    for (final c in _citiesOf(player)) {
      c.supply += c.scrap ~/ RuleSet.scrapPerSupply;
      c.scrap %= RuleSet.scrapPerSupply;
    }
    // Those already at it go on, then those who lose the least.
    final fields = _oilfieldsOf(player).toList()
      ..sort((a, b) {
        if (a.relieves != b.relieves) return a.relieves ? -1 : 1;
        return a.pumped != b.pumped ? a.pumped - b.pumped : a.id - b.id;
      });
    final needed = _reliefNeeded(player, 0);
    final first = rules.buildTime(UnitType.supply, repeat: false);
    final next = rules.buildTime(UnitType.supply, repeat: true);
    for (final (i, u) in fields.indexed) {
      u.relieves = i < needed;
      if (u.relieves) {
        u.pumped = 0;
        continue;
      }
      if (++u.pumped < first) continue;
      u.pumped = first - next;
      final to =
          u.supplyRoute ??
          nearestOf(s.grid, u.pos, _citiesOf(player).map((c) => c.pos));
      if (to != null) _send(player, u.pos, to, 1);
    }
    return needed < fields.length ? needed : fields.length;
  }

  /// How many more cities without production it takes to support all units.
  int _reliefNeeded(int player, int relief) {
    final units = s.unitsOf(player).length;
    final cities = _citiesOf(player).toList();
    final missing = units - freeUnitsOf(rules, cities, relief: relief);
    final each =
        freeUnitsOf(rules, cities, relief: relief + 1) -
        freeUnitsOf(rules, cities, relief: relief);
    return missing <= 0 ? 0 : (missing + each - 1) ~/ each;
  }

  /// Spends supplies if there are too many units even with the help of
  /// [fields] oil fields, and it makes a difference. Returns how many.
  int _relieve(int player, int fields) {
    final helps = _citiesOf(player).any(
      (c) =>
          c.production != null &&
          (c.drain > 100 || c.progress + 1 >= _timeFor(c, c.production!)),
    );
    if (!helps) return 0;
    final needed = _reliefNeeded(player, fields);
    var left = needed;
    // First from those who save for it.
    final stores = _citiesOf(player).where((c) => c.supply > 0).toList()
      ..sort((a, b) => a.saves != b.saves ? (a.saves ? -1 : 1) : a.pos - b.pos);
    for (final c in stores) {
      final spent = left < c.supply ? left : c.supply;
      c.supply -= spent;
      left -= spent;
    }
    return needed - left;
  }

  /// Cities build faster with what they have. Returns the turns saved.
  int _hurry(int player) {
    var hurried = 0;
    for (final c in _citiesOf(player)) {
      final type = c.production;
      if (type == null ||
          rules[type].goods ||
          c.encircled > 0 ||
          c.saves ||
          c.supplyRoute != null ||
          c.supply == 0) {
        continue;
      }
      // It always takes at least one more turn.
      final left = _timeFor(c, type) - c.progress - 1;
      final spent = left < c.supply ? left : c.supply;
      if (spent <= 0) continue;
      c
        ..progress += spent
        ..supply -= spent;
      hurried += spent;
    }
    return hurried;
  }

  void _sendOn(int player) {
    for (final c in _citiesOf(player)) {
      if (c.supplyRoute case final to? when c.supply > 0) {
        _send(player, c.pos, to, c.supply);
        c.supply = 0;
      }
    }
  }

  void _send(int player, int from, int to, int amount) {
    final me = s.players[player];
    final far = s.grid.distance(from, to);
    me.deliveries = [
      ...me.deliveries,
      Delivery(
        from: from,
        to: to,
        amount: amount,
        turn: s.turn + (far + RuleSet.supplySpeed - 1) ~/ RuleSet.supplySpeed,
      ),
    ];
  }

  /// Nobody sends anything to [city] any more.
  void _endSupplyRoutes(int city) {
    for (final c in s.cities.values) {
      if (c.supplyRoute == city) c.supplyRoute = null;
    }
    for (final u in s.units.values) {
      if (u.supplyRoute == city) u.supplyRoute = null;
    }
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
      final capital = s.players[p].capital;
      final isBeheaded = capital != null && s.cities[capital]?.owner != p;
      if (!canGoOn || isBeheaded) _eliminate(p);
    }
  }

  void _eliminate(int player) {
    s.players[player]
      ..alive = false
      ..capital = null;
    s.units.removeWhere((_, u) => u.owner == player);
    for (final c in s.cities.values.where((c) => c.owner == player)) {
      c
        ..owner = null
        ..production = null
        ..progress = 0
        ..repeat = false
        ..rallyPoint = null
        ..keeps = false
        ..airRoute = null
        ..saves = false
        ..supplyRoute = null
        ..former = null
        ..drain = 100
        ..resting = false
        ..encircled = 0;
    }
    for (final p in s.players) {
      p.scouted.removeWhere((pos, _) => p.knownCities[pos] == player);
      p.sightings.removeWhere((_, e) => e.owner == player);
      p.sky.removeWhere((_, e) => e.owner == player);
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
