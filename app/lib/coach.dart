import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

import 'game_controller.dart';
import 'session/game_session.dart';
import 'session/guide.dart';

/// Picks the hint that helps right now in a mission with hints.
///
/// What the player already does without help is never explained.
class Coach extends ChangeNotifier {
  Coach(this._controller, this._session, this._guide) {
    _controller.addListener(_update);
    _events = _session.events.listen(_learnFrom);
    _update();
  }

  final GameController _controller;
  final LocalSession _session;
  final Guide _guide;

  late final StreamSubscription<List<GameEvent>> _events;

  /// The hint to show, if any.
  Lesson? lesson;

  /// What the hint is about, for showing it on the map.
  int? place;

  /// The turn in which [lesson] appeared.
  int _since = 0;
  bool _failed = false;

  bool get on => _guide.on;

  RuleSet get rules => _session.view.rules;

  /// The player has read the hint.
  void dismiss() {
    if (lesson case final l?) _guide.done.add(l);
    _session.guideChanged();
  }

  void toggle() {
    _guide.on = !_guide.on;
    _session.guideChanged();
  }

  void _learnFrom(List<GameEvent> events) {
    final view = _session.view;
    for (final e in events) {
      switch (e) {
        case UnitMoved(:final owner, :final type, :final from?)
            when owner == view.player:
          _guide.done.add(Lesson.move);
          if (rules[type].capturesCities && view.terrain[from] == Terrain.sea) {
            _guide.done.add(Lesson.land);
          }
        case CityAttacked(:final attackerOwner, :final attacker, :final city)
            when attackerOwner == view.player:
          if (rules[attacker].capturesCities) {
            _failed = !view.ownCities.containsKey(city);
          } else {
            _guide.done.add(Lesson.scout);
          }
        case Shelled(:final shooterOwner) when shooterOwner == view.player:
          _guide.done.add(
            rules[e.shooter].explodes ? Lesson.strike : Lesson.fire,
          );
        case NuclearStrike(:final owner) when owner == view.player:
          _guide.done.add(Lesson.strike);
        default:
      }
    }
    _update();
  }

  void _update() {
    Lesson? found;
    int? at;
    if (!_session.locked && _session.view.isMyTurn && !_session.isOver) {
      final turn = _session.view.turn;
      if (lesson case Lesson.endTurn || Lesson.fastForward
          when turn != _since) {
        _guide.done.add(lesson!);
      }
      _guide.done.addAll(
        Lesson.values.where((l) => !_guide.done.contains(l) && _known(l)),
      );
      if (_guide.on && _controller.mode == TapMode.normal) {
        for (final l in Lesson.values) {
          if (_guide.done.contains(l)) continue;
          final (applies, pos) = _moment(l);
          if (!applies) continue;
          found = l;
          at = pos;
          break;
        }
      }
    }
    if (found == lesson && at == place) return;
    if (found != lesson) _since = _session.view.turn;
    lesson = found;
    place = at;
    notifyListeners();
  }

  /// Whether the player has done by now what [l] is about.
  bool _known(Lesson l) {
    final view = _session.view;
    final cities = view.ownCities.values;
    final units = view.units.values;
    return switch (l) {
      Lesson.production => cities.any((c) => c.production != null),
      Lesson.endTurn || Lesson.endMoves => view.turn > 1,
      Lesson.journey => units.any((u) => u.order is GoTo),
      Lesson.explore => units.any((u) => u.order is Explore),
      Lesson.capture => cities.length > 1,
      Lesson.captured =>
        cities.length > 1 && cities.every((c) => c.production != null),
      Lesson.sail => units.any(
        (u) =>
            rules[u.type].capturesCities &&
            u.host != null &&
            !view.ownCities.containsKey(u.pos),
      ),
      Lesson.airbase => units.any((u) => u.type == UnitType.airbase),
      Lesson.quality => cities.any((c) => c.resting),
      Lesson.dig => units.any((u) => u.isDugIn),
      Lesson.dive => units.any(
        (u) => rules.depths && u.type == UnitType.submarine,
      ),
      Lesson.construct => units.any(
        (u) => u.order is Construct || u.order is RoadTo,
      ),
      Lesson.oil => units.any((u) => u.type == UnitType.oilfield),
      Lesson.supply => cities.any((c) => c.saves || c.supplyRoute != null),
      Lesson.launch => units.any((u) => u.flight != null),
      Lesson.comeDown => units.any((u) => u.flight == Flight.reentry),
      _ => false,
    };
  }

  /// The capital of somebody else for which [test] is true.
  int? _enemyCapital(bool Function(int pos) test) {
    final view = _session.view;
    return !view.rules.hasSieges
        ? null
        : view.capitals.entries
              .where((c) => c.value != view.player && test(c.key))
              .firstOrNull
              ?.key;
  }

