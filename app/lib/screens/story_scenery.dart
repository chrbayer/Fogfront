part of 'mission_scenery.dart';

/// The later stories and the scenarios.
extension _Stories on _Scene {
  void _snow(int count, {double size = 0.008}) {
    final random = math.Random(3);
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * w, random.nextDouble() * h),
        h * size * (0.5 + random.nextDouble()),
        Paint()..color = const Color(0xCCFFFFFF),
      );
    }
  }

  void _facingLeft(UnitType type, double x, double y, double size, Color c) {
    canvas
      ..save()
      ..translate(at(x, 0).dx * 2, 0)
      ..scale(-1, 1);
    _ship(type, x, y, size, c);
    canvas.restore();
  }

  /// A low fort with a slit.
  void _fort(double x, double y, double size, Color color) {
    canvas
      ..drawPath(
        Path()..addPolygon([
          at(x - size * 0.6, y),
          at(x - size * 0.42, y - size * 0.42),
          at(x + size * 0.42, y - size * 0.42),
          at(x + size * 0.6, y),
        ], true),
        Paint()..color = color,
      )
      ..drawRect(
        Rect.fromCenter(
          center: at(x, y - size * 0.27),
          width: h * size * 0.5,
          height: h * size * 0.07,
        ),
        Paint()..color = const Color(0xFFFFC46B),
      );
  }

  // ---------------------------------------------------------- The highlands

  /// Tanks in the valley while it begins to snow.
  void _firstSnow() {
    _sky(const [Color(0xFF6B8093), Color(0xFFAEBDC6), Color(0xFFE6E6DE)], 0.86);
    _peaks(const Color(0xFF8295A3), 0.8, const [
      (-0.95, 0.5),
      (-0.4, 0.42),
      (0.3, 0.56),
      (0.9, 0.46),
    ]);
    _hills(const Color(0xFFB9C7CB), 0.84, 0.16, seed: 6);
    _houses(0.62, 0.74, 7, const Color(0xFF4A5862), const Color(0xFFFFE2A6));
    _ground(const Color(0xFFDDE5E4), 0.8);
    for (final (x, t) in const [(-1.0, 0.24), (-0.84, 0.18), (0.98, 0.26)]) {
      _fir(at(x, 0.86), t);
    }
    _ship(UnitType.tank, -0.5, 0.95, 0.36, const Color(0xFF22313B));
    _ship(UnitType.tank, -0.04, 0.91, 0.27, const Color(0xFF2F404A));
    _ship(UnitType.tank, 0.3, 0.88, 0.2, const Color(0xFF3E505B));
    _snow(90);
  }

  /// The gap between two peaks, seen from the trenches.
  void _eschenPass() {
    _sky(const [Color(0xFF3B4E6B), Color(0xFFB88A78), Color(0xFFF6CF98)], 0.88);
    _light(at(0.05, 0.56), 0.08, const Color(0xFFFFEBC0), 0.6);
    _peaks(const Color(0xFF55617A), 0.84, const [
      (-0.98, 0.52),
      (-0.52, 0.68),
      (0.62, 0.7),
      (1.05, 0.5),
    ]);
    _hills(const Color(0xFF3B4550), 0.88, 0.1, seed: 12);
    _facingLeft(UnitType.tank, 0.08, 0.83, 0.13, const Color(0xFF241F27));
    _facingLeft(UnitType.tank, 0.24, 0.84, 0.15, const Color(0xFF241F27));
    _ground(const Color(0xFF29313A), 0.84);
    for (var i = 0; i < 9; i++) {
      _cross(at(-1.0 + i * 0.25, 0.87), 0.03, const Color(0xFF11151A));
    }
    _ship(UnitType.army, -0.62, 0.98, 0.22, const Color(0xFF0C0F13));
    _ship(UnitType.army, -0.3, 0.98, 0.22, const Color(0xFF0C0F13));
    _ship(UnitType.army, 0.5, 0.98, 0.22, const Color(0xFF0C0F13));
    _flag(at(-0.88, 0.94), 0.42);
  }

  /// Bombers under the moon, a burning strip below.
  void _nightRaid() {
    _sky(const [Color(0xFF070C1A), Color(0xFF17233F), Color(0xFF3A3F5E)], 0.86);
    _stars(0.6);
    _light(at(-0.7, 0.22), 0.09, const Color(0xFFF1EFDC), 0.4);
    _hills(const Color(0xFF141B30), 0.88, 0.24, seed: 14);
    _beam(at(0.86, 0.82), -0.45, const Color(0xFFE8EEDC));
    _beam(at(0.16, 0.84), 0.25, const Color(0xFFE8EEDC));
    _ground(const Color(0xFF0B1020), 0.84);
    _smoke(at(0.5, 0.78), 0.5, const Color(0xFF3B2A2E));
    _flash(0.52, 0.82, 0.24);
    _hall(at(0.8, 0.86), 0.3, 0.1, const Color(0xFF060912));
    _tower(at(0.3, 0.86), 0.2, const Color(0xFF060912));
    for (final (x, y, s) in const [
      (-0.5, 0.5, 0.38),
      (-0.08, 0.34, 0.27),
      (0.24, 0.22, 0.2),
    ]) {
      _ship(UnitType.bomber, x, y + s * 0.25, s, const Color(0xFF04070F));
    }
  }

  /// Chimneys glowing in the valley.
  void _ironworks() {
    _sky(const [Color(0xFF2A2230), Color(0xFF7D4438), Color(0xFFF0A25A)], 0.84);
    _peaks(const Color(0xFF4A3841), 0.82, const [
      (-0.9, 0.46),
      (-0.36, 0.36),
      (0.98, 0.44),
    ]);
    const near = Color(0xFF1A141C);
    for (final (x, t) in const [(0.02, 0.5), (0.2, 0.42), (0.7, 0.54)]) {
      _smoke(at(x, 0.8 - t), 0.36, const Color(0xFF1D161D));
      canvas.drawRect(
        Rect.fromLTRB(
          at(x - 0.022, 0).dx,
          h * (0.8 - t),
          at(x + 0.022, 0).dx,
          h * 0.82,
        ),
        Paint()..color = near,
      );
    }
    _hall(at(0.1, 0.82), 0.62, 0.24, near, lit: true);
    _hall(at(0.72, 0.82), 0.56, 0.2, near, lit: true);
    _ground(const Color(0xFF241A1E), 0.82);
    _ship(UnitType.tank, -0.72, 0.95, 0.4, const Color(0xFF0B080D));
    _ship(UnitType.tank, -0.24, 0.92, 0.28, const Color(0xFF0B080D));
  }

  /// A castle above the clouds, and crows around it.
  void _lastKeep() {
    _sky(const [Color(0xFF22324A), Color(0xFF7F8FA3), Color(0xFFE9C9A0)], 1);
    _light(at(-0.55, 0.42), 0.09, const Color(0xFFFFEFCF), 0.5);
    _peaks(const Color(0xFF67778B), 0.9, const [
      (-0.98, 0.46),
      (-0.36, 0.4),
      (1.02, 0.52),
    ]);
    const rock = Color(0xFF1E2835);
    canvas.drawPath(
      Path()..addPolygon([
        at(-0.16, 1),
        at(0.06, 0.66),
        at(0.16, 0.6),
        at(0.24, 0.5),
        at(0.62, 0.5),
        at(0.7, 0.64),
        at(0.84, 0.72),
        at(1.02, 1),
      ], true),
      Paint()..color = rock,
    );
    canvas.drawRect(
      Rect.fromLTRB(at(0.26, 0).dx, h * 0.38, at(0.6, 0).dx, h * 0.52),
      Paint()..color = rock,
    );
    _tower(at(0.28, 0.52), 0.32, rock);
    _tower(at(0.43, 0.52), 0.42, rock);
    _tower(at(0.58, 0.52), 0.28, rock);
    for (final (x, y) in const [(0.34, 0.43), (0.43, 0.36), (0.52, 0.43)]) {
      canvas.drawRect(
        at(x, y) & Size(h * 0.014, h * 0.03),
        Paint()..color = const Color(0xFFFFC46B),
      );
    }
    _fog(0.82, const Color(0xFFDDE2E6), 0.7);
    _hills(const Color(0xFF151D27), 1.0, 0.16, seed: 20);
    _ship(UnitType.tank, -0.66, 0.95, 0.32, const Color(0xFF070B10));
    for (final (x, y, s) in const [
      (0.12, 0.2, 0.05),
      (0.74, 0.16, 0.06),
      (0.88, 0.3, 0.045),
      (0.0, 0.32, 0.04),
    ]) {
      _bird(at(x, y), s * h);
    }
  }

  // --------------------------------------------------------------- Petrel

  /// A radio mast on a cliff, its waves in the night.
  void _signal() {
    _sky(const [Color(0xFF0B1626), Color(0xFF27465C), Color(0xFF7FA0A0)], 0.76);
    _stars(0.5);
    _sea(const [Color(0xFF3F6470), Color(0xFF152F3F), Color(0xFF081520)], 0.76);
    _hills(const Color(0xFF14222B), 0.84, 0.34, from: 0.14, seed: 9);
    final iron = Paint()
      ..color = const Color(0xFF0A131A)
      ..strokeWidth = math.max(1.5, h * 0.014);
    canvas
      ..drawLine(at(0.55, 0.68), at(0.62, 0.2), iron)
      ..drawLine(at(0.69, 0.68), at(0.62, 0.2), iron)
      ..drawLine(at(0.58, 0.5), at(0.66, 0.5), iron)
      ..drawLine(at(0.6, 0.36), at(0.64, 0.36), iron);
    for (var i = 1; i < 5; i++) {
      canvas.drawCircle(
        at(0.62, 0.2),
        h * 0.075 * i,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, h * 0.012)
          ..color = const Color(0xFFFFB65C).withValues(alpha: 0.75 - i * 0.15),
      );
    }
    _light(at(0.62, 0.2), 0.02, const Color(0xFFFF7A4A), 0.4);
    for (final (x, y, s) in const [
      (-0.76, 0.58, 0.36),
      (-0.36, 0.44, 0.27),
      (-0.06, 0.34, 0.19),
    ]) {
      _ship(UnitType.helicopter, x, y + s * 0.25, s, const Color(0xFF050B12));
    }
  }

  /// Boats below, and a convoy that does not know.
  void _deepWaters() {
    _sky(const [Color(0xFF10202E), Color(0xFF4F6E7C), Color(0xFFB9C4B4)], 0.36);
    _light(at(-0.6, 0.16), 0.05, const Color(0xFFF1F3E4), 0.45);
    _ship(UnitType.transport, 0.2, 0.38, 0.36, const Color(0xFF3A1E1A));
    _ship(UnitType.destroyer, 0.68, 0.37, 0.3, const Color(0xFF3A1E1A));
    _ship(UnitType.transport, 1.06, 0.365, 0.24, const Color(0xFF50302A));
    _sea(const [Color(0xFF246073), Color(0xFF0A2E40), Color(0xFF010A12)], 0.36);
    _line(0.36, const Color(0x99E4F3EA));
    for (final x in const [-0.7, -0.4, 0.0, 0.5]) {
      canvas.drawPath(
        Path()..addPolygon([
          at(x, 0.36),
          at(x + 0.16, 0.36),
          at(x - 0.12, 1),
          at(x - 0.42, 1),
        ], true),
        Paint()
          ..shader = ui.Gradient.linear(at(0, 0.36), at(0, 0.95), const [
            Color(0x2AE4F3EA),
            Color(0x00E4F3EA),
          ]),
      );
    }
    _ship(UnitType.submarine, -0.6, 0.72, 0.56, const Color(0xFF021019));
    _ship(UnitType.submarine, 0.12, 0.84, 0.42, const Color(0xFF020C14));
    _ship(UnitType.submarine, 0.76, 0.74, 0.28, const Color(0xFF052433));
    _hills(const Color(0xFF010810), 1.02, 0.12, seed: 5);
  }

  /// A road through the swamp towards the mountains.
  void _northRoad() {
    _sky(const [Color(0xFF5C7A8C), Color(0xFFB9C6BC), Color(0xFFEBDDB4)], 0.8);
    _clouds();
    _peaks(const Color(0xFF6E7D88), 0.76, const [
      (-0.7, 0.36),
      (-0.16, 0.48),
      (0.4, 0.4),
      (0.94, 0.5),
    ]);
    _hills(const Color(0xFF5B6B52), 0.78, 0.1, seed: 13);
    _ground(const Color(0xFF47583F), 0.76);
    for (final (x, y, wide) in const [
      (-0.86, 0.84, 0.36),
      (0.74, 0.86, 0.5),
      (-0.5, 0.95, 0.4),
      (0.96, 0.96, 0.4),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: at(x, y), width: h * wide, height: h * 0.05),
        Paint()..color = const Color(0xFF8FA9A4),
      );
    }
    canvas.drawPath(
      Path()..addPolygon([
        at(-0.22, 1),
        at(0.0, 0.77),
        at(0.05, 0.77),
        at(0.36, 1),
      ], true),
      Paint()..color = const Color(0xFFD1BE8A),
    );
    _ship(UnitType.engineer, -0.38, 0.88, 0.3, const Color(0xFF1C2618));
    _ship(UnitType.truck, 0.12, 0.97, 0.34, const Color(0xFF1C2618));
    _ship(UnitType.tank, 0.7, 0.95, 0.3, const Color(0xFF1C2618));
  }

  void _derrick(double x, double y, double s, Color color) {
    final iron = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.5, h * 0.014);
    final half = s * 0.2;
    double wide(double t) => half * (1 - t * 0.8);
    for (final side in const [-1, 1]) {
      canvas.drawLine(
        at(x + side * half, y),
        at(x + side * half * 0.2, y - s),
        iron,
      );
      for (var i = 0; i < 4; i++) {
        final a = i / 4, b = (i + 1) / 4;
        canvas.drawLine(
          at(x + side * wide(a), y - s * a),
          at(x - side * wide(b), y - s * b),
          iron,
        );
      }
    }
  }

  /// A burning well at night.
  void _oilRush() {
    _sky(const [Color(0xFF120E1C), Color(0xFF3B2230), Color(0xFF9A4A2E)], 0.84);
    _stars(0.4);
    _hills(const Color(0xFF2B1A22), 0.86, 0.16, seed: 19);
    _smoke(at(0.56, 0.36), 0.62, const Color(0xFF0A070C));
    _light(at(0.56, 0.44), 0.02, const Color(0xFFFFB04A), 0.7);
    _ground(const Color(0xFF231319), 0.82);
    _derrick(0.56, 0.86, 0.46, const Color(0xFF09060A));
    _flash(0.56, 0.38, 0.2);
    _derrick(-0.1, 0.84, 0.32, const Color(0xFF120B10));
    _derrick(0.98, 0.84, 0.3, const Color(0xFF120B10));
    _ship(UnitType.engineer, -0.66, 0.93, 0.36, const Color(0xFF070406));
    _ship(UnitType.army, -0.32, 0.94, 0.2, const Color(0xFF070406));
  }

  /// Missiles rise behind the hills.
  void _redSky() {
    _sky(const [Color(0xFF3A0F1C), Color(0xFFA5322A), Color(0xFFF79A4E)], 0.8);
    _clouds();
    _hills(const Color(0xFF4A1C22), 0.82, 0.24, seed: 8);
    const light = Color(0xFFFFE6B0);
    for (final (x, y, lean, s) in const [
      (0.72, 0.1, -0.3, 0.26),
      (0.4, 0.26, -0.24, 0.2),
      (0.96, 0.36, -0.2, 0.16),
    ]) {
      _trail(
        at(x + 0.1, 0.78),
        at(x + 0.08, y + 0.3),
        at(x, y + s * 0.4),
        light,
      );
      _flash(x, y + s * 0.42, 0.07);
      canvas
        ..save()
        ..translate(at(x, y).dx, at(x, y).dy)
        ..rotate(lean);
      _rocket(Offset.zero, s, const Color(0xFF1A070D));
      canvas.restore();
    }
    _sea(const [Color(0xFFC25A3A), Color(0xFF52202A), Color(0xFF1E0B14)], 0.8);
    _glitter(0.3, 0.82, const Color(0xFFFFD9A0), width: 0.5, count: 26);
    _ship(UnitType.transport, -0.66, 0.9, 0.42, const Color(0xFF14060B));
    _ship(UnitType.cruiser, -0.12, 0.86, 0.3, const Color(0xFF240C13));
  }

  /// Upright, [size] tall, around [c].
  void _rocket(Offset c, double size, Color color) {
    final s = h * size;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - s * 0.5)
        ..quadraticBezierTo(
          c.dx + s * 0.11,
          c.dy - s * 0.36,
          c.dx + s * 0.09,
          c.dy - s * 0.16,
        )
        ..lineTo(c.dx + s * 0.09, c.dy + s * 0.24)
        ..lineTo(c.dx + s * 0.2, c.dy + s * 0.46)
        ..lineTo(c.dx - s * 0.2, c.dy + s * 0.46)
        ..lineTo(c.dx - s * 0.09, c.dy + s * 0.24)
        ..lineTo(c.dx - s * 0.09, c.dy - s * 0.16)
        ..quadraticBezierTo(
          c.dx - s * 0.11,
          c.dy - s * 0.36,
          c.dx,
          c.dy - s * 0.5,
        )
        ..close(),
      Paint()..color = color,
    );
  }

  /// The weapon on its ramp above the town, birds in the storm.
  void _petrel() {
    _sky(const [Color(0xFF1B2733), Color(0xFF566A74), Color(0xFFC9C3A4)], 0.8);
    _light(at(0.36, 0.5), 0.2, const Color(0xFFF7ECC8), 0.5);
    _hills(const Color(0xFF4B5A60), 0.8, 0.12, from: -0.2, seed: 10);
    const near = Color(0xFF17212A);
    _houses(0.0, 0.76, 9, near, const Color(0xFFFFE2A6), tall: 0.9);
    _houses(0.8, 0.76, 9, near, const Color(0xFFFFE2A6), tall: 1.1);
    _rocket(at(0.36, 0.44), 0.62, near);
    final iron = Paint()
      ..color = near
      ..strokeWidth = math.max(1.5, h * 0.016);
    canvas
      ..drawLine(at(0.52, 0.8), at(0.52, 0.18), iron)
      ..drawLine(at(0.57, 0.8), at(0.57, 0.18), iron);
    for (var y = 0.2; y < 0.78; y += 0.09) {
      canvas.drawLine(at(0.52, y), at(0.57, y + 0.06), iron);
    }
    for (final y in const [0.3, 0.5]) {
      canvas.drawLine(at(0.41, y), at(0.52, y), iron);
    }
    _sea(const [Color(0xFF7D8D8E), Color(0xFF2F434E), Color(0xFF101B24)], 0.8);
    _foam(-0.7, 0.9, 0.24);
    _ship(UnitType.transport, -0.7, 0.9, 0.44, const Color(0xFF0B131A));
    for (final (x, y, s) in const [
      (-0.78, 0.24, 0.1),
      (-0.5, 0.36, 0.07),
      (-0.3, 0.18, 0.055),
      (0.84, 0.2, 0.07),
    ]) {
      _bird(at(x, y), s * h);
    }
  }

  // ------------------------------------------------------------ Scenarios

  /// Many small islands in the morning.
  void _archipelago() {
    _sky(const [Color(0xFF5AA7C7), Color(0xFFBFE2E0), Color(0xFFFFF3D2)], 0.42);
    _clouds();
    _sea(const [Color(0xFF8CCBCB), Color(0xFF3A93A6), Color(0xFF1A5F7A)], 0.42);
    for (final (x, y, wide, tall) in const [
      (-0.7, 0.48, 0.34, 0.1),
      (0.05, 0.46, 0.26, 0.07),
      (0.72, 0.5, 0.4, 0.12),
      (-0.28, 0.62, 0.36, 0.09),
      (0.5, 0.72, 0.44, 0.1),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: at(x, y),
          width: h * (wide + 0.08),
          height: h * 0.06,
        ),
        Paint()..color = const Color(0xFFE9D7A4),
      );
      _hills(
        const Color(0xFF4F8C68),
        y + 0.005,
        tall,
        from: x - wide / 2,
        to: x + wide / 2,
        seed: (x * 10).round() + 20,
      );
    }
    _houses(0.72, 0.42, 3, const Color(0xFF355C4C), const Color(0xFFFFF0C0));
    _houses(-0.28, 0.56, 3, const Color(0xFF355C4C), const Color(0xFFFFF0C0));
    _ship(UnitType.transport, -0.66, 0.86, 0.44, const Color(0xFF14323F));
    _foam(-0.66, 0.86, 0.2);
    _ship(UnitType.destroyer, 0.06, 0.92, 0.32, const Color(0xFF14323F));
    _foam(0.06, 0.92, 0.15);
  }

  /// Two carriers far apart, fighters between them.
  void _carrierDuel() {
    _sky(const [Color(0xFF274C74), Color(0xFF8FB4C4), Color(0xFFF7E2B8)], 0.66);
    _clouds();
    _sea(const [Color(0xFF7CA5AE), Color(0xFF2B6078), Color(0xFF103044)], 0.66);
    _facingLeft(UnitType.carrier, 0.84, 0.7, 0.3, const Color(0xFF7A2E1C));
    _ship(UnitType.carrier, -0.5, 0.9, 0.8, const Color(0xFF0F2635));
    _foam(-0.5, 0.9, 0.32);
    for (final (x, y, s) in const [
      (-0.28, 0.34, 0.16),
      (-0.06, 0.24, 0.14),
      (0.06, 0.42, 0.12),
    ]) {
      _plane(x, y, s, 1.35, const Color(0xFF0F2635));
    }
    for (final (x, y, s) in const [(0.5, 0.26, 0.12), (0.68, 0.38, 0.1)]) {
      _plane(x, y, s, -1.4, const Color(0xFF7A2E1C));
    }
  }

  /// Ships all around, and flashes along the horizon.
  void _blockade() {
    _sky(const [Color(0xFF1C2736), Color(0xFF66707A), Color(0xFFD9A878)], 0.64);
    _sea(const [Color(0xFF93816F), Color(0xFF3B4957), Color(0xFF172230)], 0.64);
    const far = Color(0xFF3A1F1E);
    _facingLeft(UnitType.battleship, 0.5, 0.67, 0.42, far);
    _flash(0.3, 0.58, 0.1);
    _ship(UnitType.destroyer, -0.3, 0.655, 0.2, far);
    _facingLeft(UnitType.transport, 1.0, 0.67, 0.22, far);
    _splash(at(-0.1, 0.8), 0.24);
    _splash(at(0.26, 0.84), 0.16);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.72)
        ..quadraticBezierTo(at(-0.5, 0.74).dx, h * 0.76, at(-0.1, 1).dx, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF14191F),
    );
    _houses(-0.92, 0.74, 8, const Color(0xFF0C1015), const Color(0xFFFFC46B));
    _smoke(at(-0.86, 0.6), 0.3, const Color(0xFF14191F));
    _flag(at(-0.52, 0.84), 0.34);
  }

  /// A town in a ring of fires.
  void _cauldron() {
    _sky(const [Color(0xFF1F1B2A), Color(0xFF6D3F3C), Color(0xFFE08B4C)], 0.76);
    for (final (x, y) in const [(-1.0, 0.7), (-0.6, 0.66), (0.7, 0.66)]) {
      _smoke(at(x, y - 0.04), 0.42, const Color(0xFF17131C));
      _flash(x, y, 0.13);
    }
    _hills(const Color(0xFF3A2529), 0.76, 0.12, seed: 21);
    _ground(const Color(0xFF291B20), 0.75);
    _houses(0.05, 0.75, 13, const Color(0xFF120D13), const Color(0xFFFFC46B));
    _tower(at(0.05, 0.78), 0.32, const Color(0xFF120D13));
    _facingLeft(UnitType.tank, -0.34, 0.92, 0.32, const Color(0xFF0A070B));
    _ship(UnitType.tank, 0.44, 0.92, 0.32, const Color(0xFF0A070B));
    _ship(UnitType.tank, 0.04, 0.98, 0.36, const Color(0xFF0A070B));
  }

  /// Mountains in the middle, a flag on each side.
  void _divided() {
    _sky(const [Color(0xFF4F8FB4), Color(0xFFB7D8DC), Color(0xFFF8EFCF)], 0.84);
    _clouds();
    _hills(const Color(0xFF79A583), 0.82, 0.14, seed: 7);
    _houses(-0.86, 0.74, 6, const Color(0xFF3C5F6E), const Color(0xFFFFF0C0));
    _houses(0.86, 0.74, 6, const Color(0xFF7A3B2C), const Color(0xFFFFF0C0));
    _ground(const Color(0xFF568A5C), 0.8);
    _peaks(const Color(0xFF66798A), 0.88, const [(-0.14, 0.5), (0.2, 0.56)]);
    _peaks(const Color(0xFF4A5C6C), 0.96, const [(0.02, 0.56)]);
    _ship(UnitType.tank, -0.64, 0.94, 0.32, const Color(0xFF17384C));
    _facingLeft(UnitType.tank, 0.68, 0.94, 0.32, const Color(0xFF5E2417));
  }

  /// Forts on the ridge, guns in front.
  void _theWall() {
    _sky(const [Color(0xFF4C5560), Color(0xFF9C9C92), Color(0xFFE3CE9E)], 0.8);
    _smoke(at(0.3, 0.44), 0.36, const Color(0xFF3A3B3E));
    _hills(const Color(0xFF666A52), 0.8, 0.3, seed: 2);
    for (final (x, y) in const [
      (-0.86, 0.66),
      (-0.28, 0.65),
      (0.3, 0.66),
      (0.88, 0.65),
    ]) {
      _fort(x, y, 0.28, const Color(0xFF34362F));
    }
    _flash(0.3, 0.54, 0.13);
    _ground(const Color(0xFF45472F), 0.78);
    for (var i = 0; i < 10; i++) {
      _cross(at(-1.1 + i * 0.25, 0.82), 0.026, const Color(0xFF1B1C12));
    }
    _ship(UnitType.heavyArtillery, -0.6, 0.97, 0.4, const Color(0xFF12130B));
    _ship(UnitType.heavyArtillery, -0.06, 0.96, 0.34, const Color(0xFF12130B));
    _ship(UnitType.engineer, 0.56, 0.96, 0.28, const Color(0xFF12130B));
    _trail(at(-0.4, 0.8), at(0, 0.1), at(0.28, 0.5), const Color(0xFFFFE0A0));
  }

  /// A gusher under a blazing sun.
  void _gusher() {
    _sky(const [Color(0xFFE0A04A), Color(0xFFF4CC7E), Color(0xFFFDEBBE)], 0.82);
    _light(at(-0.62, 0.26), 0.1, const Color(0xFFFFFBE6), 0.7);
    _hills(const Color(0xFFD29A55), 0.84, 0.2, seed: 15);
    _hills(const Color(0xFFB87B40), 0.88, 0.12, seed: 23);
    _ground(const Color(0xFF9A6232), 0.84);
    const oil = Color(0xFF1C1210);
    for (final (x, y) in const [
      (-0.16, 0.18),
      (-0.08, 0.06),
      (0.02, 0.02),
      (0.12, 0.08),
      (0.18, 0.2),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(at(0.38, 0.4).dx, h * 0.4)
          ..quadraticBezierTo(
            at(0.4 + x * 0.6, y).dx,
            h * y,
            at(0.4 + x * 1.5, y + 0.34).dx,
            h * (y + 0.34),
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = h * 0.028
          ..color = oil,
      );
    }
    _derrick(0.38, 0.88, 0.5, const Color(0xFF3B2415));
    _derrick(0.94, 0.86, 0.3, const Color(0xFF4F321D));
    _derrick(-0.26, 0.86, 0.26, const Color(0xFF4F321D));
    _ship(UnitType.engineer, -0.7, 0.95, 0.38, const Color(0xFF2A190F));
    _ship(UnitType.truck, 0.0, 0.97, 0.3, const Color(0xFF2A190F));
  }
}
