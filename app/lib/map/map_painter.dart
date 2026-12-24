import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../theme.dart';
import 'camera.dart';
import 'glyphs.dart';

/// Draws the visible part of the map from a player's view.
class MapPainter extends CustomPainter {
  MapPainter({
    required this.controller,
    required this.camera,
    required this.flashes,
    required this.flash,
  }) : super(repaint: Listenable.merge([controller, camera, flash]));

  final GameController controller;
  final MapCamera camera;

  /// Fields where something was just fought over.
  final Set<int> flashes;

  /// Progress of the flash from 0 to 1.
  final Animation<double> flash;

  static const _outside = Color(0xFF3A424C);
  static const _unknown = Color(0xFF14181D);
  static const _sea = Color(0xFF3E7CA6);
  static const _seaFog = Color(0xFF2B5673);
  static const _land = Color(0xFF7FA35A);
  static const _landFog = Color(0xFF566E3F);

  static final Map<(String, int, Color), TextPainter> _texts = {};

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.session.locked) return;
    canvas.clipRect(Offset.zero & size);
    final view = controller.view;
    final grid = view.grid;
    final t = camera.tile;
    final origin = camera.toScreen(0, 0);
    // The edge of the world must not look like unexplored territory.
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = _outside)
      ..drawRect(
        origin & Size(grid.width * t, grid.height * t),
        Paint()..color = _unknown,
      );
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
    bool onScreen(int pos) {
      final x = grid.x(pos), y = grid.y(pos);
      return x >= x0 && x <= x1 && y >= y0 && y <= y1;
    }

    // Terrain, joining equal neighbours to save drawing calls.
    Color colorAt(int pos) => switch (view.terrain[pos]) {
      null => _unknown,
      Terrain.sea => view.visible.contains(pos) ? _sea : _seaFog,
      Terrain.land => view.visible.contains(pos) ? _land : _landFog,
    };
    final fill = Paint()..isAntiAlias = false;
    for (var y = y0; y <= y1; y++) {
      var start = x0;
      while (start <= x1) {
        final color = colorAt(grid.at(start, y));
        var end = start + 1;
        while (end <= x1 && colorAt(grid.at(end, y)) == color) {
          end++;
        }
        if (color != _unknown) {
          canvas.drawRect(
            Rect.fromLTRB(
              origin.dx + start * t,
              origin.dy + y * t,
              origin.dx + end * t + 0.5,
              origin.dy + (y + 1) * t + 0.5,
            ),
            fill..color = color,
          );
        }
        start = end;
      }
    }

    // Coast lines and a faint grid.
    final coast = Path(), lines = Path();
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final here = view.terrain[grid.at(x, y)];
        if (here == null) continue;
        final left = origin.dx + x * t, top = origin.dy + y * t;
        if (x + 1 < grid.width) {
          final right = view.terrain[grid.at(x + 1, y)];
          (right != null && right != here ? coast : lines)
            ..moveTo(left + t, top)
            ..lineTo(left + t, top + t);
        }
        if (y + 1 < grid.height) {
          final below = view.terrain[grid.at(x, y + 1)];
          (below != null && below != here ? coast : lines)
            ..moveTo(left, top + t)
            ..lineTo(left + t, top + t);
        }
      }
    }
    final stroke = Paint()..style = PaintingStyle.stroke;
    if (t > 24) {
      canvas.drawPath(
        lines,
        stroke
          ..strokeWidth = 1
          ..color = const Color(0x18000000),
      );
    }
    canvas.drawPath(
      coast,
      stroke
        ..strokeWidth = math.max(1, t * 0.05)
        ..color = const Color(0xFFE6D9A8),
    );

    final selected = controller.selected;
    final garrison = <int, int>{};
    final top = <int, Unit>{};
    final cargo = <int, int>{};
    // Drawn last, so that the ring around the active unit leaves them legible.
    final counts = <VoidCallback>[];
    for (final u in view.units.values) {
      garrison.update(u.pos, (n) => n + 1, ifAbsent: () => 1);
      if (u.host != null) {
        cargo.update(u.host!, (n) => n + 1, ifAbsent: () => 1);
        continue;
      }
      if (top[u.pos] == null || u.id == selected?.id) top[u.pos] = u;
    }

    for (final e in view.knownCities.entries) {
      if (!onScreen(e.key)) continue;
      final own = view.ownCities[e.key];
      _city(canvas, rectOf(e.key), colorOf(e.value));
      if (t < 20) continue;
      if (own != null && own.production == null) {
        _badge(canvas, rectOf(e.key).topLeft, '!', const Color(0xFFC62828));
      }
      if (view.scouted[e.key]?.production case final type? when own == null) {
        final area = rectOf(e.key);
        counts.add(
          () => paintUnitBadge(
            canvas,
            type,
            Colors.black87,
            Rect.fromLTWH(
              area.left + t * 0.55,
              area.top + t * 0.55,
              t * 0.45,
              t * 0.45,
            ),
          ),
        );
      }
      final count = garrison[e.key] ?? 0;
      if (own != null && count > 0) {
        counts.add(
          () =>
              _badge(canvas, rectOf(e.key).topRight, '$count', Colors.black87),
        );
      }
    }

    for (final e in view.sightings.entries) {
      if (!onScreen(e.key)) continue;
      paintUnitBadge(
        canvas,
        e.value.type,
        colorOf(e.value.owner),
        rectOf(e.key).deflate(t * 0.12),
        opacity: view.contacts.contains(e.key) ? 1 : 0.45,
      );
    }

    for (final u in top.values) {
      final isSelected = u.id == selected?.id;
      if (!onScreen(u.pos)) continue;
      // Inside a city only the active unit is drawn.
      if (view.ownCities.containsKey(u.pos) && !isSelected) continue;
      final area = rectOf(u.pos);
      final tired = u.movesLeft == 0 && view.isMyTurn;
      paintUnitBadge(
        canvas,
        u.type,
        Color.lerp(colorOf(u.owner), Colors.black, tired ? 0.35 : 0)!,
        area.deflate(t * 0.12),
      );
      if (t < 20) continue;
      _health(canvas, area, u.hp / view.rules[u.type].hp);
      if (cargo[u.id] case final n?) {
        // At the bottom, as the top shows how many units are in a city.
        counts.add(
          () => _badge(
            canvas,
            area.bottomRight - Offset(0, t * 0.12),
            '$n/${view.rules.capacity(u.type, u.hp)}',
            Colors.black87,
          ),
        );
      }
      if (u.order case final order?) {
        final sign = switch (order) {
          Sentry() => 'z',
          Explore() => '?',
          GoTo() || GoHome() => '»',
          Loading() => '+',
          Patrol() => '↔',
        };
        _badge(canvas, area.topLeft, sign, Colors.black87);
      }
    }

    // A carried unit is shown on top of its ship while it is active.
    if (selected != null && selected.host != null && onScreen(selected.pos)) {
      paintUnitBadge(
        canvas,
        selected.type,
        colorOf(selected.owner),
        rectOf(selected.pos).deflate(t * 0.2),
      );
    }
    if (selected != null) {
      _route(canvas, rectOf, selected);
      _ring(canvas, rectOf(selected.pos));
    }
    if (view.ownCities[controller.rallyShown] case City(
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
    for (final draw in counts) {
      draw();
    }

    if (flash.value < 1) {
      for (final pos in flashes) {
        final r = rectOf(pos);
        canvas.drawCircle(
          r.center,
          t * (0.3 + flash.value * 0.6),
          Paint()
            ..color = const Color(0xFFFFC107)
                .withValues(alpha: 0.85 * (1 - flash.value)),
        );
      }
    }
  }

  void _city(Canvas canvas, Rect area, Color color) {
    final r = area.deflate(area.width * 0.08);
    canvas
      ..drawRect(r, Paint()..color = color)
      ..drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, r.width * 0.06)
          ..color = Colors.black87,
      );
    final w = r.width, white = Paint()..color = Colors.white;
    Rect house(double l, double top, double right) => Rect.fromLTRB(
      r.left + w * l,
      r.top + w * top,
      r.left + w * right,
      r.top + w * 0.84,
    );
    canvas
      ..drawRect(house(0.16, 0.5, 0.36), white)
      ..drawRect(house(0.4, 0.22, 0.62), white)
      ..drawRect(house(0.66, 0.4, 0.84), white);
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

  void _route(Canvas canvas, Rect Function(int) rectOf, Unit unit) {
    final preview = controller.preview;
    if (preview == null) return;
    final t = camera.tile;
    final path = preview.path;
    if (path != null) {
      final dot = Paint()..color = Colors.white;
      for (final pos in path) {
        canvas.drawCircle(rectOf(pos).center, math.max(2, t * 0.09), dot);
      }
    }
    canvas.drawCircle(
      rectOf(preview.target).center,
      t * 0.36,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, t * 0.07)
        ..color = path == null ? const Color(0xFFFF5252) : Colors.white,
    );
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
      old.flashes != flashes;
}
