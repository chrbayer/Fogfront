import 'dart:async';
import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

import 'map/traces.dart';
import 'passages.dart';
import 'session/game_session.dart';
import 'texts.dart';

/// What happens once a [RoutePreview] is confirmed.
enum PlanKind { journey, step, patrol, road, fire, strike, rally, area, group }

/// What the player should know about the fuel for a [RoutePreview].
enum FuelRisk {
  /// Nothing to worry about.
  none,

  /// It gets there, but can neither land nor return.
  noReturn,

  /// The same, and the next step gives up the last chance to land, or it is
  /// gone already.
  lastChance,

  /// It does not even get there.
  tooFar,

  /// A patrol that begins where there is no fuel.
  noRefuel,
}

/// Something the player is looking at before confirming it, mostly a route.
class RoutePreview {
  const RoutePreview(
    this.target,
    this.path,
    this.turns, {
    this.kind = PlanKind.journey,
    this.back,
    this.risk,
  });

  final PlanKind kind;

  /// The way back on a patrol.
  final List<int>? back;

  /// Null if no fuel is needed.
  final FuelRisk? risk;

  /// The field the player tapped.
  final int target;

  /// Where the unit will stop: next to the target if that is hostile.
  int? get destination => path?.lastOrNull;

  /// Null if there is no route.
  final List<int>? path;

  /// Additional turns after the current one.
  final int turns;
}

/// Where the active unit is heading because of its order.
class PlannedRoute {
  const PlannedRoute(this.target, this.path, {this.turns, this.back});

  final int target;

  /// Null if there is no route at the moment.
  final List<int>? path;

  /// Additional turns after the current one, null if it goes on and on.
  final int? turns;

  /// The way from [target] to the other end of a patrol, if any.
  final List<int>? back;
}

/// What the next tap on the map means.
enum TapMode {
  normal,
  patrol,
  rally,
  airRoute,
  escort,

  /// Choosing the field to fire at.
  fire,

  /// Choosing where a road is to end.
  road,

  /// Choosing where a missile is to come down.
  strike,

  /// Choosing the city that supplies go to.
  supply,

  /// Choosing the middle of a rally area.
  area,

  /// Choosing where several units go together.
  group,

  /// Choosing several units for a common order.
  pick,
}

/// Things worth asking about before a turn ends.
typedef TurnWarnings = ({int units, int cities, int fighters});

/// Selection and tap handling on top of a [GameSession].
class GameController extends ChangeNotifier {
  GameController(
    this.session, {
    this.advanceDelay = const Duration(milliseconds: 350),
  }) {
    session.addListener(_sessionChanged);
    _noteTraces();
  }

  final GameSession session;

  /// Pause before the next unit is selected, so the last move can be seen.
  final Duration advanceDelay;

  /// How long the map ignores taps after the next unit was selected by itself.
  /// They were meant for the unit before.
  static const _settleTime = Duration(milliseconds: 250);

  /// Moves the map to a field unless it is in view; set by the map. With
  /// [center] it always moves.
  void Function(int pos, {bool center})? onFocus;

  /// Opens details of an own city; set by the screen.
  void Function(int pos)? onOpenCity;
  void Function(Violation reason)? onRejected;

  /// Shows what is known about a foreign unit or city.
  void Function(int pos)? onInspect;

  /// Shows a fight at its place; set by the map.
  void Function(GameEvent fight)? onStrike;

  /// What a city that was just captured is to build. Null leaves the question
  /// to the player.
  UnitType? Function(City city)? onCaptured;

  /// Lets foreign units move on the map; set by the map.
  void Function(Duration time)? onMarch;

  /// Ways of foreign units that the player has not seen yet, and those shown
  /// right now.
  List<Passage> ahead = const [];
  List<Passage> marching = const [];

  /// From now on, the map shows [passages] where they began.
  void beginMarch(List<Passage> passages) {
    ahead = passages;
    notifyListeners();
  }

  void march(List<Passage> scene, Duration time) {
    ahead = [
      for (final p in ahead)
        if (!marching.contains(p)) p,
    ];
    marching = scene;
    onMarch?.call(time);
    notifyListeners();
  }

  void endMarch() {
    if (ahead.isEmpty && marching.isEmpty) return;
    ahead = marching = const [];
    notifyListeners();
  }

  /// Lets the player choose among several ships on one field.
  Future<int?> Function(List<Unit> ships)? onChooseShip;

  /// The fight that is being shown again. The map draws who fought there.
  GameEvent? replayed;

  /// All fights that are shown again, in order.
  List<GameEvent> _fights = const [];
  GameEvent? _struck;

  /// From now on, the map shows the cities as they were before [fights].
  void beginReplay(List<GameEvent> fights) {
    _fights = fights;
    _struck = null;
    notifyListeners();
  }

  void strike(GameEvent fight) {
    _struck = fight;
    onStrike?.call(fight);
    notifyListeners();
  }

  /// Who holds the city at [pos] on the map. During a replay this must not
  /// give away how the fights will end. [struck] tells whether the outcome of
  /// the current one is already to be seen.
  int? ownerOf(int pos, {bool struck = true}) {
    final now = _fights.indexWhere((e) => identical(e, replayed));
    final seen = struck && identical(_struck, replayed) ? now : now - 1;
    int? owner;
    var changed = false;
    for (final (i, e) in _fights.indexed) {
      if (e
          case CityAttacked(
            :final city,
            :final attackerOwner,
            :final previousOwner,
            result: CityAttackResult.captured,
          )
          when city == pos) {
        if (i > seen) return changed ? owner : previousOwner;
        owner = attackerOwner;
        changed = true;
      }
    }
    return changed ? owner : view.knownCities[pos];
  }

  void aim(GameEvent fight) {
    replayed = fight;
    if (positionOf(fight) case final pos?) onFocus?.call(pos);
    notifyListeners();
  }

  void endReplay() {
    if (replayed == null && _fights.isEmpty) return;
    replayed = null;
    _struck = null;
    _fights = const [];
    notifyListeners();
  }

  int? _selected;

  /// Whether the player was led to the active unit. Only then the next one
  /// follows by itself: whoever chose a unit wants to go on choosing.
  bool _led = false;
  final Set<int> _skipped = {};

  /// Units already shown this turn, the latest at the end.
  final Set<int> _visited = {};

  /// Idle cities the player has been led to and left as they are.
  final Set<int> _seenCities = {};

  /// Ships whose troops are to go ashore one after another.
  final Set<int> _landing = {};
  RoutePreview? preview;
  TapMode mode = TapMode.normal;

  /// The city for which a rally point or an air route is being chosen.
  int? _origin;

  /// The rally area that is being marked, null until its middle is chosen. A
  /// new one has the id -1.
  RallyArea? areaDraft;
  static const _newArea = -1;

  /// The unit that was active before, and whether the player was led to it.
  (int, bool)? _before;

  /// The units that are being sent off together.
  List<int> _group = const [];

  /// Where each of them would go.
  Map<int, int> groupPlan = const {};

