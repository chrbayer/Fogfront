import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../city_names.dart';
import '../game_controller.dart';
import '../settings.dart';
import '../texts.dart';
import '../theme.dart';
import 'camera.dart';
import 'glyphs.dart';
import 'terrain_art.dart';

/// What a unit will do by itself, and how far an aircraft gets if it returns.
const orderColor = Color(0xFFFFC107);

/// How far an aircraft gets if it does not return.
const oneWayColor = Color(0xFFFF5252);

/// Draws land, sea and fog, which change less often than what is on them.
class GroundPainter extends CustomPainter {
  GroundPainter({
    required this.controller,
    required this.camera,
    required this.terrain,
    required this.pixelRatio,
  }) : super(repaint: Listenable.merge([controller, camera]));

  final GameController controller;
  final MapCamera camera;
  final TerrainArt terrain;
  final double pixelRatio;

  static const _outside = Color(0xFF26313B);

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.session.locked) return;
    canvas.clipRect(Offset.zero & size);
    final view = controller.view;
    final grid = view.grid;
    final t = camera.tile;
    final origin = camera.toScreen(0, 0);
    final world = origin & Size(grid.width * t, grid.height * t);
    // The edge of the world must not look like unexplored territory.
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = _outside)
      ..drawRect(world, Paint()..color = TerrainArt.fog)
      ..clipRect(world);
    terrain
      ..paint(canvas, view, origin, t, pixelRatio, (
        math.max(0, (-origin.dx / t).floor()),
        math.max(0, (-origin.dy / t).floor()),
        math.min(grid.width - 1, ((size.width - origin.dx) / t).floor()),
        math.min(grid.height - 1, ((size.height - origin.dy) / t).floor()),
      ))
      ..paintFog(canvas, world);
  }

  @override
  bool shouldRepaint(GroundPainter old) =>
      old.controller != controller ||
      old.camera != camera ||
      old.terrain != terrain ||
      old.pixelRatio != pixelRatio;
}

/// Draws everything on the visible part of the map from a player's view.
class MapPainter extends CustomPainter {
  MapPainter({
    required this.controller,
    required this.camera,
    required this.flashes,
    required this.nukes,
    required this.flash,
    required this.struck,
    required this.moves,
    required this.move,
    required this.march,
  }) : super(
         repaint: Listenable.merge([
           controller,
           camera,
           flash,
           move,
           march,
           settings,
         ]),
       );

  final GameController controller;
  final MapCamera camera;

  /// Fields where something was just fought over.
  final Set<int> flashes;

  /// Those among them that were hit by a nuclear missile.
  final Set<int> nukes;

  /// Progress of the flash from 0 to 1.
  final Animation<double> flash;

  /// The last fight that was shown again.
  final GameEvent? struck;

  /// The fields through which units have just travelled, by unit.
  final Map<int, List<int>> moves;

  /// Progress of these journeys from 0 to 1.
  final Animation<double> move;

  /// How far the foreign units on the map have come that are shown moving.
  final Animation<double> march;

