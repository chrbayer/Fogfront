import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../settings.dart';
import '../theme.dart';
import 'camera.dart';

/// How much room the overview takes, zero if it is not needed.
Size overviewSize(MapCamera camera) {
  final area = camera.size, grid = camera.grid;
  if (!settings[Setting.overview] ||
      area.isEmpty ||
      // Without room to the sides it could not get out of the way.
      camera.visible.width >= grid.width) {
    return Size.zero;
  }
  final scale = math.min(
    math.min(area.width * 0.36, 240) / grid.width,
    math.min(area.height * 0.3, 200) / grid.height,
  );
  return Size(grid.width * scale, grid.height * scale);
}

/// The whole map in a corner. A tap or drag moves the big one.
class Overview extends StatelessWidget {
  const Overview({super.key, required this.controller, required this.camera});

  final GameController controller;
  final MapCamera camera;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([camera, settings]),
    builder: (context, _) {
      final size = overviewSize(camera);
      if (size.isEmpty) return const SizedBox();
      void go(Offset at) =>
          camera.moveTo(at * (camera.grid.width / size.width));
      return Semantics(
        label: AppLocalizations.of(context).showOverview,
        child: Listener(
          onPointerDown: (_) => camera.holdCorner(true),
          onPointerUp: (_) => camera.holdCorner(false),
          onPointerCancel: (_) => camera.holdCorner(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => go(d.localPosition),
            onPanUpdate: (d) => go(d.localPosition),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: paper, width: 1.5),
              ),
              child: CustomPaint(
                size: size,
                foregroundPainter: _FramePainter(camera),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: size,
                    painter: OverviewPainter(controller),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

const _sea = Color(0xFF2F739B);
const _land = Color(0xFF86A860);
const _unknown = Color(0xFF0D1822);

/// Draws the ground of a small map; unknown fields have no terrain.
void paintLand(
  Canvas canvas,
  Size size,
  Grid grid,
  Terrain? Function(int pos) terrainAt, [
  Ground Function(int pos)? groundAt,
]) {
  final t = size.width / grid.width;
  canvas
    ..clipRect(Offset.zero & size)
    ..drawRect(Offset.zero & size, Paint()..color = _unknown);
  // Slightly too large, so no seams are left between the fields.
  final sea = Path(), land = Path();
  for (var y = 0; y < grid.height; y++) {
    for (var x = 0, end = 0; x < grid.width; x = end) {
      final terrain = terrainAt(grid.at(x, y));
      end = x + 1;
      while (end < grid.width && terrainAt(grid.at(end, y)) == terrain) {
        end++;
      }
      if (terrain == null) continue;
      (terrain == Terrain.sea ? sea : land).addRect(
        Rect.fromLTRB(x * t, y * t, end * t + 0.3, (y + 1) * t + 0.3),
      );
    }
  }
  canvas
    ..drawPath(sea, Paint()..color = _sea)
    ..drawPath(land, Paint()..color = _land);
  if (groundAt == null) return;
  for (var pos = 0; pos < grid.size; pos++) {
    if (terrainAt(pos) == null) continue;
    final color = groundColors[groundAt(pos)];
    if (color == null) continue;
    canvas.drawRect(
      Rect.fromLTWH(grid.x(pos) * t, grid.y(pos) * t, t + 0.3, t + 0.3),
      Paint()..color = color,
    );
  }
}

/// Everything that is not just green, on small maps.
const groundColors = {
  Ground.forest: Color(0xFF4F7A3A),
  Ground.hills: Color(0xFFA3A65E),
  Ground.river: Color(0xFF4F93B0),
  Ground.swamp: Color(0xFF5D8377),
  Ground.desert: Color(0xFFDCC381),
  Ground.mountain: Color(0xFF8D8778),
  Ground.peak: Color(0xFFDDE3E8),
  Ground.deep: Color(0xFF1B4766),
  Ground.waste: Color(0xFF3B3532),
};

/// Draws what is on a small map: dots for units and squares for cities.
class OverviewPen {
  OverviewPen(this._canvas, this._grid, double width, {this.largest = 3})
    : _t = width / _grid.width;

  final Canvas _canvas;
  final Grid _grid;
  final double _t;

  final double largest;

  /// The radius of a unit.
  double get small => (_t * 0.5).clamp(1.3, largest);

  Offset at(int pos) =>
      Offset((_grid.x(pos) + 0.5) * _t, (_grid.y(pos) + 0.5) * _t);

  void unit(int pos, Color color, {double opacity = 1}) => _canvas
    ..drawCircle(
      at(pos),
      small + 0.8,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    )
    ..drawCircle(
      at(pos),
      small,
      Paint()..color = color.withValues(alpha: opacity),
    );

  void city(int pos, Color color) {
    final area = Rect.fromCircle(center: at(pos), radius: small + 0.7);
    _canvas
      ..drawRect(area.inflate(0.9), Paint()..color = Colors.white)
      ..drawRect(area, Paint()..color = color);
  }
}

class OverviewPainter extends CustomPainter {
  OverviewPainter(this.controller)
    : super(repaint: Listenable.merge([controller, settings]));

  final GameController controller;

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.session.locked) return;
    final view = controller.view;
    final grid = view.grid;
    paintLand(
      canvas,
      size,
      grid,
      (pos) => view.terrain[pos],
      view.ground.isEmpty ? null : view.groundAt,
    );
    final pen = OverviewPen(canvas, grid, size.width);
    for (final u in view.units.values) {
      if (u.host == null &&
          (u.flight != null || !view.ownCities.containsKey(u.pos))) {
        pen.unit(u.pos, colorOf(u.owner));
      }
    }
    // Old sightings are fainter, as on the big map.
    for (final MapEntry(key: pos, value: seen) in view.sightings.entries) {
      pen.unit(
        pos,
        colorOf(seen.owner),
        opacity: view.contacts.contains(pos) ? 1 : 0.4,
      );
    }
    for (final p in controller.passedBy) {
      pen.unit(p.path.last, colorOf(p.owner), opacity: 0.4);
    }
    for (final MapEntry(key: pos, value: seen) in view.sky.entries) {
      pen.unit(pos, colorOf(seen.owner));
    }
    for (final pos in view.knownCities.keys) {
      pen.city(pos, colorOf(controller.ownerOf(pos)));
    }
  }

  @override
  bool shouldRepaint(OverviewPainter old) => old.controller != controller;
}

/// What the big map shows right now.
class _FramePainter extends CustomPainter {
  _FramePainter(this.camera) : super(repaint: camera);
  final MapCamera camera;

  @override
  void paint(Canvas canvas, Size size) {
    final t = size.width / camera.grid.width;
    final v = camera.visible;
    final frame = Rect.fromLTRB(
      v.left * t,
      v.top * t,
      v.right * t,
      v.bottom * t,
    ).intersect((Offset.zero & size).deflate(1));
    final paint = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawRect(
        frame,
        paint
          ..strokeWidth = 3
          ..color = Colors.black54,
      )
      ..drawRect(
        frame,
        paint
          ..strokeWidth = 1.5
          ..color = const Color(0xFFFFC107),
      );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.camera != camera;
}
