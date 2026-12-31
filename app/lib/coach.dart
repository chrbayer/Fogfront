import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

import 'game_controller.dart';
import 'session/game_session.dart';
import 'session/guide.dart';
import 'session/known_lessons.dart';

/// Picks the hint that helps right now in a guided game.
///
/// What the player already does without help is never explained.
class Coach extends ChangeNotifier {
  Coach(this._controller, this._session, this._guide)
    : _before = {..._guide.done} {
    _controller.addListener(_update);
    _events = _session.events.listen(_learnFrom);
    _update();
  }

  final GameController _controller;
  final LocalSession _session;
  final Guide _guide;

  /// What was done before in this game, maybe long ago. The player may have
  /// chosen to be told again since.
  final Set<Lesson> _before;
  late final StreamSubscription<List<GameEvent>> _events;

  /// The hint to show, if any.
  Lesson? lesson;

  /// What the hint is about, for showing it on the map.
  int? place;

  UnitType? _told;

  /// The turn in which [lesson] appeared.
  int _since = 0;
  bool _failed = false;

  /// Whether a city of the enemy was taken.
  bool _conquered = false;

  bool get on => _guide.on;

  /// Whether a computer moves for the player at the moment.
  bool _away = false;

  /// What to begin with after a computer has moved.
  Lesson? _topic;

  /// A unit the player has never had before, for trying it.
  UnitType? newUnit;

  /// What is still to come in this game.
  List<Lesson> get _open => [
    for (final l in topicsOf(rules))
      if (!_guide.done.contains(l)) l,
  ];

  /// Whether the player may have a computer go on to the next topic.
  bool get canSkip =>
      _guide.skips &&
      _guide.on &&
      !_away &&
      newUnit == null &&
      lesson == null &&
      _session.view.isMyTurn &&
      !_session.locked &&
      !_session.isOver &&
      _open.isNotEmpty;

  /// Whether the game begins with moves of the computer.
  bool get skipsAtOnce => canSkip && _session.view.turn == 1;

  /// Topics that depend on which unit is active.
  static const _aboutActive = {
    Lesson.move,
    Lesson.journey,
    Lesson.explore,
    Lesson.fog,
    Lesson.ground,
    Lesson.fire,
    Lesson.land,
    Lesson.airbase,
    Lesson.dig,
    Lesson.construct,
  };

  /// Lets a computer move until there is something new to learn, or until
  /// [cancelled]. Returns false if nothing came up for a long time.
  Future<bool> skip({
    required void Function(int turn) onTurn,
    required bool Function() cancelled,
  }) async {
    _away = true;
    var found = false;
    try {
      for (var rounds = 0; rounds < _patience; rounds++) {
        if (!await _session.standIn(_wishes) || cancelled()) break;
        onTurn(_session.view.turn);
        if (found = _findTopic()) break;
      }
    } finally {
      // Seen often enough by now.
      _guide.done.add(Lesson.endTurn);
      _guide.byComputer.addAll(
        Lesson.values.where((l) => !_guide.done.contains(l) && _known(l)),
      );
      _away = false;
    }
    if (_session.isOver) return true;
    if (!found) _controller.select(null);
    final about = _controller.selected?.id;
    await _park(about);
    await _controller.startTurn();
    _controller.select(about, led: true);
    _update();
    return found || cancelled();
  }

  /// Rounds without anything new after which the player is asked again.
  static const _patience = 60;

  /// What to build for the topics to come.
  List<UnitType> get _wishes {
    final own = {for (final u in _session.view.units.values) u.type};
    return {
      for (final l in _open)
        if (unitsForTopics[l] case final type? when !own.contains(type)) type,
    }.toList();
  }

  /// Looks for something new and selects the unit it is about.
  bool _findTopic() {
    final view = _session.view;
    final units = [
      for (final u in view.units.values)
        if (view.canAct(u)) u,
    ];
    bool found(Unit? about, Lesson topic) {
      _controller.select(about?.id, led: true);
      _topic = topic;
      if (unitsForTopics[topic] case final type?) _guide.shown.add(type);
      return true;
    }

    for (final l in _open) {
      if (_aboutActive.contains(l)) {
        for (final u in units) {
          _controller.select(u.id, led: true);
          if (_moment(l).$1) return found(u, l);
        }
      } else if (_moment(l) case (true, final pos)) {
        return found(_unitFor(l, pos, units), l);
      }
      // Its lesson may only come once it is where it can be used.
      final type = unitsForTopics[l];
      if (type == null || _guide.shown.contains(type)) continue;
      if (units.where((u) => u.type == type).firstOrNull case final u?) {
        newUnit = type;
        return found(u, l);
      }
    }
    _controller.select(null);
    return false;
  }

