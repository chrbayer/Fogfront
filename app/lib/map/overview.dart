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
  if (!settings[Setting.overview] || area.isEmpty || camera.showsAll) {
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
      );
    },
  );
}

class OverviewPainter extends CustomPainter {
  OverviewPainter(this.controller)
    : super(repaint: Listenable.merge([controller, settings]));

  final GameController controller;

  static const _sea = Color(0xFF2F739B);
  static const _land = Color(0xFF86A860);
  static const _unknown = Color(0xFF0D1822);

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.session.locked) return;
    final view = controller.view;
    final grid = view.grid;
    final t = size.width / grid.width;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = _unknown);
    // Slightly too large, so no seams are left between the fields.
    final sea = Path(), land = Path();
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0, end = 0; x < grid.width; x = end) {
        final terrain = view.terrain[grid.at(x, y)];
        end = x + 1;
        while (end < grid.width && view.terrain[grid.at(end, y)] == terrain) {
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

    Offset at(int pos) =>
        Offset((grid.x(pos) + 0.5) * t, (grid.y(pos) + 0.5) * t);
    void dot(int pos, Color color, double radius, {double opacity = 1}) =>
        canvas
          ..drawCircle(
            at(pos),
            radius + 0.8,
            Paint()..color = Colors.white.withValues(alpha: opacity),
          )
          ..drawCircle(
            at(pos),
            radius,
            Paint()..color = color.withValues(alpha: opacity),
          );
    final small = (t * 0.5).clamp(1.3, 3.0).toDouble();
    for (final u in view.units.values) {
      if (u.host == null && !view.ownCities.containsKey(u.pos)) {
        dot(u.pos, colorOf(u.owner), small);
      }
    }
    // Old sightings are fainter, as on the big map.
    for (final MapEntry(key: pos, value: seen) in view.sightings.entries) {
      dot(
        pos,
        colorOf(seen.owner),
        small,
        opacity: view.contacts.contains(pos) ? 1 : 0.4,
      );
    }
    for (final MapEntry(key: pos, value: owner) in view.knownCities.entries) {
      final area = Rect.fromCircle(center: at(pos), radius: small + 0.7);
      canvas
        ..drawRect(area.inflate(0.9), Paint()..color = Colors.white)
        ..drawRect(area, Paint()..color = colorOf(owner));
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
