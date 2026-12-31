import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/painting.dart';

/// Where the player saw a fight. Every turn it fades a little more.
///
/// Everything comes from what the player was told, and nothing of it is
/// stored: it is only there to look at.
class Traces {
  /// For how many turns something is to be seen.
  static const turns = 3;

  /// By player, as several may share the device, and by field.
  final Map<int, Map<int, int>> _seen = {};

  /// Takes in the [report] of a turn. Doing so again changes nothing.
  void note(PlayerView view, List<GameEvent> report) {
    final seen = _seen[view.player] ??= {};
    seen.removeWhere((_, turn) => view.turn - turn >= turns);
    for (final e in report) {
      final pos = switch (e) {
        Combat(:final pos) || MineStruck(:final pos) => pos,
        Shelled(:final pos, :final damage) when damage > 0 => pos,
        NuclearStrike(:final pos, worked: true) => pos,
        CityAttacked(:final city, :final result)
            when result != CityAttackResult.missed &&
                result != CityAttackResult.repelled =>
          city,
        _ => null,
      };
      if (pos != null) seen[pos] = view.turn;
    }
  }

  /// How fresh the traces are, from 1 down to 0, by field.
  Map<int, double> of(PlayerView view) => {
    for (final MapEntry(key: pos, value: turn)
        in (_seen[view.player] ?? const {}).entries)
      if (view.turn - turn < turns) pos: 1 - (view.turn - turn) / turns,
  };
}

/// Burnt ground, or what is left of a ship.
void paintWreck(
  Canvas canvas,
  Rect field,
  double freshness, {
  bool sea = false,
}) {
  final w = field.width;
  final dark = Color.fromRGBO(24, 26, 28, 0.62 * freshness);
  canvas
    ..save()
    ..translate(field.left, field.top)
    ..scale(w);
  final beam = Paint()
    ..color = dark
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 0.05;
  if (sea) {
    canvas
      // Oil on the water.
      ..drawOval(
        const Rect.fromLTRB(0.14, 0.5, 0.88, 0.86),
        Paint()..color = Color.fromRGBO(10, 24, 36, 0.45 * freshness),
      )
      // The bow still sticks out.
      ..drawPath(
        Path()
          ..moveTo(0.3, 0.68)
          ..lineTo(0.42, 0.34)
          ..lineTo(0.6, 0.66)
          ..close(),
        Paint()..color = dark,
      )
      ..drawLine(const Offset(0.66, 0.72), const Offset(0.8, 0.68), beam)
      ..drawLine(const Offset(0.2, 0.78), const Offset(0.3, 0.8), beam);
  } else {
    canvas
      ..drawOval(
        const Rect.fromLTRB(0.16, 0.52, 0.86, 0.9),
        Paint()..color = Color.fromRGBO(36, 28, 20, 0.5 * freshness),
      )
      ..drawLine(const Offset(0.3, 0.76), const Offset(0.46, 0.62), beam)
      ..drawLine(const Offset(0.42, 0.78), const Offset(0.62, 0.72), beam)
      ..drawLine(const Offset(0.6, 0.62), const Offset(0.7, 0.76), beam);
  }
  canvas.restore();
}

/// Smoke that drifts to the right. It becomes thinner before it is gone.
void paintSmoke(Canvas canvas, Rect field, double freshness) {
  final w = field.width;
  final from = Offset(field.left + w * 0.48, field.top + w * 0.6);
  final puffs = math.max(2, (5 * freshness).round());
  for (var i = 0; i < puffs; i++) {
    final up = i / 5;
    canvas.drawCircle(
      from + Offset(w * (0.05 + 0.5 * up * up), -w * 0.62 * up),
      w * (0.08 + 0.12 * up),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF2B2B2B),
          const Color(0xFF8E8E8E),
          up,
        )!.withValues(alpha: (0.62 - 0.4 * up) * freshness),
    );
  }
}