  /// The units that are being chosen one by one.
  final Set<int> _picked = {};

  /// Two opposite corners of the frame that is being drawn around units.
  (int, int)? frame;

  /// The city whose rally point is drawn on the map.
  int? rallyShown;

  /// The capital that was tapped last, to show what is around it.
  int? ringShown;

  void showRing(int pos) {
    ringShown = view.rules.hasSieges && view.capitals.containsKey(pos)
        ? pos
        : null;
    notifyListeners();
  }

  /// The capitals around which the map tells open fields from blocked ones:
  /// those of others with a selected unit close by, besieged ones, and the one
  /// that was tapped.
  Iterable<int> get rings => !view.rules.hasSieges
      ? const []
      : view.capitals.keys.where(
          (pos) =>
              pos == ringShown ||
              view.siegeLeft(pos) != null ||
              selected != null &&
                  view.capitals[pos] != view.player &&
                  view.rules[selected!.type].domain != Domain.air &&
                  view.grid.distance(selected!.pos, pos) <= 2,
        );

  /// Whether all air routes are drawn on the map.
  bool airRoutesShown = false;

  /// Whether the map shows where supplies go.
  bool supplyRoutesShown = false;

  /// Called after a rally point was chosen on the map.
  VoidCallback? onRallySet;

  /// Called after an air route was chosen on the map.
  VoidCallback? onAirRouteSet;

  /// Called after a rally area was marked on the map.
  VoidCallback? onAreaSet;

  /// Called if there is no rally area with room for the active unit.
  VoidCallback? onNoRoom;

  /// Opens a rally area; set by the screen.
  void Function(int id)? onOpenArea;
  VoidCallback? onSupplyRouteSet;
  Timer? _advance;
  Timer? _settle;
  bool _wasIdle = true;

  PlayerView get view => session.view;

  (List<GameEvent>, List<Passage>)? _passages;

  /// What the report tells about the ways of foreign units.
  List<Passage> get passages {
    final report = session.report;
    if (_passages case (final from, final known) when identical(from, report)) {
      return known;
    }
    final known = passagesOf(report, view.grid, view.player);
    _passages = (report, known);
    return known;
  }

  /// Foreign units that only passed by since the last turn. The map shows
  /// where they were seen last.
  List<Passage> get passedBy =>
      view.isMyTurn ? goneBy(passages, view.grid, view.rules) : const [];
  Unit? get selected => view.units[_selected];

  (PlayerView, int, PlannedRoute?)? _planned;

  /// The way the order of the active unit leads, as far as it is known now.
  PlannedRoute? get planned {
    final u = selected;
    if (u == null) return null;
    // Asked for with every frame, while views never change.
    if (_planned case (final v, final id, final route)
        when identical(v, view) && id == u.id) {
      return route;
    }
    final route = planOf(u);
    _planned = (view, u.id, route);
    return route;
  }

  (PlayerView, int, bool, Reach)? _reach;

  /// Where the active unit can get to right now.
  Reach? get reach {
    final u = selected;
    if (u == null ||
        !view.isMyTurn ||
        u.movesLeft < 1 ||
        !canTravel ||
        mode != TapMode.normal && mode != TapMode.patrol ||
        ahead.isNotEmpty ||
        replayed != null) {
      return null;
    }
    final patrol = mode == TapMode.patrol;
    if (_reach case (final v, final id, final p, final reach)
        when identical(v, view) && id == u.id && p == patrol) {
      return reach;
    }
    final reach = view.routes.reach(u, patrol: patrol);
    _reach = (view, u.id, patrol, reach);
    return reach;
  }

  /// City and field of a rally point that is still to be confirmed.
  (int, int)? get rallyPreview => switch ((_origin, preview)) {
    (final from?, RoutePreview(kind: PlanKind.rally, :final target)) => (
      from,
      target,
    ),
    _ => null,
  };

  /// Where the order of [u] leads, null if it stays where it is.
  PlannedRoute? planOf(Unit u) {
    final routes = view.routes;
    PlannedRoute along(int target, List<int>? path) => PlannedRoute(
      target,
      path,
      turns: path == null ? null : _turnsFor(u, path),
    );
    switch (u.order) {
      case GoTo(:final target):
        return along(target, routes.route(u, target));
      case GoHome():
        final path = routes.routeHome(u);
        return path == null ? null : along(path.last, path);
      case Gather():
        final aim = routes.gather(u, view.areas);
        return aim == null || aim.path.isEmpty
            ? null
            : along(aim.spot, aim.path);
      case Explore():
        final path = routes.explore(u).path;
        return path == null || path.isEmpty
            ? null
            : PlannedRoute(path.last, path);
      case Escort(:final ship):
        final other = view.units[ship];
        return other == null
            ? null
            : PlannedRoute(other.pos, routes.routeToShip(u, other));
      case Patrol(:final target, :final back):
        return PlannedRoute(
          target,
          routes.route(u, target),
          back: routes.route(u.clone()..pos = target, back),
        );
      case RoadTo(:final target):
        // It takes much longer than going there.
        return PlannedRoute(target, routes.route(u, target));
      case Sentry() || DigIn() || Loading() || Construct() || null:
        return null;
    }
  }

  /// Whether the next unit is just being selected by itself.
  bool get isSwitching =>
      (_advance?.isActive ?? false) || (_settle?.isActive ?? false);

  /// Where fights have left their marks.
  final _traces = Traces();

  Map<int, double> get traces => _traces.of(view);

  void _noteTraces() {
    if (!session.locked) _traces.note(view, session.report);
  }

  void _sessionChanged() {
    _noteTraces();
    final idle = session.locked || !view.isMyTurn;
    if (idle && !_wasIdle) _reset();
    _wasIdle = idle;
    notifyListeners();
  }

  void _reset() {
    _advance?.cancel();
    _settle?.cancel();
    _before = null;
    _selected = null;
    _skipped.clear();
    _visited.clear();
    _seenCities.clear();
    _landing.clear();
    rallyShown = null;
    ringShown = null;
    airRoutesShown = false;
    supplyRoutesShown = false;
    _forgetPlans();
    preview = null;
    mode = TapMode.normal;
  }

  void _forgetPlans() {
    areaDraft = null;
    _group = const [];
    groupPlan = const {};
    _picked.clear();
    frame = null;
  }

  /// Begins the turn and selects the first unit waiting for an order.
  ///
  /// Returns the field that deserves attention, or null if the map may stay
  /// where it is. With [newMap] there always is one, unless nothing is left.
  Future<int?> startTurn({bool newMap = false}) async {
    _reset();
    await session.unlock();
    selectNext(focus: false);
    return selected?.pos ??
        view.ownCities.values.where((c) => c.isIdle).firstOrNull?.pos ??
        _latestIncident() ??
        // Has arrived, but cannot move before the next turn.
        view.units.values
            .where((u) => u.order == null && u.host == null)
            .firstOrNull
            ?.pos ??
        (newMap
            ? view.units.values.firstOrNull?.pos ??
                  view.ownCities.keys.firstOrNull
            : null);
  }

