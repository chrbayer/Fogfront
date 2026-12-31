import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../map/glyphs.dart';
import '../session/campaign.dart';
import '../theme.dart';

/// The place of a mission, painted like the title.
class MissionScenery extends StatelessWidget {
  const MissionScenery(this.id, {super.key});
  final MissionId id;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _MissionPainter(id),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}

const _ink = Color(0xFF0C1620);

/// Places are counted in heights of the picture, sideways from its middle.
class _MissionPainter extends CustomPainter {
  const _MissionPainter(this.id);
  final MissionId id;

  @override
  void paint(Canvas canvas, Size size) => _Scene(canvas, size).paint(id);

  @override
  bool shouldRepaint(_MissionPainter old) => old.id != id;
}

class _Scene {
  _Scene(this.canvas, Size size) : w = size.width, h = size.height;
  final Canvas canvas;
  final double w, h;

  /// How far the picture reaches to each side.
  double get side => w / 2 / h;

  Offset at(double x, double y) => Offset(w / 2 + x * h, y * h);

  void paint(MissionId id) => switch (id) {
    MissionId.sandvik => _sandvik(),
    MissionId.brennholm => _brennholm(),
    MissionId.convoy => _convoy(),
    MissionId.crow => _crow(),
    MissionId.shipyards => _shipyards(),
    MissionId.varnstadt => _varnstadt(),
  };

  // ------------------------------------------------------------- The places

  /// Moonlight, fog and an island without a light.
  void _sandvik() {
    _sky(const [Color(0xFF0B1826), Color(0xFF24435A), Color(0xFF7C95A0)], 0.66);
    _stars(0.4);
    _light(at(-0.62, 0.24), 0.085, const Color(0xFFEAF0E4), 0.5);
    _hills(const Color(0xFF2A4456), 0.66, 0.2, from: 0.15, seed: 3);
    _sea(const [Color(0xFF5F7C8A), Color(0xFF1B3446), Color(0xFF0B1826)], 0.66);
    _glitter(-0.62, 0.66, const Color(0xFFEAF0E4));
    _fog(0.6, const Color(0xFFB9C8CC), 0.5);
    _houses(0.66, 0.63, 5, const Color(0xFF132635), null);
    _hills(const Color(0xFF132635), 0.71, 0.2, from: 0.3, seed: 8);
    _fog(0.7, const Color(0xFFB9C8CC), 0.42);
    _ship(UnitType.transport, -0.2, 0.8, 0.4, _ink);
    _ship(UnitType.destroyer, -0.82, 0.74, 0.26, const Color(0xFF1C3140));
    _fog(0.86, const Color(0xFFB9C8CC), 0.28);
  }

  /// A burning evening: searchlights above the town, ships on the horizon.
  void _brennholm() {
    _sky(const [Color(0xFF1C1424), Color(0xFF6E2C2C), Color(0xFFE98A45)], 0.62);
    for (final (x, lean) in const [(-0.55, 0.3), (-0.3, -0.12), (0.0, 0.42)]) {
      _beam(at(x, 0.72), lean, const Color(0xFFFFE9B8));
    }
    _sea(const [Color(0xFFB4683F), Color(0xFF4A2630), Color(0xFF1C1424)], 0.62);
    _ship(UnitType.transport, 0.45, 0.635, 0.17, const Color(0xFF4A2226));
    _ship(UnitType.destroyer, 0.72, 0.64, 0.15, const Color(0xFF4A2226));
    _ship(UnitType.transport, 0.98, 0.635, 0.17, const Color(0xFF4A2226));
    _smoke(at(-0.72, 0.62), 0.5, const Color(0xFF1A1016));
    _hills(const Color(0xFF1D1219), 0.86, 0.22, to: 0.3, seed: 5);
    _houses(
      -0.42,
      0.7,
      9,
      const Color(0xFF1D1219),
      const Color(0xFFFFC46B),
      deep: 0.16,
    );
    _ground(const Color(0xFF120B10), 0.87);
    // Obstacles on the beach.
    for (var i = 0; i < 7; i++) {
      _cross(at(0.36 + i * 0.17, 0.83), 0.045, const Color(0xFF120B10));
    }
  }