  static final Map<(String, int, Color), TextPainter> _texts = {};

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.session.locked) return;
    canvas.clipRect(Offset.zero & size);
    final view = controller.view;
    final grid = view.grid;
    final t = camera.tile;
    final origin = camera.toScreen(0, 0);
    final x0 = math.max(0, (-origin.dx / t).floor());
    final y0 = math.max(0, (-origin.dy / t).floor());
    final x1 = math.min(grid.width - 1, ((size.width - origin.dx) / t).floor());
    final y1 = math.min(
      grid.height - 1,
      ((size.height - origin.dy) / t).floor(),
    );
    Rect rectOf(int pos) => Rect.fromLTWH(
      origin.dx + grid.x(pos) * t,
      origin.dy + grid.y(pos) * t,
      t,
      t,
    );

    /// Where a unit is drawn, which may still be on its way.
    Rect placeOf(Unit u) {
      final path = moves[u.id];
      if (path == null || move.value >= 1 || path.last != u.pos) {
        return rectOf(u.pos);
      }
      final way = move.value * (path.length - 1);
      final step = way.floor();
      return Rect.lerp(
        rectOf(path[step]),
        rectOf(path[math.min(step + 1, path.length - 1)]),
        way - step,
      )!;
    }

    bool onScreen(int pos) {
      final x = grid.x(pos), y = grid.y(pos);
      return x >= x0 && x <= x1 && y >= y0 && y <= y1;
    }

    if (t > 24) _grid(canvas, view, origin, (x0, y0, x1, y1));

    if (settings[Setting.reach]) {
      if (controller.reach case final reach?) _reach(canvas, rectOf, reach);
    }

    final selected = controller.selected;
    if (selected != null && controller.mode == TapMode.fire) {
      final range = Paint()..color = const Color(0x55E5521B);
      for (final pos in view.fireFields(selected)) {
        if (onScreen(pos)) canvas.drawRect(rectOf(pos).deflate(1), range);
      }
    }
    if (selected != null && controller.mode == TapMode.strike) {
      final range = Paint()..color = const Color(0x55E5521B);
      for (final pos in view.strikeFields(selected)) {
        if (onScreen(pos)) canvas.drawRect(rectOf(pos).deflate(1), range);
      }
    }
    final garrison = <int, int>{};
    final top = <int, Unit>{};
    final cargo = <int, int>{};
    // Drawn last, so that the ring around the active unit leaves them legible.
    final counts = <VoidCallback>[], names = <VoidCallback>[];
    for (final u in view.units.values) {
      if (u.flight != null) continue;
      garrison.update(u.pos, (n) => n + 1, ifAbsent: () => 1);
      if (u.host != null) {
        final weight = view.rules[u.type].weight;
        cargo.update(u.host!, (n) => n + weight, ifAbsent: () => weight);
        continue;
      }
      if (top[u.pos] == null || u.id == selected?.id) top[u.pos] = u;
    }

    // First who was attacked, then who was left.
    final after = flash.isAnimating
        ? flash.value > 0.4
        : identical(struck, controller.replayed);
    final sieges = <int, int>{};
    for (final e in view.knownCities.entries) {
      if (!onScreen(e.key)) continue;
      final owner = controller.ownerOf(e.key, struck: after);
      final own = view.ownCities[e.key];
      paintCity(
        canvas,
        colorOf(owner),
        rectOf(e.key),
        player: owner,
        size: own == null ? CitySize.normal : CitySize.of(own.efficiency),
      );
      if (view.capitals.containsKey(e.key)) {
        counts.add(() => paintCapital(canvas, rectOf(e.key)));
      }
      if (t < 20) continue;
      final siege = view.siegeLeft(e.key);
      if (siege != null) {
        sieges[e.key] = siege;
      } else if (own != null && own.production == null) {
        _badge(
          canvas,
          rectOf(e.key).topLeft,
          own.isIdle ? '!' : 'z',
          own.isIdle ? const Color(0xFFC62828) : const Color(0xFF546E7A),
        );
      }
      // What it builds, for others as far as a fighter has found out.
      final builds = own == null
          ? view.scouted[e.key]?.production
          : own.production;
      if (builds case final type?) {
        final area = rectOf(e.key);
        counts.add(
          () => paintUnitBadge(
            canvas,
            type,
            Colors.black87,
            Rect.fromLTWH(
              // Above the name.
              area.left + t * 0.58,
              area.top + t * 0.46,
              t * 0.4,
              t * 0.4,
            ),
            // By now it may build something else, like units out of sight.
            opacity: own == null && view.scouted[e.key]!.turn < view.turn
                ? 0.5
                : 1,
          ),
        );
      }
      if (t >= 36 && settings[Setting.cityNames]) {
        names.add(() => _name(canvas, rectOf(e.key), cityName(e.key)));
      }
      final count = garrison[e.key] ?? 0;
      if (own != null && count > 0) {
        counts.add(
          () =>
              _badge(canvas, rectOf(e.key).topRight, '$count', Colors.black87),
        );
      }
    }

    for (final pos in controller.session.goals) {
      if (!onScreen(pos)) continue;
      final frame = RRect.fromRectAndRadius(
        rectOf(pos).inflate(t * 0.03),
        Radius.circular(t * 0.22),
      );
      final line = Paint()..style = PaintingStyle.stroke;
      canvas
        ..drawRRect(
          frame,
          line
            ..strokeWidth = math.max(4, t * 0.13)
            ..color = Colors.black54,
        )
        ..drawRRect(
          frame,
          line
            ..strokeWidth = math.max(2, t * 0.07)
            ..color = const Color(0xFFFFD166),
        );
    }

    for (final area in view.areas) {
      if (area.id != controller.areaDraft?.id) {
        _area(canvas, rectOf, area, const Color(0xB3FFC107));
      }
    }
    if (controller.areaDraft case final area?) {
      final frame = _area(canvas, rectOf, area, Colors.white);
      for (final corner in [
        frame.topLeft,
        frame.topRight,
        frame.bottomLeft,
        frame.bottomRight,
      ]) {
        canvas
          ..drawCircle(corner, 9, Paint()..color = Colors.black54)
          ..drawCircle(corner, 7, Paint()..color = Colors.white);
      }
    }

    for (final pos in view.resources) {
      if (onScreen(pos)) paintResource(canvas, rectOf(pos));
    }
    for (final pos in view.mines) {
      if (onScreen(pos)) paintMine(canvas, rectOf(pos));
    }

    // Where somebody will turn out to be must not be known in advance.
    bool isAhead(int pos, UnitType type, int owner) => controller.ahead.any(
      (p) =>
          !p.left && p.path.last == pos && p.type == type && p.owner == owner,
    );
    for (final e in view.sightings.entries) {
      if (!onScreen(e.key) || isAhead(e.key, e.value.type, e.value.owner)) {
        continue;
      }
      paintUnitBadge(
        canvas,
        e.value.type,
        colorOf(e.value.owner),
        rectOf(e.key).deflate(t * 0.12),
        opacity: view.contacts.contains(e.key) ? 1 : 0.45,
        player: e.value.owner,
      );
      if (e.value.dugIn) paintTrench(canvas, rectOf(e.key));
    }

    for (final p in controller.passedBy) {
      if (controller.ahead.contains(p)) continue;
      final color = colorOf(p.owner), end = p.path.last;
      _dots(
        canvas,
        rectOf,
        p.path.sublist(0, p.path.length - 1),
        color.withValues(alpha: 0.7),
      );
      if (view.sightings.containsKey(end)) continue;
      final area = view.rules[p.type].domain == Domain.orbit
          ? skyRect(rectOf(end))
          : rectOf(end);
      paintUnitBadge(
        canvas,
        p.type,
        color,
        area.deflate(t * 0.12),
        opacity: 0.45,
        player: p.owner,
      );
    }

    for (final u in top.values) {
      final isSelected = u.id == selected?.id;
      if (!onScreen(u.pos)) continue;
      // Inside a city only the active unit is drawn.
      if (view.ownCities.containsKey(u.pos) && !isSelected) continue;
      final area = placeOf(u);
      final tired =
          view.isMyTurn && !view.canAct(u) && !view.rules[u.type].isBuilding;
      paintUnitBadge(
        canvas,
        u.type,
        Color.lerp(colorOf(u.owner), Colors.black, tired ? 0.35 : 0)!,
        area.deflate(t * 0.12),
        player: u.owner,
      );
      if (u.isDugIn) paintTrench(canvas, area);
      if (t < 20) continue;
      _health(canvas, area, u.hp / view.rules[u.type].hp);
      if (cargo[u.id] case final n?) {
        // At the bottom, as the top shows how many units are in a city.
        counts.add(
          () => _badge(
            canvas,
            area.bottomRight - Offset(0, t * 0.12),
            view.rules[u.type].capacity > 50
                ? '$n'
                : '$n/${view.rules.capacity(u.type, u.hp)}',
            Colors.black87,
          ),
        );
      }
      if (u.order case final order?) {
        final sign = switch (order) {
          Sentry() => 'z',
          Explore() => '?',
          GoTo() || GoHome() || Gather() => '»',
          Loading() => '+',
          Patrol() => '↔',
          Escort() => '&',
          DigIn() => null,
          Construct() || RoadTo() => '⚒',
        };
        if (sign != null) {
          _badge(canvas, area.topLeft, sign, Colors.black87);
        }
      }
    }

    for (final p in controller.ahead) {
      final going = controller.marching.contains(p);
      final way = going ? march.value * (p.path.length - 1) : 0.0;
      final step = way.floor();
      if (going) {
        _dots(
          canvas,
          rectOf,
          p.path.sublist(0, step),
          colorOf(p.owner).withValues(alpha: 0.6),
        );
      }
      final area = Rect.lerp(
        rectOf(p.path[step]),
        rectOf(p.path[math.min(step + 1, p.path.length - 1)]),
        way - step,
      )!;
      paintUnitBadge(
        canvas,
        p.type,
        colorOf(p.owner),
        area.deflate(t * 0.12),
        opacity: going ? 1 : 0.6,
        player: p.owner,
      );
    }

    // High above everything else.
    for (final e in view.sky.entries) {
      if (!onScreen(e.key)) continue;
      paintInSky(
        canvas,
        e.value.type,
        colorOf(e.value.owner),
        rectOf(e.key),
        player: e.value.owner,
        reentry: e.value.reentry,
      );
    }
    for (final u in view.units.values) {
      if (u.flight == null || !onScreen(u.pos)) continue;
      final tired = view.isMyTurn && !view.canAct(u);
      final field = placeOf(u);
      paintInSky(
        canvas,
        u.type,
        Color.lerp(colorOf(u.owner), Colors.black, tired ? 0.35 : 0)!,
        field,
        player: u.owner,
        reentry: u.flight == Flight.reentry,
      );
      if (t >= 20 && u.order != null) {
        _badge(canvas, skyRect(field).topLeft, switch (u.order!) {
          Sentry() => 'z',
          Explore() => '?',
          Patrol() => '↔',
          _ => '»',
        }, Colors.black87);
      }
    }

    // A carried unit is shown on top of its ship while it is active.
    if (selected != null && selected.host != null && onScreen(selected.pos)) {
      paintUnitBadge(
        canvas,
        selected.type,
        colorOf(selected.owner),
        placeOf(selected).deflate(t * 0.2),
        player: selected.owner,
      );
    }
    if (selected != null) {
      _route(canvas, rectOf, selected);
      final place = placeOf(selected);
      _ring(canvas, selected.flight == null ? place : skyRect(place));
    }
    for (final pos in {
      for (final u in [...controller.picked, ...controller.framed]) u.pos,
    }) {
      if (onScreen(pos)) _ring(canvas, rectOf(pos));
    }
    if (controller.frame case (final a, final b)?) {
      final area = rectOf(a).expandToInclude(rectOf(b));
      canvas
        ..drawRect(area, Paint()..color = const Color(0x33FFFFFF))
        ..drawRect(
          area,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Colors.white,
        );
    }
    if (controller.rallyPreview case (final from, final to)?) {
      _rally(canvas, rectOf(from).center, rectOf(to));
    } else if (view.ownCities[controller.rallyShown] case City(
      :final pos,
      rallyPoint: final to?,
    )) {
      _rally(canvas, rectOf(pos).center, rectOf(to));
    }
    if (controller.airRoutesShown) {
      for (final c in view.ownCities.values) {
        if (c.airRoute case final to?) {
          _airRoute(canvas, rectOf(c.pos).center, rectOf(to).center);
        }
      }
    }
    if (controller.supplyRoutesShown) {
      for (final (from, to) in controller.supplyRoutes) {
        _airRoute(canvas, rectOf(from).center, rectOf(to).center);
      }
    } else if (selected?.type == UnitType.oilfield) {
      final to = selected!.supplyRoute ?? view.nearestCity(selected.pos);
      if (to != null) {
        _airRoute(canvas, rectOf(selected.pos).center, rectOf(to).center);
      }
    }
    for (final to in controller.groupPlan.values.toSet()) {
      _goal(canvas, rectOf(to), true, orderColor);
    }
    for (final draw in [...names, ...counts]) {
      draw();
    }
    for (final capital in controller.rings) {
      final ring = view.ringAround(capital);
      for (final pos in {...ring.places, ...ring.relief}) {
        if (!onScreen(pos)) continue;
        paintRingField(
          canvas,
          rectOf(pos),
          isOpen: ring.open.contains(pos) || ring.relief.contains(pos),
        );
      }
    }

    if (selected != null) _chances(canvas, rectOf, selected);
    // Above everything else, as time runs out.
    for (final MapEntry(key: pos, value: turns) in sieges.entries) {
      _badge(
        canvas,
        rectOf(pos).topLeft,
        '$turns',
        turns == 0 ? const Color(0xFFC62828) : const Color(0xFFB25A00),
      );
    }
    if (controller.replayed
        case Shelled(
          :final pos,
          :final target?,
          :final targetOwner?,
          :final destroyed,
        )
        when !(after && destroyed)) {
      paintUnitBadge(
        canvas,
        target,
        colorOf(targetOwner),
        rectOf(pos).deflate(t * 0.12),
        player: targetOwner,
      );
    }
    if (controller.replayed case Combat(
      :final pos,
      :final attacker,
      :final attackerOwner,
      :final defender,
      :final defenderOwner,
      :final attackerWon,
    )) {
      final won = after && attackerWon;
      paintUnitBadge(
        canvas,
        won ? attacker : defender,
        colorOf(won ? attackerOwner : defenderOwner),
        rectOf(pos).deflate(t * 0.12),
        player: won ? attackerOwner : defenderOwner,
      );
    }

    if (flash.value < 1) {
      for (final pos in flashes) {
        if (!onScreen(pos)) continue;
        final far = nukes.contains(pos) ? 3.0 : 1.0;
        _explosion(canvas, rectOf(pos).center, flash.value, pos, far);
      }
    }
  }

  /// The chances of all attacks [unit] could make with its next step.
  void _chances(Canvas canvas, Rect Function(int) rectOf, Unit unit) {
    final view = controller.view;
    if (!settings[Setting.odds] ||
        !view.isMyTurn ||
        controller.replayed != null ||
        camera.tile < 20) {
      return;
    }
    final fires =
        controller.mode == TapMode.fire ||
        controller.mode == TapMode.normal && !view.rules[unit.type].assaults;
    final strikes = controller.mode == TapMode.strike;
    if (!fires &&
        !strikes &&
        (unit.movesLeft < 1 || controller.mode != TapMode.normal)) {
      return;
    }
    for (final pos
        in strikes
            ? view.strikeFields(unit)
            : fires
            ? view.fireFields(unit)
            : view.grid.neighbors(unit.pos)) {
      final chance = strikes
          // The same everywhere: shown only where it matters.
          ? view.contacts.contains(pos) || view.knownCities.containsKey(pos)
                ? view.strikeChance(unit, pos)
                : null
          : fires
          ? view.fireChance(unit, pos)
          : view.attackChance(unit, pos);
      if (chance == null) continue;
      final area = rectOf(pos);
      _badge(
        canvas,
        area.bottomCenter - Offset(0, area.height * 0.2),
        '${percentage(chance)}%',
        chanceColor(chance, Brightness.light),
      );
    }
  }

  /// Where the active unit can get to. Dark means no way back for aircraft.
  void _reach(Canvas canvas, Rect Function(int) rectOf, Reach reach) {
    void fill(Iterable<int> fields, Color color) {
      final path = Path();
      for (final pos in fields) {
        path.addRect(rectOf(pos));
      }
      canvas.drawPath(path, Paint()..color = color);
    }

    /// Lines around [fields], where the neighbours are not part of it.
    void border(Set<int> fields, Color color, {bool dashed = false}) {
      final grid = controller.view.grid;
      bool inside(int x, int y) =>
          x >= 0 &&
          y >= 0 &&
          x < grid.width &&
          y < grid.height &&
          fields.contains(grid.at(x, y));
      final path = Path();
      for (final pos in fields) {
        final x = grid.x(pos), y = grid.y(pos), r = rectOf(pos);
        for (final (free, a, b) in [
          (!inside(x, y - 1), r.topLeft, r.topRight),
          (!inside(x + 1, y), r.topRight, r.bottomRight),
          (!inside(x, y + 1), r.bottomLeft, r.bottomRight),
          (!inside(x - 1, y), r.topLeft, r.bottomLeft),
        ]) {
          if (!free) continue;
          final from = dashed ? Offset.lerp(a, b, 0.2)! : a;
          final to = dashed ? Offset.lerp(a, b, 0.8)! : b;
          path
            ..moveTo(from.dx, from.dy)
            ..lineTo(to.dx, to.dy);
        }
      }
      final w = math.max(1.5, camera.tile * 0.05);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.square;
      canvas
        ..drawPath(
          path,
          paint
            ..strokeWidth = w * 2
            ..color = const Color(0x55000000),
        )
        ..drawPath(
          path,
          paint
            ..strokeWidth = w
            ..color = color,
        );
    }

    fill(reach.now.difference(reach.stranded), const Color(0x38FFFFFF));
    fill(reach.stranded, const Color(0x66380F14));
    if (reach.oneWay.isNotEmpty) {
      border(
        {
          ...reach.oneWay,
          ...reach.later,
          ...reach.now,
          ?controller.selected?.pos,
        },
        oneWayColor,
        dashed: true,
      );
    }
    if (reach.later.isNotEmpty) {
      border({
        ...reach.later,
        ...reach.now.difference(reach.stranded),
        ?controller.selected?.pos,
      }, orderColor.withValues(alpha: 0.8));
    }
    border({...reach.now, ?controller.selected?.pos}, const Color(0xCCFFFFFF));
  }

  /// Faint lines between the known fields.
  void _grid(
    Canvas canvas,
    PlayerView view,
    Offset origin,
    (int, int, int, int) fields,
  ) {
    final (x0, y0, x1, y1) = fields;
    final grid = view.grid, t = camera.tile;
    final lines = Path();
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        if (view.terrain[grid.at(x, y)] == null) continue;
        final left = origin.dx + x * t, top = origin.dy + y * t;
        lines
          ..moveTo(left + t, top)
          ..lineTo(left + t, top + t)
          ..lineTo(left, top + t);
      }
    }
    canvas.drawPath(
      lines,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x1C000000),
    );
  }

  /// A burst of fire that turns into smoke.
  void _explosion(
    Canvas canvas,
    Offset center,
    double progress,
    int seed,
    double size,
  ) {
    final t = camera.tile * size;
    final fade = 1 - progress * progress;
    final random = math.Random(seed);
    for (var i = 0; i < 7; i++) {
      final way = Offset.fromDirection(
        random.nextDouble() * 2 * math.pi,
        t * (0.12 + 0.3 * random.nextDouble()) * (0.4 + progress),
      );
      canvas.drawCircle(
        center + way - Offset(0, t * 0.25 * progress),
        t * (0.18 + 0.2 * progress),
        Paint()..color = const Color(0xFF3A3632).withValues(alpha: 0.6 * fade),
      );
    }
    final radius = t * (0.4 + 0.5 * progress);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            Colors.white.withValues(alpha: fade),
            const Color(0xFFFFC838).withValues(alpha: 0.95 * fade),
            const Color(0xFFE5521B).withValues(alpha: 0.8 * fade),
            const Color(0x00E5521B),
          ],
          const [0, 0.35, 0.7, 1],
        ),
    );
    final sparks = Paint()
      ..strokeWidth = math.max(1, t * 0.035)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFE08A).withValues(alpha: fade);
    for (var i = 0; i < 9; i++) {
      final way = Offset.fromDirection(
        random.nextDouble() * 2 * math.pi,
        t * (0.8 + 0.6 * random.nextDouble()),
      );
      canvas.drawLine(
        center + way * progress,
        center + way * math.min(1, progress + 0.12),
        sparks,
      );
    }
  }

  void _health(Canvas canvas, Rect area, double share) {
    if (share >= 1) return;
    final w = area.width;
    final bar = Rect.fromLTWH(
      area.left + w * 0.15,
      area.bottom - w * 0.16,
      w * 0.7,
      math.max(3, w * 0.09),
    );
    canvas
      ..drawRect(bar.inflate(1), Paint()..color = Colors.black)
      ..drawRect(
        Rect.fromLTWH(bar.left, bar.top, bar.width * share, bar.height),
        Paint()
          ..color = share > 0.5
              ? const Color(0xFF7CD67C)
              : const Color(0xFFFF7043),
      );
  }

  void _ring(Canvas canvas, Rect area) {
    final r = RRect.fromRectAndRadius(
      area.deflate(1),
      Radius.circular(area.width * 0.2),
    );
    final w = math.max(2.0, area.width * 0.07);
    final paint = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawRRect(
        r,
        paint
          ..strokeWidth = w * 2
          ..color = Colors.black54,
      )
      ..drawRRect(
        r,
        paint
          ..strokeWidth = w
          ..color = Colors.white,
      );
  }

  /// The way being previewed or, without one, the way of the current order.
  void _route(Canvas canvas, Rect Function(int) rectOf, Unit unit) {
    if (controller.preview case final preview?) {
      if (preview.back case final back?) {
        _dots(canvas, rectOf, back, Colors.white60);
      }
      _dots(canvas, rectOf, preview.path ?? const [], Colors.white);
      _goal(canvas, rectOf(preview.target), preview.path != null);
    } else if (controller.planned case final planned?) {
      if (planned.back case final back? when back.isNotEmpty) {
        _dots(canvas, rectOf, back, orderColor.withValues(alpha: 0.6));
        _goal(canvas, rectOf(back.last), true, orderColor);
      }
      _dots(canvas, rectOf, planned.path ?? const [], orderColor);
      _goal(canvas, rectOf(planned.target), planned.path != null, orderColor);
    }
  }

  void _dots(
    Canvas canvas,
    Rect Function(int) rectOf,
    List<int> path,
    Color color,
  ) {
    final radius = math.max(2.0, camera.tile * 0.1);
    final edge = Paint()..color = Colors.black.withValues(alpha: color.a * 0.6);
    final dot = Paint()..color = color;
    for (final pos in path) {
      final center = rectOf(pos).center;
      canvas
        ..drawCircle(center, radius + math.max(1, radius * 0.4), edge)
        ..drawCircle(center, radius, dot);
    }
  }

  /// A ring around a destination, red if there is no way.
  void _goal(
    Canvas canvas,
    Rect area,
    bool reachable, [
    Color color = Colors.white,
  ]) {
    final t = camera.tile;
    final width = math.max(2.0, t * 0.07);
    final paint = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawCircle(
        area.center,
        t * 0.36,
        paint
          ..strokeWidth = width * 2
          ..color = Colors.black54,
      )
      ..drawCircle(
        area.center,
        t * 0.36,
        paint
          ..strokeWidth = width
          ..color = reachable ? color : const Color(0xFFFF5252),
      );
  }

  /// The border of a rally area with its letter in the corner.
  Rect _area(
    Canvas canvas,
    Rect Function(int) rectOf,
    RallyArea area,
    Color color,
  ) {
    final grid = controller.view.grid, t = camera.tile;
    final fields = grid.within(area.center, area.radius);
    final frame = rectOf(fields.first)
        .expandToInclude(rectOf(fields.last))
        .deflate(t * 0.06);
    final width = math.max(1.5, t * 0.06);
    final shape = RRect.fromRectAndRadius(frame, Radius.circular(t * 0.3));
    final paint = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawRRect(shape, Paint()..color = color.withValues(alpha: 0.12))
      ..drawRRect(
        shape,
        paint
          ..strokeWidth = width * 2
          ..color = Colors.black38,
      )
      ..drawRRect(
        shape,
        paint
          ..strokeWidth = width
          ..color = color,
      );
    if (t >= 12 && area.id >= 0) {
      _badge(canvas, frame.bottomRight, area.name, const Color(0xFF8D6E00));
    }
    return frame;
  }

  void _rally(Canvas canvas, Offset city, Rect area) {
    final w = area.width;
    final foot = area.center + Offset(-w * 0.12, w * 0.3);
    final top = foot - Offset(0, w * 0.62);
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = math.max(2, w * 0.07)
      ..strokeCap = StrokeCap.round;
    final cloth = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(top.dx + w * 0.42, top.dy + w * 0.16)
      ..lineTo(top.dx, top.dy + w * 0.32)
      ..close();
    canvas
      ..drawLine(city, foot, line)
      ..drawLine(foot, top, line)
      ..drawPath(cloth, Paint()..color = const Color(0xFFFFC107));
  }

  /// An arrow that ends short of the middle of the destination.
  void _airRoute(Canvas canvas, Offset from, Offset to) {
    final t = camera.tile;
    final way = to - from;
    final ahead = way / way.distance;
    final aside = Offset(-ahead.dy, ahead.dx);
    // Routes there and back lie next to each other.
    final start = from + aside * t * 0.12;
    final tip = to + aside * t * 0.12 - ahead * t * 0.2;
    final back = tip - ahead * t * 0.4;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(tip.dx, tip.dy)
      ..moveTo((back + aside * t * 0.22).dx, (back + aside * t * 0.22).dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo((back - aside * t * 0.22).dx, (back - aside * t * 0.22).dy);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        path,
        paint
          ..strokeWidth = math.max(4, t * 0.15)
          ..color = Colors.black54,
      )
      ..drawPath(
        path,
        paint
          ..strokeWidth = math.max(2, t * 0.08)
          ..color = const Color(0xFFFFC107),
      );
  }

  /// Below a city, legible on any ground.
  void _name(Canvas canvas, Rect area, String text) {
    final size = (camera.tile * 0.25).clamp(10, 15).round();
    TextPainter paint(Color color, Paint? outline) => _texts.putIfAbsent(
      (text, size, color),
      () => TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: outline == null ? color : null,
            foreground: outline,
            fontSize: size.toDouble(),
            height: 1,
            fontFamily: 'Oswald',
            letterSpacing: 0.3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
    final outline = paint(
      Colors.black,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xCC0D1822),
    );
    final at = area.bottomCenter - Offset(outline.width / 2, size * 0.3);
    outline.paint(canvas, at);
    paint(Colors.white, null).paint(canvas, at);
  }

  void _badge(Canvas canvas, Offset corner, String text, Color color) {
    final size = (camera.tile * 0.3).clamp(9, 20).round();
    final painter = _texts.putIfAbsent(
      (text, size, color),
      () => TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: Colors.white,
            fontSize: size.toDouble(),
            height: 1,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
    final radius = size * 0.68;
    final center = corner + Offset(0, radius * 0.6);
    final width = math.max(radius * 2, painter.width + radius * 0.8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: width, height: radius * 2),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(MapPainter old) =>
      old.controller != controller ||
      old.camera != camera ||
      old.flashes != flashes ||
      old.struck != struck ||
      old.moves != moves;
}