  /// Where something happened last, apart from what goes as planned.
  int? _latestIncident() {
    for (final e in session.report.reversed) {
      final pos = switch (e) {
        UnitBuilt() || UnitMoved() || WorkDone() => null,
        _ => positionOf(e),
      };
      if (pos != null) return pos;
    }
    return null;
  }

  // --------------------------------------------------------------- Selection

  /// Makes [unit] the active one. [led] tells that the player was led to it
  /// and did not choose it.
  void select(int? unit, {bool focus = false, bool led = false}) {
    _before = null;
    _led = led;
    _advance?.cancel();
    _settle?.cancel();
    _selected = unit;
    rallyShown = null;
    ringShown = null;
    airRoutesShown = false;
    supplyRoutesShown = false;
    _forgetPlans();
    preview = null;
    mode = TapMode.normal;
    final u = selected;
    if (focus && u != null) onFocus?.call(u.pos);
    _offerDefence();
    notifyListeners();
  }

  /// Whether [u] has stopped escorting because it has to be decided about.
  bool isAlert(Unit u) =>
      u.order == null && view.units.containsKey(u.guards) && view.canAct(u);

  /// Suggests that the active escort attacks whoever threatens its ship, with
  /// the chance to win. Nothing happens before the player agrees.
  void _offerDefence() {
    final u = selected;
    if (u == null || !isAlert(u)) return;
    final ship = view.units[u.guards]!;
    (bool, double) worth(int pos) =>
        (view.grid.distance(pos, ship.pos) <= 1, view.attackChance(u, pos)!);
    int? best;
    for (final pos in view.grid.neighbors(u.pos)) {
      if (!view.contacts.contains(pos) || view.attackChance(u, pos) == null) {
        continue;
      }
      if (best != null) {
        final (close, chance) = worth(pos);
        final (closest, most) = worth(best);
        if (close == closest ? chance <= most : closest) continue;
      }
      best = pos;
    }
    if (best != null) {
      preview = RoutePreview(best, [best], 0, kind: PlanKind.step);
    }
  }

  /// Leaves the active unit as it is. It goes on waiting, but no longer takes
  /// every tap on the map for an order.
  void deselect() {
    if (_selected case final id?) {
      _visited
        ..remove(id)
        ..add(id);
    }
    select(null);
  }

  /// Own units at [pos] that can be chosen instead of the active one, those
  /// on board and in cities included.
  List<Unit> othersAt(int pos) => [
    for (final u in view.units.values)
      if (u.pos == pos && u.id != _selected) u,
  ];

  /// Shows [pos] on the map, or [unit] wherever it is by now. The unit that was
  /// active before must not stay so: a tap on the map would send it there.
  void show(int pos, {int? unit}) {
    final u = view.isMyTurn ? view.units[unit] : null;
    select(u?.id);
    onFocus?.call(u?.pos ?? pos);
  }

  /// Puts the active unit in the middle of the map.
  void showSelected() {
    if (selected case final u?) onFocus?.call(u.pos, center: true);
  }

  /// Units that still wait for an order this turn.
  List<Unit> get waiting => [
    if (view.isMyTurn)
      for (final u in view.units.values)
        if (view.canAct(u) &&
            u.order == null &&
            !_skipped.contains(u.id) &&
            // An escort goes on by itself once the player has seen it.
            !(isAlert(u) && _visited.contains(u.id)) &&
            _worthAsking(u))
          u,
  ];

  /// A journey always stops at the last chance to return. Only a single step
  /// gets past that point.
  Future<void> _passLastChance(Unit u, int first, Order then) async {
    if (!await send(MoveUnit(u.id, first))) return;
    final moved = view.units[u.id];
    final arrived = then is GoTo && then.target == first;
    if (moved == null || moved.pos != first || arrived) {
      return _advanceSoon();
    }
    if (selected?.id == u.id) await order(then);
  }

  /// Troops stay quiet on board unless they could attack or were told to land.
  bool _worthAsking(Unit u) {
    if (u.host == null) return !_fliesOn(u);
    // Inside of somebody who is on board as well.
    if (view.units[u.host]?.host != null) return false;
    if (view.rules[u.type].domain != Domain.land) return false;
    if (view.ownCities.containsKey(u.pos)) return false;
    return _landing.contains(u.host) ||
        view.grid
            .neighbors(u.pos)
            .any(
              (n) =>
                  view.terrain[n] == Terrain.land &&
                  !view.ownCities.containsKey(n) &&
                  (view.contacts.contains(n) ||
                      view.knownCities.containsKey(n)),
            );
  }

  /// Whether the air route of its city takes [u] along at the end of the turn.
  bool _fliesOn(Unit u) =>
      view.rules[u.type].domain == Domain.air &&
      u.movesLeft < view.rules[u.type].speed &&
      view.ownCities[u.pos]?.airRoute != null;

  /// Troops that [ship] could put ashore right here, outside of a city.
  List<Unit> landable(Unit ship) => [
    if (ship.host == null &&
        !view.ownCities.containsKey(ship.pos) &&
        view.grid
            .neighbors(ship.pos)
            .any((n) => view.terrain[n] == Terrain.land))
      for (final u in cargoOf(ship))
        if (view.rules[u.type].domain == Domain.land && view.canAct(u)) u,
  ];

  /// Lets the troops of the selected ship ask for orders one by one.
  Future<void> land() async {
    final ship = selected;
    if (ship == null) return;
    final troops = landable(ship);
    if (troops.isEmpty) return;
    for (final u in troops) {
      _skipped.remove(u.id);
      if (u.order != null) await send(SetOrder(u.id, null));
    }
    _landing.add(ship.id);
    select(troops.first.id, focus: true, led: _led);
  }

  /// Waiting units that were not shown this turn yet.
  Iterable<Unit> get _unvisited =>
      waiting.where((u) => u.id != _selected && !_visited.contains(u.id));

  /// Selects the nearest waiting unit that was not shown yet. Once all were,
  /// they follow in the same order again.
  bool selectNext({bool focus = true}) {
    final units = waiting;
    if (units.isEmpty) {
      select(null);
      return false;
    }
    final from = selected?.pos ?? units.first.pos;
    if (_selected case final id?) {
      _visited
        ..remove(id)
        ..add(id);
    }
    final shown = _visited.toList();
    // First whoever stands between an enemy and a ship, then finish the
    // landing that is under way.
    int rank(Unit u) {
      final last = shown.indexOf(u.id);
      if (last < 0 && isAlert(u)) return -3;
      return last < 0 && _landing.contains(u.host) ? -2 : last;
    }

    final others = units.where((u) => u.id != _selected).toList()
      ..sort((a, b) {
        final order = rank(a) - rank(b);
        if (order != 0) return order;
        final d =
            view.grid.distance(from, a.pos) - view.grid.distance(from, b.pos);
        return d != 0 ? d : a.id - b.id;
      });
    select((others.firstOrNull ?? units.first).id, focus: focus, led: true);
    return true;
  }

