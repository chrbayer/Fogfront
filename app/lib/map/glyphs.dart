import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

/// Outlines of all units on a 24 x 24 grid. Drawn in code, so they are sharp
/// at every zoom level and free of foreign artwork.
final Map<UnitType, Path> _glyphs = {
  UnitType.army: _army(),
  UnitType.fighter: _fighter(),
  UnitType.destroyer: _ship(
    from: 3,
    to: 21,
    parts: const [
      Rect.fromLTRB(10, 9, 14, 14),
      Rect.fromLTRB(11.5, 5, 12.5, 9),
      Rect.fromLTRB(5.5, 12, 8.5, 14),
    ],
  ),
  UnitType.submarine: _submarine(),
  UnitType.transport: _ship(
    from: 2,
    to: 22,
    parts: const [
      Rect.fromLTRB(4.5, 9.5, 8, 14),
      Rect.fromLTRB(8.7, 9.5, 12.2, 14),
      Rect.fromLTRB(12.9, 9.5, 16.4, 14),
      Rect.fromLTRB(17.2, 6.5, 19.5, 14),
    ],
  ),
  UnitType.cruiser: _ship(
    from: 2,
    to: 22,
    parts: const [
      Rect.fromLTRB(8, 9, 11, 14),
      Rect.fromLTRB(12.5, 7, 15.5, 14),
      Rect.fromLTRB(13.5, 4, 14.5, 7),
      Rect.fromLTRB(4, 11.5, 7, 14),
      Rect.fromLTRB(2, 12, 5, 13),
    ],
  ),
  UnitType.carrier: _carrier(),
  UnitType.battleship: _ship(
    from: 1,
    to: 23,
    depth: 6,
    parts: const [
      Rect.fromLTRB(9.5, 6, 14.5, 14),
      Rect.fromLTRB(11.2, 2.5, 12.8, 6),
      Rect.fromLTRB(4.5, 11, 8.5, 14),
      Rect.fromLTRB(1.5, 11.7, 5, 12.8),
      Rect.fromLTRB(15.5, 11, 19.5, 14),
      Rect.fromLTRB(19, 11.7, 22.5, 12.8),
    ],
  ),
};

/// Helmet.
Path _army() => Path()
  ..moveTo(4, 14)
  ..arcToPoint(const Offset(20, 14), radius: const Radius.circular(8))
  ..close()
  ..addRRect(
    RRect.fromLTRBR(2.5, 14.8, 21.5, 17.6, const Radius.circular(1.4)),
  );

/// Aircraft seen from above, nose up.
Path _fighter() => Path()
  ..moveTo(12, 2)
  ..lineTo(13.6, 8)
  ..lineTo(22, 14)
  ..lineTo(22, 16)
  ..lineTo(13.6, 13.6)
  ..lineTo(13.2, 18)
  ..lineTo(16, 20.5)
  ..lineTo(16, 22)
  ..lineTo(12, 20.8)
  ..lineTo(8, 22)
  ..lineTo(8, 20.5)
  ..lineTo(10.8, 18)
  ..lineTo(10.4, 13.6)
  ..lineTo(2, 16)
  ..lineTo(2, 14)
  ..lineTo(10.4, 8)
  ..close();

Path _ship({
  required double from,
  required double to,
  required List<Rect> parts,
  double depth = 5,
}) {
  final path = Path()
    ..moveTo(from, 14.8)
    ..lineTo(to, 14.8)
    ..lineTo(to - 3, 14.8 + depth)
    ..lineTo(from + 3, 14.8 + depth)
    ..close();
  parts.forEach(path.addRect);
  return path;
}

Path _submarine() => Path()
  ..addRRect(RRect.fromLTRBR(2, 11.5, 22, 18, const Radius.circular(3.2)))
  ..addRect(const Rect.fromLTRB(10, 7.5, 14.5, 11.7))
  ..addRect(const Rect.fromLTRB(11.2, 4.5, 12.2, 7.6));

/// Long flat deck with a small tower.
Path _carrier() => Path()
  ..addRect(const Rect.fromLTRB(1, 11.5, 23, 14))
  ..moveTo(3, 14.8)
  ..lineTo(21.5, 14.8)
  ..lineTo(18.5, 19.8)
  ..lineTo(5.5, 19.8)
  ..close()
  ..addRect(const Rect.fromLTRB(14.5, 7, 18, 11.5))
  ..addRect(const Rect.fromLTRB(15.8, 4, 16.8, 7));

void paintGlyph(Canvas canvas, UnitType type, Rect area, Paint paint) {
  final scale = math.min(area.width, area.height) / 24;
  canvas
    ..save()
    ..translate(area.center.dx - 12 * scale, area.center.dy - 12 * scale)
    ..scale(scale)
    ..drawPath(_glyphs[type]!, paint)
    ..restore();
}

/// The coloured badge of a unit, as on the map.
void paintUnitBadge(
  Canvas canvas,
  UnitType type,
  Color color,
  Rect area, {
  double opacity = 1,
}) {
  final shape = RRect.fromRectAndRadius(
    area,
    Radius.circular(area.width * 0.22),
  );
  canvas
    ..drawRRect(shape, Paint()..color = color.withValues(alpha: opacity))
    ..drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, area.width * 0.05)
        ..color = Colors.black.withValues(alpha: 0.55 * opacity),
    );
  paintGlyph(
    canvas,
    type,
    area.deflate(area.width * 0.1),
    Paint()..color = Colors.white.withValues(alpha: opacity),
  );
}

class UnitBadge extends StatelessWidget {
  const UnitBadge(this.type, this.color, {super.key, this.size = 36});

  final UnitType type;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _BadgePainter(type, color));
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter(this.type, this.color);
  final UnitType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      paintUnitBadge(canvas, type, color, (Offset.zero & size).deflate(1));

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.type != type || old.color != color;
}