  /// Ships in a line, and what waits below them.
  void _convoy() {
    _sky(const [Color(0xFF33474F), Color(0xFF7A9191), Color(0xFFC6CDBB)], 0.42);
    _fog(0.2, const Color(0xFF26383F), 0.35);
    _light(at(0.7, 0.24), 0.06, const Color(0xFFF1EFD8), 0.4);
    _ship(UnitType.destroyer, -0.95, 0.45, 0.24, const Color(0xFF1B2C33));
    _ship(UnitType.transport, -0.48, 0.46, 0.34, const Color(0xFF13222A));
    _ship(UnitType.transport, 0.04, 0.46, 0.34, const Color(0xFF13222A));
    _ship(UnitType.cruiser, 0.55, 0.46, 0.32, const Color(0xFF1B2C33));
    _sea(const [Color(0xFF3E7C86), Color(0xFF164552), Color(0xFF07202B)], 0.44);
    // Light falls into the water.
    for (final x in const [-0.7, -0.2, 0.35, 0.8]) {
      final path = Path()
        ..moveTo(at(x - 0.04, 0).dx, h * 0.44)
        ..lineTo(at(x + 0.05, 0).dx, h * 0.44)
        ..lineTo(at(x + 0.22, 0).dx, h)
        ..lineTo(at(x - 0.02, 0).dx, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, h * 0.44), Offset(0, h), [
            const Color(0x33BFE6DC),
            const Color(0x00BFE6DC),
          ]),
      );
    }
    _line(0.44, const Color(0xAAD9E8DF));
    _ship(UnitType.submarine, 0.3, 0.87, 0.46, const Color(0xFF041219));
    _ship(UnitType.submarine, -0.78, 0.74, 0.24, const Color(0xFF0B2F3A));
    // On its way.
    canvas.drawLine(
      at(-0.26, 0.72),
      at(0.04, 0.8),
      Paint()
        ..strokeWidth = h * 0.012
        ..shader = ui.Gradient.linear(at(-0.26, 0.72), at(0.04, 0.8), [
          const Color(0xCCD9E8DF),
          const Color(0x00D9E8DF),
        ]),
    );
  }

  /// The battleship in front of a cold sun, with birds around it.
  void _crow() {
    _sky(const [Color(0xFF191F2C), Color(0xFF59616F), Color(0xFFD3B7A2)], 0.72);
    _light(at(0.12, 0.5), 0.27, const Color(0xFFF3DCC4), 0.5);
    _smoke(at(0.02, 0.4), 0.55, const Color(0xFF161A22));
    _sea(const [Color(0xFF8D8684), Color(0xFF3A4250), Color(0xFF191F2C)], 0.72);
    _glitter(0.12, 0.72, const Color(0xFFF3DCC4));
    canvas
      ..save()
      ..translate(at(0, 0.8).dx, at(0, 0.8).dy)
      // She has struck a mine.
      ..rotate(0.05);
    paintGlyph(
      canvas,
      UnitType.battleship,
      Rect.fromCenter(
        center: Offset(0, -h * 0.23),
        width: h * 0.95,
        height: h * 0.95,
      ),
      const Color(0xFF0B0F16),
    );
    canvas.restore();
    _fog(0.8, const Color(0xFF59616F), 0.35);
    for (final (x, y, s) in const [
      (-0.72, 0.26, 0.09),
      (-0.52, 0.16, 0.065),
      (-0.9, 0.42, 0.055),
      (0.62, 0.18, 0.075),
      (0.82, 0.32, 0.055),
      (-0.36, 0.33, 0.045),
    ]) {
      _bird(at(x, y), s * h);
    }
  }

  /// Cranes and lit halls at night, seen from the reeds.
  void _shipyards() {
    _sky(const [Color(0xFF0D1220), Color(0xFF2B3350), Color(0xFF8A6A4E)], 0.68);
    _stars(0.35);
    _light(at(0.35, 0.68), 0.02, const Color(0xFFFFB65C), 0.7);
    const far = Color(0xFF1B2036), near = Color(0xFF10141F);
    _crane(-0.15, 0.68, 0.42, far, left: true);
    _crane(0.95, 0.68, 0.46, far);
    _hall(at(0.1, 0.68), 0.5, 0.2, far);
    _crane(0.3, 0.68, 0.56, near);
    _hall(at(0.52, 0.68), 0.46, 0.26, near, lit: true);
    _ship(UnitType.battleship, 0.05, 0.7, 0.42, near);
    _sea(const [Color(0xFF6B5344), Color(0xFF20263C), Color(0xFF0D1220)], 0.68);
    for (final x in const [0.36, 0.5, 0.64, 0.78]) {
      _glitter(x, 0.69, const Color(0xFFFFC46B), width: 0.05, count: 9);
    }
    _ship(UnitType.transport, -0.72, 0.84, 0.36, const Color(0xFF080B14));
    _ground(const Color(0xFF05070D), 0.93);
    final random = math.Random(6);
    final reed = Paint()
      ..color = const Color(0xFF05070D)
      ..strokeWidth = math.max(1, h * 0.01)
      ..strokeCap = StrokeCap.round;
    for (var x = -side; x < side; x += 0.035) {
      final tall = 0.05 + 0.13 * random.nextDouble();
      canvas.drawLine(
        at(x, 0.95),
        at(x + 0.05 * (random.nextDouble() - 0.4), 0.95 - tall),
        reed,
      );
    }
  }

  /// The fog lifts above the capital.
  void _varnstadt() {
    _sky(const [Color(0xFF2C5573), Color(0xFFD9A066), Color(0xFFFFE2A6)], 0.66);
    final sun = at(0.3, 0.6);
    for (var i = 0; i < 9; i++) {
      final a = -math.pi * (0.08 + 0.105 * i);
      final path = Path()
        ..moveTo(sun.dx, sun.dy)
        ..lineTo(sun.dx + math.cos(a) * w, sun.dy + math.sin(a) * w)
        ..lineTo(
          sun.dx + math.cos(a - 0.13) * w,
          sun.dy + math.sin(a - 0.13) * w,
        )
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.radial(sun, h * 1.3, [
            const Color(0x55FFF0C4),
            const Color(0x00FFF0C4),
          ]),
      );
    }
    _light(sun, 0.12, const Color(0xFFFFF3D0), 0.6);
    _hills(const Color(0xFFB4794F), 0.66, 0.16, seed: 11);
    const town = Color(0xFF4A3A3C);
    _houses(0.3, 0.665, 17, town, const Color(0xFFFFE2A6), tall: 1.5);
    _tower(at(0.3, 0.665), 0.42, town);
    _tower(at(-0.06, 0.665), 0.28, town);
    _tower(at(0.72, 0.665), 0.31, town);
    _sea(const [Color(0xFFE8B878), Color(0xFF3F6C83), Color(0xFF17344A)], 0.66);
    _glitter(0.3, 0.67, const Color(0xFFFFF0C4), width: 0.3, count: 34);
    _fog(0.67, const Color(0xFFFFE9C0), 0.5);
    _ship(UnitType.battleship, -0.62, 0.86, 0.56, const Color(0xFF102331));
    _ship(UnitType.carrier, 0.06, 0.8, 0.3, const Color(0xFF1D3B4D));
    _ship(UnitType.destroyer, 0.78, 0.87, 0.3, const Color(0xFF102331));
    for (final (x, y, s) in const [
      (-0.5, 0.2, 0.11),
      (-0.66, 0.3, 0.09),
      (-0.36, 0.33, 0.09),
    ]) {
      canvas
        ..save()
        ..translate(at(x, y).dx, at(x, y).dy)
        ..rotate(1.2);
      paintGlyph(
        canvas,
        UnitType.fighter,
        Rect.fromCenter(center: Offset.zero, width: h * s, height: h * s),
        const Color(0xFF102331),
      );
      canvas.restore();
    }
  }

  // -------------------------------------------------------------- The pieces

  void _fill(Rect area, List<Color> colors) => canvas.drawRect(
    area,
    Paint()
      ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, colors, [
        for (var i = 0; i < colors.length; i++) i / (colors.length - 1),
      ]),
  );

  void _sky(List<Color> colors, double horizon) =>
      _fill(Rect.fromLTRB(0, 0, w, h * horizon + 1), colors);

  void _sea(List<Color> colors, double horizon) =>
      _fill(Rect.fromLTRB(0, h * horizon, w, h), colors);

  void _ground(Color color, double y) =>
      canvas.drawRect(Rect.fromLTRB(0, h * y, w, h), Paint()..color = color);

  void _line(double y, Color color) => canvas.drawLine(
    Offset(0, h * y),
    Offset(w, h * y),
    Paint()
      ..strokeWidth = math.max(1, h * 0.008)
      ..color = color,
  );

  void _stars(double depth) {
    final random = math.Random(2);
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * w, random.nextDouble() * h * depth),
        math.max(0.5, h * 0.005 * random.nextDouble()),
        Paint()..color = const Color(0xAAE8EEF2),
      );
    }
  }

  /// Sun or moon with its glow.
  void _light(Offset center, double radius, Color color, double glow) => canvas
    ..drawCircle(
      center,
      h * 0.6,
      Paint()
        ..shader = ui.Gradient.radial(center, h * 0.6, [
          color.withValues(alpha: glow),
          color.withValues(alpha: 0),
        ]),
    )
    ..drawCircle(center, h * radius, Paint()..color = color);

  void _glitter(
    double x,
    double top,
    Color color, {
    double width = 0.16,
    int count = 22,
  }) {
    final random = math.Random(4);
    for (var i = 0; i < count; i++) {
      final depth = random.nextDouble();
      final from = at(
        x + (random.nextDouble() * 2 - 1) * width * (0.35 + depth),
        top + (0.98 - top) * depth,
      );
      canvas.drawLine(
        from,
        from + Offset(h * (0.015 + 0.05 * random.nextDouble()), 0),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(1, h * 0.009)
          ..color = color.withValues(alpha: 0.6 * (1 - 0.7 * depth)),
      );
    }
  }

  /// A band of fog with soft edges.
  void _fog(double y, Color color, double strength) {
    final area = Rect.fromLTRB(0, h * (y - 0.1), w, h * (y + 0.09));
    canvas.drawRect(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          area.topCenter,
          area.bottomCenter,
          [
            color.withValues(alpha: 0),
            color.withValues(alpha: strength),
            color.withValues(alpha: 0),
          ],
          const [0, 0.55, 1],
        ),
    );
  }

  /// [y] is where the hull meets the water.
  void _ship(UnitType type, double x, double y, double size, Color color) =>
      paintGlyph(
        canvas,
        type,
        Rect.fromCenter(
          center: at(x, y - size * 0.25),
          width: h * size,
          height: h * size,
        ),
        color,
      );

  void _hills(
    Color color,
    double base,
    double height, {
    double? from,
    double? to,
    required int seed,
  }) {
    final left = from ?? -side - 0.1, right = to ?? side + 0.1;
    final random = math.Random(seed);
    final waves = [for (var i = 0; i < 3; i++) random.nextDouble() * 6];
    final path = Path()..moveTo(at(left, 0).dx, h * base);
    for (var x = left; x <= right; x += 0.02) {
      // They come out of the sea where they begin.
      final shore = math
          .min(
            from == null ? 1.0 : (x - left) / 0.25,
            to == null ? 1.0 : (right - x) / 0.25,
          )
          .clamp(0.0, 1.0);
      final y =
          0.55 +
          0.25 * math.sin(x * 4 + waves[0]) +
          0.14 * math.sin(x * 9 + waves[1]) +
          0.06 * math.sin(x * 23 + waves[2]);
      path.lineTo(
        at(x, 0).dx,
        h * (base - height * y * math.sin(shore * math.pi / 2)),
      );
    }
    path
      ..lineTo(at(right, 0).dx, h * base)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// A row of houses around [x], with lit windows unless [light] is null.
  void _houses(
    double x,
    double base,
    int count,
    Color color,
    Color? light, {
    double tall = 1,
    double deep = 0.06,
  }) {
    final random = math.Random(count);
    final paint = Paint()..color = color;
    var left = x - count * 0.035;
    for (var i = 0; i < count; i++) {
      final width = 0.05 + 0.03 * random.nextDouble();
      final top = base - tall * (0.07 + 0.09 * random.nextDouble());
      final roof = random.nextBool() ? 0.035 : 0.0;
      canvas.drawPath(
        Path()..addPolygon([
          at(left, base + deep),
          at(left, top),
          at(left + width / 2, top - roof),
          at(left + width, top),
          at(left + width, base + deep),
        ], true),
        paint,
      );
      if (light != null) {
        for (var y = top + 0.02; y < base - 0.01; y += 0.035) {
          for (final dx in const [0.25, 0.65]) {
            if (random.nextDouble() < 0.45) continue;
            canvas.drawRect(
              at(left + width * dx, y) & Size(h * 0.01, h * 0.014),
              Paint()..color = light,
            );
          }
        }
      }
      left += width + 0.004;
    }
  }

  void _tower(Offset foot, double height, Color color) => canvas.drawPath(
    Path()..addPolygon([
      foot + Offset(-h * 0.035, 0),
      foot + Offset(-h * 0.03, -h * height * 0.72),
      foot + Offset(0, -h * height),
      foot + Offset(h * 0.03, -h * height * 0.72),
      foot + Offset(h * 0.035, 0),
    ], true),
    Paint()..color = color,
  );

  void _hall(
    Offset foot,
    double width,
    double height,
    Color color, {
    bool lit = false,
  }) {
    final left = foot.dx - h * width / 2, top = foot.dy - h * height;
    final path = Path()..moveTo(left, foot.dy);
    // Roofs like the teeth of a saw.
    for (var i = 0; i < 4; i++) {
      path
        ..lineTo(left + h * width * i / 4, top - h * 0.06)
        ..lineTo(left + h * width * (i + 1) / 4, top);
    }
    path
      ..lineTo(left + h * width, foot.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    if (!lit) return;
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          left + h * width * (0.07 + i * 0.152),
          top + h * height * 0.35,
          h * width * 0.09,
          h * height * 0.3,
        ),
        Paint()..color = const Color(0xFFFFC46B),
      );
    }
  }

  void _crane(
    double x,
    double base,
    double height,
    Color color, {
    bool left = false,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = math.max(1, h * 0.012)
      ..strokeCap = StrokeCap.round;
    final to = left ? -1.0 : 1.0, top = base - height;
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(at(x + to * x1, y1), at(x + to * x2, y2), paint);
    line(-0.03, base, -0.02, top);
    line(0.03, base, 0.02, top);
    for (var y = top; y < base - 0.03; y += 0.06) {
      line(-0.025, y, 0.025, y + 0.06);
    }
    line(-0.13, top, 0.36, top);
    line(0, top - 0.09, 0.3, top);
    line(0, top - 0.09, -0.12, top);
    line(0, top - 0.09, 0, top);
    line(0.29, top, 0.29, top + 0.14);
    canvas.drawRect(
      Rect.fromCenter(
        center: at(x - to * 0.11, top + 0.02),
        width: h * 0.05,
        height: h * 0.05,
      ),
      paint,
    );
  }

  void _beam(Offset from, double lean, Color color) {
    final tip = from + Offset(math.sin(lean), -math.cos(lean)) * h;
    final across = Offset(math.cos(lean), math.sin(lean)) * h * 0.09;
    canvas.drawPath(
      Path()..addPolygon([from, tip - across, tip + across], true),
      Paint()
        ..shader = ui.Gradient.linear(from, tip, [
          color.withValues(alpha: 0.4),
          color.withValues(alpha: 0),
        ]),
    );
  }

  void _smoke(Offset from, double reach, Color color) {
    final random = math.Random(9);
    for (var i = 0; i < 24; i++) {
      final way = i / 23;
      canvas.drawCircle(
        from +
            Offset(
              -h * (reach * way * way + 0.04 * random.nextDouble()),
              -h * reach * 0.9 * way,
            ),
        h * (0.025 + 0.09 * way),
        Paint()..color = color.withValues(alpha: 0.4 * (1 - way)),
      );
    }
  }

  void _cross(Offset center, double size, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = math.max(1, h * 0.014);
    final d = h * size;
    canvas
      ..drawLine(center + Offset(-d, d), center + Offset(d, -d), paint)
      ..drawLine(center + Offset(-d, -d), center + Offset(d, d), paint);
  }

  void _bird(Offset c, double s) => canvas.drawPath(
    Path()
      ..moveTo(c.dx - s, c.dy - s * 0.35)
      ..quadraticBezierTo(c.dx - s * 0.4, c.dy - s * 0.55, c.dx, c.dy)
      ..quadraticBezierTo(
        c.dx + s * 0.4,
        c.dy - s * 0.55,
        c.dx + s,
        c.dy - s * 0.35,
      )
      ..quadraticBezierTo(c.dx + s * 0.4, c.dy - s * 0.2, c.dx, c.dy + s * 0.25)
      ..quadraticBezierTo(
        c.dx - s * 0.4,
        c.dy - s * 0.2,
        c.dx - s,
        c.dy - s * 0.35,
      ),
    Paint()..color = const Color(0xFF0B0F16),
  );
}