  /// After the active unit is done.
  void _goOn() {
    final led = _led;
    // A landing always goes on until everybody was asked.
    if (led || waiting.any((u) => _landing.contains(u.host))) {
      selectNext();
      _led = led;
    } else {
      select(null);
    }
  }

  Iterable<City> get _idleCities =>
      view.ownCities.values.where((c) => c.isIdle);

  /// Units without an order and idle cities the player has not seen yet.
  int get openIssues =>
      waiting.length +
      (view.isMyTurn
          ? _idleCities.where((c) => !_seenCities.contains(c.pos)).length
          : 0);

  /// Leads to all units without an order one by one, then to idle cities.
  void next() {
    final city = _idleCities
        .where((c) => !_seenCities.contains(c.pos))
        .firstOrNull;
    if (city == null &&
        _selected != null &&
        waiting.every((u) => u.id == _selected)) {
      // Nobody else is waiting, so there is nothing to lead to.
      deselect();
    } else if (city == null || _unvisited.isNotEmpty) {
      selectNext();
    } else {
      _openIdle(city);
    }
  }

  void _openIdle(City city) {
    _seenCities.add(city.pos);
    show(city.pos);
    onOpenCity?.call(city.pos);
  }

  /// Leads to the first thing the player is warned about at the end of a turn.
  void showWarning() {
    if (waiting.isNotEmpty) {
      selectNext();
    } else if (_idleCities.firstOrNull case final city?) {
      _openIdle(city);
    } else if (_fallingFighters.firstOrNull case final fighter?) {
      select(fighter.id, focus: true);
    }
  }

  void _advanceSoon() {
    _advance?.cancel();
    if (session.locked || !view.isMyTurn) return;
    final u = selected;
    if (u != null && view.canAct(u) && u.order == null) return;
    _advance = Timer(advanceDelay, () {
      final before = _selected;
      _goOn();
      if (_selected != null && _selected != before) {
        _settle = Timer(_settleTime, () {});
      }
    });
  }

  // ------------------------------------------------------------------ Orders