  /// The own capital if [test] is true for what is around it.
  int? _ownCapital(bool Function(SiegeRing ring) test) {
    final view = _session.view;
    final pos = view.ownCapital;
    return view.rules.hasSieges && pos != null && test(view.ringAround(pos))
        ? pos
        : null;
  }

  /// Whether [l] helps right now, and the place it is about.
  (bool, int?) _moment(Lesson l) {
    final view = _session.view;
    final units = view.units.values;
    final selected = _controller.selected;
    int? unit(bool Function(Unit u) test) => units.where(test).firstOrNull?.pos;
    (bool, int?) at(int? pos) => (pos != null, pos);
    // The closest of its kind, if it is not far.
    int? groundNear(Unit u, bool Function(Ground g) test) =>
        nearestOf(view.grid, u.pos, [
          for (var pos = 0; pos < view.grid.size; pos++)
            if (view.grid.distance(u.pos, pos) <= 5 &&
                view.terrain[pos] == Terrain.land &&
                test(view.groundAt(pos)))
              pos,
        ]);
    final enemyCities = [
      for (final c in view.knownCities.entries)
        if (c.value != null && c.value != view.player) c.key,
    ];
    final canExplore = view.terrain.contains(null);
    final idle =
        selected != null && selected.movesLeft > 0 && selected.order == null;
    switch (l) {
      case Lesson.production:
        // In the middle of the map anyway.
        return (view.ownCities.isNotEmpty, null);
      case Lesson.endTurn:
        return (_controller.openIssues == 0, null);
      case Lesson.endMoves:
        return (view.ownCities.isEmpty && _controller.openIssues == 0, null);
      case Lesson.failed:
        return (_failed, null);
      case Lesson.capital:
        return at(
          view.capitals.entries
              .where((c) => c.value == view.player)
              .firstOrNull
              ?.key,
        );
      case Lesson.encircle:
        return at(
          _enemyCapital(
            (pos) =>
                !view.ringAround(pos).isClosed &&
                (view.sieges[pos] ?? 0) < RuleSet.siegeTurns,
          ),
        );
      case Lesson.storm:
        return at(
          _enemyCapital((pos) => (view.sieges[pos] ?? 0) >= RuleSet.siegeTurns),
        );
      case Lesson.besieged:
        return at(_ownCapital((ring) => ring.isClosed));
      case Lesson.harbor:
        return at(
          _ownCapital(
            (ring) =>
                ring.isClosed &&
                units.any((u) => rules.relieves(u.type, Terrain.sea)),
          ),
        );
      case Lesson.garrison:
        // Once somebody is close enough to attack soon.
        return at(
          view.capitals.entries
              .where(
                (c) =>
                    c.value != view.player &&
                    unit(
                          (u) =>
                              rules[u.type].capturesCities &&
                              view.grid.distance(u.pos, c.key) <= 3,
                        ) !=
                        null,
              )
              .firstOrNull
              ?.key,
        );
      case Lesson.land:
        return (
          selected != null && _controller.landable(selected).isNotEmpty,
          null,
        );
      case Lesson.fire:
        return (selected != null && view.canFire(selected), null);
      case Lesson.truck:
        return at(unit((u) => u.type == UnitType.truck));
      case Lesson.drop:
        return at(unit((u) => RuleOption.airborne.units.contains(u.type)));
      case Lesson.dive:
        return at(
          unit(
            (u) =>
                u.type == UnitType.surfacedSub &&
                !view.ownCities.containsKey(u.pos),
          ),
        );
      case Lesson.construct:
        return (idle && _controller.works.isNotEmpty, null);
      case Lesson.oil:
        // The one closest to home.
        final homes = view.ownCities.keys;
        int far(int pos) => switch (nearestOf(view.grid, pos, homes)) {
          final c? => view.grid.distance(c, pos),
          null => view.grid.size,
        };
        final known = view.resources.toList()
          ..sort((a, b) => far(a) != far(b) ? far(a) - far(b) : a - b);
        return at(known.firstOrNull);
      case Lesson.supply:
        return at(
          view.ownCities.values
              .where((c) => rules.hasEconomy && c.supply > 0)
              .firstOrNull
              ?.pos,
        );
      case Lesson.launch:
        return at(unit(view.canLaunch));
      case Lesson.comeDown:
        return at(unit(view.canReenter));
      case Lesson.strike:
        return at(unit((u) => view.strikeFields(u).isNotEmpty));
      case Lesson.tired:
        return at(
          unit(
            (u) =>
                rules.tires &&
                !rules[u.type].isBuilding &&
                u.readiness < RuleSet.startReadiness,
          ),
        );
      case Lesson.dig:
        return (idle && _controller.canDigIn, null);
      case Lesson.fighter:
        return at(unit((u) => u.type == UnitType.fighter));
      case Lesson.scout:
        return at(
          enemyCities
              .where(
                (c) =>
                    unit(
                      (u) =>
                          u.type == UnitType.fighter &&
                          view.grid.distance(u.pos, c) <= 8,
                    ) !=
                    null,
              )
              .firstOrNull,
        );
      case Lesson.submarine:
        return at(unit((u) => u.type == UnitType.submarine));
      case Lesson.destroyer:
        return at(
          rules.has(UnitType.submarine)
              ? unit((u) => u.type == UnitType.destroyer)
              : null,
        );
      case Lesson.carrier:
        return at(unit((u) => u.type == UnitType.carrier));
      case Lesson.tank:
        return at(unit((u) => u.type == UnitType.tank));
      case Lesson.bomber:
        return at(unit((u) => u.type == UnitType.bomber));
      case Lesson.airbase:
        return (
          _controller.canSettle &&
              units.any((u) => rules[u.type].domain == Domain.air),
          null,
        );
      case Lesson.specialty:
        return at(
          view.ownCities.values
              .where((c) => c.specialty != null)
              .firstOrNull
              ?.pos,
        );
      case Lesson.quality:
        return at(
          view.ownCities.values
              .where((c) => c.efficiency < RuleSet.fullCity)
              .firstOrNull
              ?.pos,
        );
      case Lesson.ground:
        return (
          idle &&
              rules.usesGround &&
              rules[selected.type].domain == Domain.land,
          null,
        );
      case Lesson.lookout:
        return at(
          idle && rules.seesFromHills
              ? groundNear(
                  selected,
                  (g) => rules.canStandHigh(selected.type, g),
                )
              : null,
        );
      case Lesson.cover:
        return at(
          idle &&
                  rules.hidesInWoods &&
                  rules[selected.type].domain == Domain.land
              ? groundNear(selected, (g) => g == Ground.forest)
              : null,
        );
      case Lesson.enemy:
        // If the whole map is known, only who comes close is of interest.
        final all = !view.terrain.contains(null);
        return at(
          [...view.contacts, ...enemyCities]
              .where(
                (pos) =>
                    !all ||
                    unit((u) => view.grid.distance(u.pos, pos) <= 3) != null,
              )
              .firstOrNull,
        );
      case Lesson.damaged:
        return at(
          unit(
            (u) =>
                view.rules[u.type].domain == Domain.sea &&
                u.hp < view.rules[u.type].hp &&
                !view.ownCities.containsKey(u.pos),
          ),
        );
      case Lesson.captured:
        return at(
          view.ownCities.length < 2
              ? null
              : view.ownCities.values
                    .where((c) => c.production == null)
                    .firstOrNull
                    ?.pos,
        );
      case Lesson.capture:
        final army = units.where((u) => u.type == UnitType.army).firstOrNull;
        if (army == null) return (false, null);
        final free = [
          for (final c in view.knownCities.entries)
            if (c.value == null) c.key,
        ];
        int far(int pos) => view.grid.distance(army.pos, pos);
        free.sort((a, b) => far(a) - far(b));
        // First things first: how to move at all.
        if (!_guide.done.contains(Lesson.move)) {
          free.removeWhere((pos) => far(pos) > 1);
        }
        return at(
          free
              .take(4)
              .where(
                (pos) => view.grid
                    .neighbors(pos)
                    .any(
                      (n) =>
                          n == army.pos ||
                          view.terrain[n] == Terrain.land &&
                              view.routes.route(army, n) != null,
                    ),
              )
              .firstOrNull,
        );
      case Lesson.sail:
        return at(unit((u) => u.type == UnitType.transport));
      case Lesson.move:
        return (selected != null && selected.movesLeft > 0, null);
      case Lesson.fog:
        return (idle && canExplore, null);
      case Lesson.journey:
        return (idle, null);
      case Lesson.explore:
        return (idle && canExplore, null);
      case Lesson.repeat:
        return at(
          view.ownCities.values
              .where((c) => c.repeat && c.production != null)
              .firstOrNull
              ?.pos,
        );
      case Lesson.next:
        return (_controller.waiting.length > 1, null);
      case Lesson.fastForward:
        return (
          _controller.openIssues == 0 && units.any((u) => u.order != null),
          null,
        );
      case Lesson.units:
        return (units.length > 5, null);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_update);
    _events.cancel();
    super.dispose();
  }
}