/// The chart of the war: where the missions take place, and how far it went.
class CampaignChart extends StatelessWidget {
  const CampaignChart({super.key, required this.isOpen, required this.isWon});
  final bool Function(MissionId) isOpen;
  final bool Function(MissionId) isWon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 2,
        child: CustomPaint(
          painter: _ChartPainter(
            [for (final id in MissionId.values) isOpen(id)],
            [for (final id in MissionId.values) isWon(id)],
          ),
        ),
      ),
    ),
  );
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter(this.open, this.won);
  final List<bool> open, won;

  /// In shares of the width and the height, in the order of the missions.
  static const _places = [
    Offset(0.3, 0.27),
    Offset(0.2, 0.74),
    Offset(0.45, 0.62),
    Offset(0.57, 0.3),
    Offset(0.73, 0.66),
    Offset(0.86, 0.3),
  ];

  static const _brown = Color(0xFF6B4A2B);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..color = const Color(0xFFE9D9B0));
    final grid = Paint()
      ..color = _brown.withValues(alpha: 0.16)
      ..strokeWidth = 1;
    for (var i = 1; i < 10; i++) {
      canvas.drawLine(Offset(w * i / 10, 0), Offset(w * i / 10, h), grid);
      if (i < 5) {
        canvas.drawLine(Offset(0, h * i / 5), Offset(w, h * i / 5), grid);
      }
    }
    // Halmar in the west, small islands between, Varn in the east.
    _island(canvas, size, const Offset(0.09, 0.42), 0.13, 1);
    for (final (i, s) in const [0.1, 0.12, 0.07, 0.06, 0.13, 0.16].indexed) {
      _island(canvas, size, _places[i] + const Offset(0.015, 0.02), s, i + 2);
    }
    _compass(canvas, Offset(w * 0.4, h * 0.2), h * 0.12);

    final route = Path()..moveTo(w * 0.09, h * 0.42);
    var last = Offset(w * 0.09, h * 0.42);
    for (final (i, place) in _places.indexed) {
      final to = Offset(place.dx * w, place.dy * h);
      final mid = (last + to) / 2;
      final bend = Offset(-(to - last).dy, (to - last).dx) * 0.16;
      final control = mid + (i.isEven ? bend : -bend);
      route.quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
      last = to;
    }
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, h * 0.013)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFB3261E).withValues(alpha: 0.75);
    for (final m in route.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += h * 0.055) {
        canvas.drawPath(m.extractPath(d, d + h * 0.03), dash);
      }
    }
    for (final (i, place) in _places.indexed) {
      final center = Offset(place.dx * w, place.dy * h), r = h * 0.075;
      canvas
        ..drawCircle(
          center,
          r,
          Paint()
            ..color = won[i]
                ? brass
                : open[i]
                ? const Color(0xFFB3261E)
                : const Color(0xFFB9A883),
        )
        ..drawCircle(
          center,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1.5, h * 0.012)
            ..color = _brown,
        );
      final text = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            fontFamily: 'Oswald',
            fontSize: r * 1.2,
            height: 1,
            color: open[i] && !won[i] ? Colors.white : const Color(0xFF3A2814),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text
        ..paint(canvas, center - Offset(text.width / 2, text.height / 2))
        ..dispose();
    }
    // Old paper is darker at its edges.
    canvas
      ..drawRect(
        all,
        Paint()
          ..shader = ui.Gradient.radial(
            all.center,
            w * 0.6,
            [const Color(0x00000000), const Color(0x446B4A2B)],
            const [0.6, 1],
          ),
      )
      ..drawRect(
        all.deflate(h * 0.03),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = _brown.withValues(alpha: 0.6),
      );
  }

  void _island(Canvas canvas, Size size, Offset at, double reach, int seed) {
    final random = math.Random(seed);
    final center = Offset(at.dx * size.width, at.dy * size.height);
    final r = reach * size.height * 1.5;
    final turns = [for (var i = 0; i < 3; i++) random.nextDouble() * 6];
    Path outline(double grow) => Path()
      ..addPolygon([
        for (var i = 0; i < 60; i++)
          () {
            final a = 2 * math.pi * i / 60;
            final d =
                1 +
                0.16 * math.sin(2 * a + turns[0]) +
                0.12 * math.sin(3 * a + turns[1]) +
                0.06 * math.sin(7 * a + turns[2]);
            return center +
                Offset(math.cos(a) * 1.15, math.sin(a) * 0.85) * (r * d + grow);
          }(),
      ], true);
    final line = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawPath(
        outline(size.height * 0.03),
        line..color = _brown.withValues(alpha: 0.2),
      )
      ..drawPath(outline(0), Paint()..color = const Color(0xFFC9BE84))
      ..drawPath(
        outline(0),
        line
          ..strokeWidth = math.max(1, size.height * 0.008)
          ..color = _brown.withValues(alpha: 0.8),
      );
  }

  void _compass(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(
      center,
      r * 0.62,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = _brown.withValues(alpha: 0.5),
    );
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final long = i.isEven ? r : r * 0.55;
      final tip = center + Offset.fromDirection(a, long);
      for (final s in const [-1, 1]) {
        canvas.drawPath(
          Path()..addPolygon([
            center,
            center + Offset.fromDirection(a + s * math.pi / 8, r * 0.2),
            tip,
          ], true),
          Paint()..color = _brown.withValues(alpha: s < 0 ? 0.75 : 0.35),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