  Future<bool> send(Command command) async {
    preview = null;
    mode = TapMode.normal;
    final violation = await session.send(command);
    if (violation != null) {
      onRejected?.call(violation);
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<void> move(int to) async {
    final u = selected;
    if (u == null) return;
    final mine = view.ownCities.containsKey(to);
    if (await send(MoveUnit(u.id, to))) {
      if (view.ownCities[to] case final city? when !mine && city.isIdle) {
        if (onCaptured?.call(city) case final type?) {
          await send(SetProduction(to, type));
        }
      }
      if (selected case final moved?) onFocus?.call(moved.pos);
      _offerDefence();
      if (preview != null) notifyListeners();
      _advanceSoon();
    }
  }

  Future<void> order(Order? order) async {
    final u = selected;
    if (u == null) return;
    if (await send(SetOrder(u.id, order)) && order != null) _advanceSoon();
  }

  void skip() {
    final u = selected;
    if (u == null) return;
    _skipped.add(u.id);
    _goOn();
  }

  /// Whether the selected troops can become an air base right here.
  bool get canSettle {
    final u = selected;
    return u != null &&
        view.isMyTurn &&
        view.rules[u.type].canSettle &&
        view.rules.has(UnitType.airbase) &&
        u.host == null &&
        u.movesLeft >= view.rules.speed(u.type, u.hp) &&
        !view.knownCities.containsKey(u.pos) &&
        view.rules.canSettleOn(view.groundAt(u.pos));
  }

  Future<void> settle() async {
    final u = selected;
    if (u != null && await send(BuildAirbase(u.id))) _advanceSoon();
  }

  /// What is left of the active unit if it is disbanded here.
  int get scrap {
    final u = selected;
    if (u == null ||
        !view.rules.hasEconomy ||
        !view.ownCities.containsKey(u.pos)) {
      return 0;
    }
    int of(Unit u) =>
        cargoOf(u)
            .fold(view.rules.scrapOf(u.type), (sum, guest) => sum + of(guest));
    return of(u);
  }

  /// What the active engineer could begin here, and how long it takes.
  Map<Work, int> get works {
    final u = selected;
    if (u == null || !view.isMyTurn) return const {};
    return {for (final work in Work.values) work: ?view.turnsForWork(u, work)};
  }

  /// Whether the active unit can build a road field by field.
  bool get canBuildRoads {
    final u = selected;
    return u != null && view.isMyTurn && view.rules[u.type].engineers;
  }

  void chooseRoad() {
    _advance?.cancel();
    mode = TapMode.road;
    preview = null;
    notifyListeners();
  }

  /// Whether the active unit could destroy the road it stands on.
  bool get canRaze {
    final u = selected;
    return u != null &&
        view.isMyTurn &&
        view.rules[u.type].domain == Domain.land &&
        view.roads.contains(u.pos) &&
        !view.knownCities.containsKey(u.pos) &&
        u.host == null &&
        !u.isDugIn &&
        u.movesLeft > 0;
  }

  Future<void> raze() async {
    final u = selected;
    if (u != null && await send(RazeRoad(u.id))) _advanceSoon();
  }

  /// Whether the crew of the active tank could go on as an army.
  bool get canAbandon {
    final u = selected;
    return u != null &&
        view.isMyTurn &&
        view.rules.canAbandon(u.type) &&
        !u.isDugIn &&
        view.canChangeTo(u, UnitType.army);
  }

  /// Whether the active unit could fire from where it is.
  bool get canFire {
    final u = selected;
    return u != null && view.isMyTurn && view.canFire(u);
  }

  void chooseTarget() {
    _advance?.cancel();
    mode = TapMode.fire;
    preview = null;
    notifyListeners();
  }

  Future<void> fire(int at) async {
    final u = selected;
    if (u != null && await send(Fire(u.id, at))) _advanceSoon();
  }

  bool get canLaunch {
    final u = selected;
    return u != null && view.isMyTurn && view.canLaunch(u);
  }

  Future<bool> launch() async {
    final u = selected;
    if (u == null || !await send(Launch(u.id))) return false;
    _advanceSoon();
    return true;
  }

  /// Whether the active missile could leave its orbit now.
  bool get canReenter {
    final u = selected;
    return u != null && view.isMyTurn && view.canReenter(u);
  }

  Future<void> reenter() async {
    final u = selected;
    if (u != null && await send(Reenter(u.id))) _advanceSoon();
  }

  /// Whether the active missile could strike now.
  bool get canStrike {
    final u = selected;
    return u != null && view.isMyTurn && view.strikeFields(u).isNotEmpty;
  }

  void chooseStrike() {
    _advance?.cancel();
    mode = TapMode.strike;
    preview = null;
    notifyListeners();
  }

  Future<void> strikeAt(int at) async {
    final u = selected;
    if (u != null && await send(Detonate(u.id, at))) _advanceSoon();
  }

  bool _isOrbital(Unit u) => view.rules[u.type].domain == Domain.orbit;

  /// Whether the active unit can be sent somewhere at all.
  bool get canTravel {
    final u = selected;
    return u != null &&
        view.rules[u.type].speed > 0 &&
        !u.isDugIn &&
        (!_isOrbital(u) || u.flight == Flight.orbit);
  }

  /// Whether the active unit could dig a trench right here.
  bool get canDigIn {
    final u = selected;
    return u != null && view.isMyTurn && view.canDigIn(u);
  }

  Future<void> disband() async {
    final u = selected;
    if (u != null && await send(Disband(u.id))) _advanceSoon();
  }

  List<Unit> cargoOf(Unit host) => [
    for (final u in view.units.values)
      if (u.host == host.id) u,
  ];

  /// Units without an order in the same city that [host] could take on board.
  List<Unit> loadable(Unit host) => [
    if (view.ownCities.containsKey(host.pos) || host.host != null)
      for (final u in view.units.values)
        if (u.id != host.id &&
            u.pos == host.pos &&
            u.host == host.host &&
            u.order == null &&
            view.routes.canHost(host, u))
          u,
  ];

  /// The ship in the same city that has room for [unit].
  Unit? shipFor(Unit unit) =>
      view.ownCities.containsKey(unit.pos) || unit.host != null
      ? view.units.values
            .where(
              (h) =>
                  h.id != unit.id &&
                  h.pos == unit.pos &&
                  h.host == unit.host &&
                  view.routes.canHost(h, unit),
            )
            .firstOrNull
      : null;

  /// Whether [unit] can get out where it is: in a city or an air base.
  bool canGetOut(Unit unit) {
    final host = view.units[unit.host];
    if (host == null) return false;
    if (view.ownCities.containsKey(unit.pos)) return true;
    final base = view.units[host.host];
    return base != null && view.routes.canHost(base, unit);
  }

  /// What the selected submarine can become now.
  Iterable<UnitType> get depths {
    final u = selected;
    if (u == null || !view.isMyTurn) return const [];
    final (:up, :down) = view.rules.depthsOf(u.type);
    return [?down, ?up].where((t) => view.canChangeTo(u, t));
  }

  Future<void> changeDepth(UnitType to) async {
    final u = selected;
    if (u != null && await send(ChangeDepth(u.id, to))) _advanceSoon();
  }

  Future<void> board() async {
    final u = selected;
    if (u == null) return;
    final ship = shipFor(u);
    if (ship != null && await send(Board(u.id, ship.id))) _goOn();
  }

  /// Whether the selected unit knows a way to a city or carrier.
  bool get canGoHome {
    final u = selected;
    return u != null && u.order is! GoHome && view.routes.routeHome(u) != null;
  }

  /// Whether the selected ship has room to wait for units.
  bool get canWaitForCargo {
    final u = selected;
    return u != null &&
        u.order is! Loading &&
        view.rules[u.type].hosts.isNotEmpty &&
        view.rules[u.type].speed > 0 &&
        _roomOn(u) > 0;
  }

  /// Those of [units] that find room on [host], one after another.
  List<Unit> _fitting(Unit host, Iterable<Unit> units) {
    var room = _roomOn(host);
    var seats =
        (view.rules[host.type].maxGuests ?? 1 << 30) - cargoOf(host).length;
    int size(Unit u) => view.rules[u.type].weight + loadOf(u);
    return [
      for (final u in units)
        if (seats > 0 && size(u) <= room)
          _taking(u, () {
            room -= size(u);
            seats--;
          }),
    ];
  }

  static Unit _taking(Unit u, void Function() then) {
    then();
    return u;
  }

  /// Room taken up on [host].
  int loadOf(Unit host) => view.routes.loadOf(host);

  int _roomOn(Unit host) =>
      math.max(0, view.rules.capacity(host.type, host.hp) - loadOf(host));

  /// How many units go aboard by themselves when [ship] leaves its city.
  int boardingOnDeparture(Unit ship) {
    final waits = ship.order == null || ship.order is GoTo;
    if (!view.autoCargo || !waits || !view.rules.carriesTroops(ship.type)) {
      return 0;
    }
    return _fitting(
      ship,
      loadable(ship).where((u) => !u.stays && !_isOrbital(u)),
    ).length;
  }

  Future<void> loadAll() async {
    final host = selected;
    if (host == null) return;
    for (final u in _fitting(host, loadable(host))) {
      await send(Board(u.id, host.id));
    }
  }

  Future<void> unloadAll() async {
    final host = selected;
    if (host == null) return;
    for (final u in cargoOf(host)) {
      await send(Unload(u.id));
    }
  }

  bool get canPatrol {
    final u = selected;
    return u != null &&
        view.isMyTurn &&
        canTravel &&
        !view.rules[u.type].explodes;
  }

  void choosePatrol() {
    _advance?.cancel();
    mode = TapMode.patrol;
    preview = null;
    notifyListeners();
  }

  Iterable<Unit> get _otherShips => view.units.values.where(
    (o) => o.id != _selected && view.rules[o.type].domain == Domain.sea,
  );

  /// Whether the selected unit is a ship and there is another one to follow.
  bool get canEscort {
    final u = selected;
    return u != null &&
        view.rules[u.type].domain == Domain.sea &&
        _otherShips.isNotEmpty;
  }

  void chooseEscorted() {
    _advance?.cancel();
    mode = TapMode.escort;
    preview = null;
    notifyListeners();
  }

  void chooseRallyPoint(int city) {
    select(null);
    mode = TapMode.rally;
    _origin = city;
    rallyShown = city;
    notifyListeners();
  }

  void showRallyPoint(int city) {
    final to = view.ownCities[city]?.rallyPoint;
    if (to == null) return;
    show(to);
    rallyShown = city;
    notifyListeners();
  }

  void chooseAirRoute(int city) {
    show(city);
    mode = TapMode.airRoute;
    _origin = city;
    airRoutesShown = true;
    notifyListeners();
  }

  void showAirRoute(int city) {
    final to = view.ownCities[city]?.airRoute;
    if (to == null) return;
    show(to);
    airRoutesShown = true;
    notifyListeners();
  }

  /// Lets the player choose where the supplies of a city go, or those of the
  /// active oil field if there is no [city].
  void chooseSupplyRoute([int? city]) {
    if (city != null) show(city);
    mode = TapMode.supply;
    _origin = city;
    supplyRoutesShown = true;
    notifyListeners();
  }

  void showSupplyRoute(int city) {
    final to = view.ownCities[city]?.supplyRoute;
    if (to == null) return;
    show(to);
    supplyRoutesShown = true;
    notifyListeners();
  }

  /// All ways that supplies take, those of oil fields included.
  Iterable<(int, int)> get supplyRoutes => [
    for (final c in view.ownCities.values)
      if (c.supplyRoute case final to?) (c.pos, to),
    for (final u in view.units.values)
      if (u.type == UnitType.oilfield)
        if (u.supplyRoute ?? view.nearestCity(u.pos) case final to?)
          (u.pos, to),
  ];

  void cancelMode() {
    mode = TapMode.normal;
    preview = null;
    rallyShown = null;
    airRoutesShown = false;
    supplyRoutesShown = false;
    _forgetPlans();
    _goBack();
    notifyListeners();
  }

  /// Marking an area is only an interruption for the active unit.
  void _goBack() {
    if (_before case (final id, final led)) select(id, led: led);
  }

  // ------------------------------------------------------------- Rally areas

  /// Units that wait in [area], troops or [ships] only if wanted. Those who
  /// only pass through or work there are left alone.
  List<Unit> gatheredIn(RallyArea area, {bool? ships}) => [
    for (final u in view.routes.gatheredIn(area))
      if ((u.order == null || u.order is Sentry) &&
          view.routes.canGather(u.type) &&
          (ships == null || ships == (view.rules[u.type].domain == Domain.sea)))
        u,
  ];

  /// How many units are on their way to [area].
  int comingTo(RallyArea area) => view.units.values
      .where(
        (u) => switch (u.order) {
          Gather(:final spot?) =>
            area.takes(view.rules[u.type].domain) &&
                area.covers(view.grid, spot),
          _ => false,
        },
      )
      .length;

  /// Whether the active unit could be sent to a rally area.
  bool get canGather {
    final u = selected;
    return u != null &&
        view.isMyTurn &&
        view.areas.isNotEmpty &&
        view.routes.canGather(u.type) &&
        u.order is! Gather &&
        (u.host != null ||
            view.ownCities.containsKey(u.pos) ||
            view.areas.every(
              (a) =>
                  !a.takes(view.rules[u.type].domain) ||
                  !a.covers(view.grid, u.pos),
            ));
  }

  Future<void> gather() async {
    final u = selected;
    if (u == null) return;
    if (view.routes.gather(u.clone()..order = null, view.areas) == null) {
      return onNoRoom?.call();
    }
    await order(const Gather());
  }

  /// Lets the player mark a rally area, or change [area].
  void chooseArea([RallyArea? area]) {
    final before = _selected == null ? null : (_selected!, _led);
    select(null);
    _before = before;
    mode = TapMode.area;
    if (area != null) {
      onFocus?.call(area.center);
      _draft(area);
    } else {
      notifyListeners();
    }
  }

  void _draft(RallyArea area) {
    areaDraft = area;
    final (:troops, :ships) = view.routes.roomIn(area);
    _show(
      RoutePreview(
        area.center,
        troops + ships == 0 ? null : const [],
        0,
        kind: PlanKind.area,
      ),
    );
  }

  /// Changes what is being marked. Zero [calls] means not to be told.
  void adjustArea({int? center, int? radius, int? calls}) {
    final now = areaDraft;
    if (now == null && center == null) return;
    final told = calls ?? now?.calls ?? 0;
    final next = RallyArea(
      id: now?.id ?? _newArea,
      center: center ?? now!.center,
      radius: (radius ?? now?.radius ?? 1).clamp(
        RallyArea.minRadius,
        RallyArea.maxRadius,
      ),
      calls: told < 1 ? null : told,
      only: now?.only,
    );
    // Asked for with every little movement of a finger.
    if (now != null &&
        next.center == now.center &&
        next.radius == now.radius &&
        next.calls == now.calls) {
      return;
    }
    _draft(next);
  }

  /// Marks the area for troops or ships [only], or for both.
  void limitArea(Domain? only) {
    if (areaDraft case final a?) {
      _draft(
        RallyArea(
          id: a.id,
          center: a.center,
          radius: a.radius,
          calls: a.calls,
          only: only,
        ),
      );
    }
  }

  /// Puts all of [units] on guard.
  Future<void> guard(List<Unit> units) async {
    for (final u in units) {
      if (u.order == null && !await send(SetOrder(u.id, const Sentry()))) {
        return;
      }
    }
  }

  /// Lets [units] ask for orders one after another.
  Future<void> wake(List<Unit> units) async {
    for (final u in units) {
      _skipped.remove(u.id);
      if (u.order != null && !await send(SetOrder(u.id, null))) return;
    }
    final first = units.where((u) => view.units[u.id]?.movesLeft != 0);
    select(
      (first.firstOrNull ?? units.firstOrNull)?.id,
      focus: true,
      led: true,
    );
  }

  // ---------------------------------------------------------- Several units

  /// Whether [u] could be among several units that get the same order.
  bool canPick(Unit u) {
    final stats = view.rules[u.type];
    return u.host == null &&
        u.flight == null &&
        !u.isDugIn &&
        stats.speed > 0 &&
        !stats.towed &&
        stats.domain != Domain.orbit;
  }

  List<Unit> get picked => [
    for (final id in _picked)
      if (view.units[id] case final u? when canPick(u)) u,
  ];

  /// Those inside of the frame that have nothing else to do.
  List<Unit> get framed {
    final grid = view.grid;
    if (frame case (final a, final b)?) {
      final (x0, x1) = (grid.x(a), grid.x(b));
      final (y0, y1) = (grid.y(a), grid.y(b));
      return [
        for (final u in view.units.values)
          if (canPick(u) &&
              (u.order == null || u.order is Sentry) &&
              (grid.x(u.pos) - x0) * (grid.x(u.pos) - x1) <= 0 &&
              (grid.y(u.pos) - y0) * (grid.y(u.pos) - y1) <= 0)
            u,
      ];
    }
    return const [];
  }

  /// Lets the player choose several units on the map, beginning with [first].
  void pickUnits([Iterable<Unit> first = const []]) {
    if (!view.isMyTurn) return;
    final before = _selected == null ? null : (_selected!, _led);
    select(null);
    _before = before;
    mode = TapMode.pick;
    _picked.addAll([
      for (final u in first)
        if (canPick(u)) u.id,
    ]);
    notifyListeners();
  }

  /// Whether a frame can be drawn that begins with who is at [pos].
  bool canPickAt(int pos) =>
      view.isMyTurn &&
      !view.ownCities.containsKey(pos) &&
      _unitsAt(pos).any(canPick);

  void _pickAt(int pos) {
    final here = [
      for (final u in _unitsAt(pos))
        if (canPick(u)) u.id,
    ];
    if (here.isEmpty) return;
    _picked.containsAll(here) ? _picked.removeAll(here) : _picked.addAll(here);
    notifyListeners();
  }

  void drawFrame(int from, int to) {
    if (mode != TapMode.pick || frame == (from, to)) return;
    frame = (from, to);
    notifyListeners();
  }

  /// Takes those inside of the frame, unless the player gave it up.
  void closeFrame({bool take = true}) {
    if (frame == null) return;
    if (take) _picked.addAll([for (final u in framed) u.id]);
    frame = null;
    notifyListeners();
  }

  /// Which of [units] could explore.
  List<Unit> explorers(Iterable<Unit> units) => [
    if (view.terrain.contains(null))
      for (final u in units)
        if (!view.rules[u.type].explodes) u,
  ];

  /// Gives all of [units] the same order.
  Future<void> orderAll(List<Unit> units, Order order) async {
    _before = null;
    _forgetPlans();
    preview = null;
    mode = TapMode.normal;
    await _giveOrders({for (final u in units) u.id: order});
    notifyListeners();
  }

  /// One that is refused does not keep the others from theirs.
  Future<void> _giveOrders(Map<int, Order> orders) async {
    Violation? refused;
    for (final MapEntry(key: id, value: order) in orders.entries) {
      // One of them may have been lost on the way.
      if (!view.units.containsKey(id)) continue;
      refused = await session.send(SetOrder(id, order)) ?? refused;
    }
    if (refused != null) onRejected?.call(refused);
  }

  /// Lets the player choose where [units] go together.
  void chooseGroupTarget(List<Unit> units) {
    _forgetPlans();
    select(null);
    mode = TapMode.group;
    _group = [for (final u in units) u.id];
    notifyListeners();
  }

  int get groupSize => _group.length;

  void _planGroup(int to) {
    groupPlan = view.routes.spread([
      for (final id in _group) ?view.units[id],
    ], to);
    _show(
      RoutePreview(
        to,
        groupPlan.isEmpty ? null : const [],
        0,
        kind: PlanKind.group,
      ),
    );
  }

  Future<void> _sendGroup() async {
    final plan = groupPlan;
    _forgetPlans();
    preview = null;
    mode = TapMode.normal;
    await _giveOrders({
      for (final MapEntry(key: id, value: to) in plan.entries)
        if (view.units[id]?.pos != to) id: GoTo(to),
    });
    notifyListeners();
  }

  // -------------------------------------------------------------------- Taps

  /// Without [precise], the finger may have hit the wrong field. Then even the
  /// next step has to be confirmed.
  Future<void> tap(int pos, {bool precise = true}) async {
    if (session.locked) return;
    // While others move, there is only something to look at.
    if (!view.isMyTurn) return onInspect?.call(pos);
    if (isSwitching) return;
    final u = selected;
    final confirms = preview?.target == pos && preview?.path != null;
    switch (mode) {
      case TapMode.patrol ||
              TapMode.road ||
              TapMode.rally ||
              TapMode.area ||
              TapMode.group
          when confirms:
        return go();
      case TapMode.fire || TapMode.strike when confirms:
        return go();
      case TapMode.patrol when u != null:
        // Another tap on the unit itself starts all over again.
        return _show(pos == u.pos ? null : _planPatrol(u, pos));
      case TapMode.road when u != null:
        final path = view.routes.route(u, pos);
        return _show(RoutePreview(pos, path, 0, kind: PlanKind.road));
      case TapMode.escort when u != null:
        final ships = _otherShips.where((o) => o.pos == pos).toList();
        final ship = ships.length > 1
            ? await onChooseShip?.call(ships)
            : ships.firstOrNull?.id;
        // The turn may have ended in the meantime.
        if (ship != null && selected?.id == u.id) await order(Escort(ship));
        return;
      case TapMode.fire when u != null:
        // Other fields are ignored: those in range are marked.
        if (!view.fireFields(u).contains(pos)) return;
        if (precise && view.fireChance(u, pos) != null) return fire(pos);
        return _show(RoutePreview(pos, const [], 0, kind: PlanKind.fire));
      case TapMode.strike when u != null:
        if (!view.strikeFields(u).contains(pos)) return;
        return _show(RoutePreview(pos, const [], 0, kind: PlanKind.strike));
      case TapMode.rally:
        if (pos == _origin) return;
        return _show(RoutePreview(pos, const [], 0, kind: PlanKind.rally));
      case TapMode.area:
        return adjustArea(center: pos);
      case TapMode.group:
        return _planGroup(pos);
      case TapMode.pick:
        return _pickAt(pos);
      case TapMode.airRoute:
        final city = _origin!;
        // Other fields are ignored: the hint says what to tap.
        if (pos == city || !view.ownCities.containsKey(pos)) return;
        if (await send(SetAirRoute(city, pos))) {
          onAirRouteSet?.call();
        } else {
          chooseAirRoute(city);
        }
        return;
      case TapMode.supply:
        final city = _origin;
        if (pos == city || !view.ownCities.containsKey(pos)) return;
        if (city == null && u == null) return;
        if (await send(
          city == null ? SetOilRoute(u!.id, pos) : SetSupply(city, to: pos),
        )) {
          cancelMode();
          onSupplyRouteSet?.call();
        }
        return;
      case _:
    }
    if (u == null) return open(pos);
    final city = view.ownCities.containsKey(pos);
    if (pos == u.pos) {
      final alone = !city && _unitsAt(pos).every((o) => o.id == u.id);
      return alone && u.host == null ? deselect() : open(pos);
    }
    // Those in orbit and those below do not get in each other's way.
    final friend = _unitsAt(pos)
        .where((o) => (o.flight == null) == (u.flight == null))
        .firstOrNull;
    final boards = view.routes.hostAt(u, pos) != null;
    if (friend != null && !city && !boards) return select(friend.id);
    if (confirms) return go();

    // Who cannot go there leaves the tap to those who are there.
    if ((city || boards) && !canTravel) return open(pos);

    // Not even a journey, as planning one would give up the trench.
    if (u.isDugIn) return onRejected?.call(Violation.dugIn);
    final stats = view.rules[u.type];
    if (stats.domain == Domain.orbit && u.flight != Flight.orbit) {
      if (canStrike) return chooseStrike();
      return onRejected?.call(
        u.flight == null ? Violation.notLaunched : Violation.noMovesLeft,
      );
    }
    // Guns have no other way to attack.
    if (!stats.assaults && view.canFire(u) && view.fireChance(u, pos) != null) {
      if (precise) return fire(pos);
      return _show(RoutePreview(pos, const [], 0, kind: PlanKind.fire));
    }
    // Without moves left, the unit can only plan to go there. Orders never
    // attack, so for that it has to wait.
    final near = view.grid.distance(u.pos, pos) == 1;
    if (near && (view.canAct(u) || _isHostile(u, pos))) {
      // Perhaps the tap was meant for somebody who is there.
      final asks =
          u.flight == null && (city || boards) && othersAt(pos).isNotEmpty;
      if (precise && !asks || !view.canAct(u)) return move(pos);
      return _show(RoutePreview(pos, [pos], 0, kind: PlanKind.step));
    }
    if (stats.towed) return onRejected?.call(Violation.impassable);
    final path = view.routes.route(u, pos) ?? _approach(u, pos);
    _show(
      RoutePreview(
        pos,
        path,
        path == null ? 0 : _turnsFor(u, path),
        risk: path == null ? null : _riskOf(u, path),
      ),
    );
  }

  /// A click with the other mouse button: sends the active unit there at once,
  /// unless that needs a second look. Everything else is called off.
  Future<void> command(int? pos) async {
    if (session.locked || !view.isMyTurn || isSwitching) return;
    final u = selected;
    if (mode != TapMode.normal) return cancelMode();
    if (pos == null || u == null || pos == u.pos) {
      return preview != null ? cancelMode() : deselect();
    }
    await tap(pos);
    final plan = preview;
    if (plan != null &&
        plan.target == pos &&
        plan.path != null &&
        plan.kind == PlanKind.journey &&
        (plan.risk ?? FuelRisk.none) == FuelRisk.none) {
      await go();
    }
  }

  void _show(RoutePreview? plan) {
    preview = plan;
    notifyListeners();
  }

  FuelRisk? _riskOf(Unit u, List<int> path) {
    final fuel = view.routes.fuelOn(u, path);
    if (fuel == null) return null;
    if (_isOrbital(u)) return fuel.arrives ? null : FuelRisk.tooFar;
    if (fuel.returns) return FuelRisk.none;
    if (!view.routes.fuelOn(u, const [])!.returns ||
        path.isNotEmpty && view.routes.isLastChance(u, path.first)) {
      return FuelRisk.lastChance;
    }
    return fuel.arrives ? FuelRisk.noReturn : FuelRisk.tooFar;
  }

  RoutePreview _planPatrol(Unit u, int to) {
    final path = view.routes.route(u, to);
    if (path == null) return RoutePreview(to, null, 0, kind: PlanKind.patrol);
    final back = view.routes.route(u.clone()..pos = to, u.pos);
    var risk = _riskOf(u, path);
    if (risk == FuelRisk.none) {
      if (!view.routes.isHome(u)) {
        risk = FuelRisk.noRefuel;
      } else if (!view.routes.fuelOn(u, [...path, ...?back])!.arrives) {
        risk = FuelRisk.noReturn;
      }
    }
    return RoutePreview(
      to,
      path,
      _turnsFor(u, path),
      kind: PlanKind.patrol,
      back: back,
      risk: risk,
    );
  }

  /// Carries out what is being previewed.
  Future<void> go() async {
    final plan = preview, u = selected;
    if (plan == null || plan.path == null) return;
    if (plan.kind == PlanKind.rally) {
      if (await send(SetRallyPoint(_origin!, plan.target))) onRallySet?.call();
      return;
    }
    if (areaDraft case final a? when plan.kind == PlanKind.area) {
      final done = await send(
        SetArea(
          id: a.id == _newArea ? null : a.id,
          center: a.center,
          radius: a.radius,
          calls: a.calls,
          only: a.only,
        ),
      );
      _forgetPlans();
      _goBack();
      notifyListeners();
      if (done) onAreaSet?.call();
      return;
    }
    if (plan.kind == PlanKind.group) return _sendGroup();
    if (u == null) return;
    switch (plan.kind) {
      case PlanKind.step:
        await move(plan.target);
      case PlanKind.patrol:
        await order(Patrol(plan.target, u.pos));
      case PlanKind.road:
        await order(RoadTo(plan.target));
      case PlanKind.fire:
        await fire(plan.target);
      case PlanKind.strike:
        await strikeAt(plan.target);
      case PlanKind.journey ||
          PlanKind.rally ||
          PlanKind.area ||
          PlanKind.group:
        final to = plan.destination;
        if (to == null) return;
        // Whoever confirms it there wants to go on.
        if (u.movesLeft > 0 && view.routes.isLastChance(u, plan.path!.first)) {
          return _passLastChance(u, plan.path!.first, GoTo(to));
        }
        await order(GoTo(to));
    }
  }

  /// The shortest route to a field next to a foreign city or an enemy.
  /// Orders never attack, so that last step is left to the player.
  List<int>? _approach(Unit u, int pos) {
    if (!_isHostile(u, pos)) return null;
    List<int>? best;
    for (final n in view.grid.neighbors(pos)) {
      if (view.terrain[n] == null) continue;
      final path = view.routes.route(u, n);
      if (path != null && (best == null || path.length < best.length)) {
        best = path;
      }
    }
    return best;
  }

  bool _isHostile(Unit u, int pos) => u.flight != null
      ? view.sky.containsKey(pos)
      : view.contacts.contains(pos) ||
            (view.knownCities.containsKey(pos) &&
                !view.ownCities.containsKey(pos));

  int _turnsFor(Unit u, List<int> path) => view.routes.turnsFor(u, path);

  /// Those in orbit come last.
  List<Unit> _unitsAt(int pos) => [
    for (final u in view.units.values)
      if (u.pos == pos && u.host == null && u.flight == null) u,
    for (final u in view.units.values)
      if (u.pos == pos && u.flight != null) u,
  ];

  /// A long press: manages the rally area there, or marks a new one if there is
  /// nothing else to open.
  void hold(int pos) {
    if (session.locked) return;
    final foreign = view.contacts.contains(pos) || view.sky.containsKey(pos);
    if (!view.isMyTurn || view.knownCities.containsKey(pos) || foreign) {
      return open(pos);
    }
    if (mode == TapMode.area) return adjustArea(center: pos);
    if (mode == TapMode.pick) return _pickAt(pos);
    final area = view.areas.where((a) => a.covers(view.grid, pos)).firstOrNull;
    if (area != null && onOpenArea != null) return onOpenArea!(area.id);
    if (_unitsAt(pos).isNotEmpty || view.areas.length >= RallyArea.most) {
      return open(pos);
    }
    // What is known about the field is still told.
    onInspect?.call(pos);
    chooseArea();
    adjustArea(center: pos);
  }

  /// Opens whatever is on a field, regardless of the selection.
  void open(int pos) {
    if (session.locked) return;
    final here = _unitsAt(pos);
    if (!view.isMyTurn) {
      onInspect?.call(pos);
    } else if (view.ownCities.containsKey(pos)) {
      onOpenCity?.call(pos);
    } else if (here.isNotEmpty) {
      // Another tap goes on to who else is there.
      final at = here.indexWhere((u) => u.id == _selected);
      select(here[(at + 1) % here.length].id);
    } else {
      if (selected != null) select(null);
      onInspect?.call(pos);
    }
  }

  // ---------------------------------------------------------------- End turn

  TurnWarnings get warnings => (
    units: waiting.length,
    cities: _idleCities.length,
    fighters: _fallingFighters.length,
  );

  Iterable<Unit> get _fallingFighters => view.units.values.where(
    (u) =>
        u.fuel == 1 &&
        u.host == null &&
        !view.routes.landsAlone(u) &&
        (u.flight != null ||
            !_isOrbital(u) &&
                !view.isOnGround(u) &&
                !view.ownCities.containsKey(u.pos)),
  );

  /// With [untilEvent], standing orders go on until something happens.
  Future<void> endTurn({bool untilEvent = false}) =>
      send(EndTurn(untilEvent: untilEvent));

  @override
  void dispose() {
    _advance?.cancel();
    _settle?.cancel();
    session.removeListener(_sessionChanged);
    super.dispose();
  }
}