  /// Who can do at [pos] what [topic] is about.
  Unit? _unitFor(Lesson topic, int? pos, List<Unit> units) {
    if (pos == null) return null;
    final able = units.where(
      (u) => switch (topic) {
        Lesson.capture => rules[u.type].capturesCities && u.host == null,
        Lesson.scout => u.type == UnitType.fighter,
        _ => u.pos == pos,
      },
    );
    int far(Unit u) => _session.view.grid.distance(u.pos, pos);
    return able.fold(
      null,
      (best, u) => best == null || far(u) < far(best) ? u : best,
    );
  }

  /// Has all units stand guard but [about], so nobody asks for them.
  Future<void> _park(int? about) async {
    final view = _session.view;
    for (final u in view.units.values.toList()) {
      final flies =
          view.rules[u.type].domain != Domain.land &&
          view.rules[u.type].domain != Domain.sea;
      // Whoever flies has to land first.
      if (flies && !view.ownCities.containsKey(u.pos)) continue;
      if (u.id != about && u.order == null && u.host == null) {
        await _session.send(SetOrder(u.id, const Sentry()));
      }
    }
  }

  RuleSet get rules => _session.view.rules;

  /// The player has read the hint.
  void dismiss() {
    if (newUnit != null) {
      newUnit = null;
    } else if (lesson case final l?) {
      _guide.done.add(l);
    }
    _remember();
    _session.guideChanged();
  }

  void _remember() => knownLessons.addAll(_guide.done.difference(_before));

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
        case CityAttacked(
              :final attackerOwner,
              :final attacker,
              :final city,
              :final previousOwner,
            )
            when attackerOwner == view.player:
          if (rules[attacker].capturesCities) {
            _failed = !view.ownCities.containsKey(city);
            _conquered |= !_failed && previousOwner != null;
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
    if (_away) return;
    Lesson? found;
    int? at;
    if (!_session.locked && _session.view.isMyTurn && !_session.isOver) {
      final turn = _session.view.turn;
      if (lesson case Lesson.endTurn || Lesson.fastForward
          when turn != _since) {
        _guide.done.add(lesson!);
      }
      _guide.byComputer.removeWhere((l) => !_known(l));
      _guide.done.addAll(
        Lesson.values.where(
          (l) =>
              !_guide.done.contains(l) &&
              !_guide.byComputer.contains(l) &&
              _known(l),
        ),
      );
      if (_guide.done.contains(_topic)) _topic = null;
      _remember();
      if (_guide.on && _controller.mode == TapMode.normal) {
        for (final l in [?_topic, ...Lesson.values]) {
          if (_guide.done.contains(l)) continue;
          final (applies, pos) = _moment(l);
          if (!applies) continue;
          found = l;
          at = pos;
          break;
        }
      }
    }
    if (found == lesson && at == place && newUnit == _told) return;
    _told = newUnit;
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
      Lesson.ship =>
        units.any((u) => u.type == UnitType.transport) ||
            cities.any((c) => c.production == UnitType.transport),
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

  /// Whether [l] helps right now, and the place it is about.
  (bool, int?) _moment(Lesson l) {
    final view = _session.view;
    final units = view.units.values;
    final selected = _controller.selected;
    int? unit(bool Function(Unit u) test) => units.where(test).firstOrNull?.pos;
    (bool, int?) at(int? pos) => (pos != null, pos);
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
      case Lesson.land:
        return (
          selected != null && _controller.landable(selected).isNotEmpty,
          null,
        );
      case Lesson.graduate:
        // After the last one there is nothing to go on with.
        return (_conquered && rules.plain != RuleSet.all.last, null);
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
      case Lesson.arsenal:
        return at(_builder(rules.has(UnitType.lightArtillery)));
      case Lesson.airborne ||
          Lesson.deepSea ||
          Lesson.building ||
          Lesson.economy ||
          Lesson.missiles ||
          Lesson.nukes:
        return at(
          _builder(
            rules.options.contains(switch (l) {
              Lesson.airborne => RuleOption.airborne,
              Lesson.deepSea => RuleOption.deepSea,
              Lesson.missiles => RuleOption.missiles,
              Lesson.nukes => RuleOption.nukes,
              Lesson.economy => RuleOption.economy,
              _ => RuleOption.building,
            }),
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
      case Lesson.crowd:
        return (view.drain > 100, null);
      case Lesson.ground:
        return (
          idle &&
              rules.usesGround &&
              rules[selected.type].domain == Domain.land,
          null,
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
      case Lesson.ship:
        // By then the own island has little left to offer.
        return at(
          view.ownCities.length < 3
              ? null
              : view.ownCities.keys.where(view.isCoastal).firstOrNull,
        );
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

  /// A city for telling what else can be built, once there are a few.
  int? _builder(bool possible) {
    final cities = _session.view.ownCities;
    return possible && cities.length > 1 ? cities.keys.first : null;
  }

  @override
  void dispose() {
    _controller.removeListener(_update);
    _events.cancel();
    super.dispose();
  }
}
