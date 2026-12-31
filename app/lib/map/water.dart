import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../game_controller.dart';
import '../settings.dart';
import 'camera.dart';

const _power = MethodChannel('fogfront/power');

/// Whether the phone tries to make its battery last. Only Android tells.
Future<bool> isSavingPower() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    return await _power.invokeMethod<bool>('saving') ?? false;
  } on Exception {
    return false;
  }
}

/// Glints on the sea that come and go slowly. They only show where the player
/// can see right now; everywhere else the sea stands still like the memory it
/// is.
class WaterPainter extends CustomPainter {
  WaterPainter({
    required this.controller,
    required this.camera,
    required this.time,
  }) : super(repaint: Listenable.merge([controller, camera, settings, time]));

  final GameController controller;
  final MapCamera camera;

  /// In seconds.
  final ValueListenable<double> time;

  /// On smaller fields there is nothing to see.
  static const minTile = 24.0;

  /// Glints of about the same strength are drawn at once.
  static const _strengths = 4;

  static double _random(int x, int y, int salt) {
    final h = (x * 7919 + y * 104729 + salt * 1299709) % 65521;
    return (h * 251 % 65521) / 65521;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = camera.tile;
    if (controller.session.locked ||
        !settings[Setting.liveMap] ||
        t < minTile) {
      return;
    }
    canvas.clipRect(Offset.zero & size);
    final view = controller.view, grid = view.grid;
    final origin = camera.toScreen(0, 0);
    final x0 = math.max(0, (-origin.dx / t).floor());
    final y0 = math.max(0, (-origin.dy / t).floor());
    final x1 = math.min(grid.width - 1, ((size.width - origin.dx) / t).floor());
    final y1 = math.min(
      grid.height - 1,
      ((size.height - origin.dy) / t).floor(),
    );
    final paths = [for (var i = 0; i < _strengths; i++) Path()];
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final pos = grid.at(x, y);
        if (view.terrain[pos] != Terrain.sea ||
            !view.visible.contains(pos) ||
            view.groundAt(pos) == Ground.waste) {
          continue;
        }
        final pace = 5 + 4 * _random(x, y, 1);
        final life = (time.value / pace + _random(x, y, 2)) % 1;
        final strength = math.sin(math.pi * life);
        final level = (strength * strength * _strengths).floor();
        if (level == 0) continue;
        final cx = x + 0.16 + 0.3 * _random(x, y, 3) + 0.2 * life;
        final cy = y + 0.25 + 0.5 * _random(x, y, 4);
        paths[math.min(level, _strengths - 1)]
          ..moveTo(cx, cy)
          ..quadraticBezierTo(cx + 0.08, cy - 0.08, cx + 0.16, cy)
          ..quadraticBezierTo(cx + 0.24, cy - 0.08, cx + 0.32, cy);
      }
    }
    canvas
      ..translate(origin.dx, origin.dy)
      ..scale(t);
    for (var i = 1; i < _strengths; i++) {
      canvas.drawPath(
        paths[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.03
          ..color = Color.fromRGBO(255, 255, 255, 0.09 * i),
      );
    }
  }

  @override
  bool shouldRepaint(WaterPainter old) =>
      old.controller != controller || old.camera != camera || old.time != time;
}
