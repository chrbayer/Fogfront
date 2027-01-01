import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../map/glyphs.dart';
import '../session/campaign.dart';
import '../session/picture.dart';
import '../session/workshop.dart';
import '../theme.dart';

part 'own_scenery.dart';
part 'story_scenery.dart';

/// The place of a mission, painted like the title.
class MissionScenery extends StatelessWidget {
  const MissionScenery(this.id, {super.key});
  final MissionRef id;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: switch (id) {
            MissionId() && final id => _MissionPainter(id),
            OwnMission(draft: Draft(:final shown)) => _PicturePainter(shown),
            _ => null,
          },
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
    MissionId.steps => _steps(),
    MissionId.town => _town(),
    MissionId.overseas => _overseas(),
    MissionId.contact => _contact(),
    MissionId.fog => _inFog(),
    MissionId.depths => _depths(),
    MissionId.capitals => _capitals(),
    MissionId.encircle => _encircle(),
    MissionId.besieged => _besieged(),
    MissionId.carrier => _carrier(),
    MissionId.sandvik => _sandvik(),
    MissionId.brennholm => _brennholm(),
    MissionId.convoy => _convoy(),
    MissionId.crow => _crow(),
    MissionId.shipyards => _shipyards(),
    MissionId.varnstadt => _varnstadt(),
    MissionId.passes => _passes(),
    MissionId.workshops => _workshops(),
    MissionId.bombing => _bombing(),
    MissionId.outpost => _outpost(),
    MissionId.pincer => _pincer(),
    MissionId.barrage => _barrage(),
    MissionId.trenches => _trenches(),
    MissionId.haulage => _haulage(),
    MissionId.paradrop => _paradrop(),
    MissionId.stalking => _stalking(),
    MissionId.roadworks => _roadworks(),
    MissionId.orbiting => _orbiting(),
    MissionId.fallout => _fallout(),
    MissionId.blackGold => _blackGold(),
    MissionId.lookout => _lookout(),
    MissionId.undergrowth => _undergrowth(),
    MissionId.firstSnow => _firstSnow(),
    MissionId.eschenPass => _eschenPass(),
    MissionId.nightRaid => _nightRaid(),
    MissionId.ironworks => _ironworks(),
    MissionId.lastKeep => _lastKeep(),
    MissionId.signal => _signal(),
    MissionId.deepWaters => _deepWaters(),
    MissionId.northRoad => _northRoad(),
    MissionId.oilRush => _oilRush(),
    MissionId.redSky => _redSky(),
    MissionId.petrel => _petrel(),
    MissionId.archipelago => _archipelago(),
    MissionId.carrierDuel => _carrierDuel(),
    MissionId.blockade => _blockade(),
    MissionId.cauldron => _cauldron(),
    MissionId.divided => _divided(),
    MissionId.theWall => _theWall(),
    MissionId.gusher => _gusher(),
  };

  // ----------------------------------------------------------- The training

  /// A camp in the morning, and the way to the first town.
  void _steps() {
    _sky(const [Color(0xFF6FA6C4), Color(0xFFBFD9D8), Color(0xFFFBE7B8)], 0.7);
    _ground(const Color(0xFF7DA379), 0.7);
    _light(at(0.62, 0.3), 0.08, const Color(0xFFFFF6DA), 0.6);
    _hills(const Color(0xFF8FB08A), 0.72, 0.24, seed: 4);
    _houses(0.62, 0.62, 6, const Color(0xFF5A6B5E), const Color(0xFFFFE9B8));
    _hills(const Color(0xFF5F8A5A), 0.86, 0.22, seed: 9);
    _ground(const Color(0xFF3F6A45), 0.85);
    // The way.
    canvas.drawPath(
      Path()
        ..moveTo(at(-0.5, 1).dx, h)
        ..quadraticBezierTo(
          at(0.35, 0.9).dx,
          at(0.35, 0.9).dy,
          at(0.55, 0.68).dx,
          at(0.55, 0.68).dy,
        )
        ..quadraticBezierTo(
          at(0.45, 0.95).dx,
          at(0.45, 0.95).dy,
          at(-0.2, 1).dx,
          h,
        )
        ..close(),
      Paint()..color = const Color(0xFFD9C48E),
    );
    const cloth = Color(0xFF24402F);
    for (final (x, y, s) in const [
      (-0.95, 0.82, 0.24),
      (-0.62, 0.8, 0.2),
      (-0.36, 0.78, 0.16),
    ]) {
      canvas
        ..drawPath(
          Path()..addPolygon([
            at(x - s * 0.75, y),
            at(x, y - s),
            at(x + s * 0.75, y),
          ], true),
          Paint()..color = cloth,
        )
        ..drawPath(
          Path()..addPolygon([
            at(x - s * 0.16, y),
            at(x, y - s * 0.62),
            at(x + s * 0.16, y),
          ], true),
          Paint()..color = const Color(0xFFE9D9A8),
        );
    }
    _flag(at(-0.14, 0.84), 0.46);
  }

  /// A busy town at noon.
  void _town() {
    _sky(const [Color(0xFF4C8FB8), Color(0xFFA9D0DA), Color(0xFFF6EBCB)], 0.77);
    _clouds();
    _hills(const Color(0xFF7FA68C), 0.74, 0.2, seed: 12);
    _smoke(at(-0.78, 0.4), 0.34, const Color(0xFF6D7B80));
    const far = Color(0xFF557385), near = Color(0xFF22394A);
    _houses(0.0, 0.7, 24, far, null, tall: 1.4);
    _crane(0.5, 0.74, 0.5, near);
    _hall(at(-0.72, 0.76), 0.6, 0.24, near, lit: true);
    _houses(0.02, 0.74, 11, near, const Color(0xFFFFE2A6), tall: 1.3);
    _houses(0.86, 0.74, 7, near, const Color(0xFFFFE2A6));
    _ground(const Color(0xFF3D6B4C), 0.76);
    _flag(at(0.4, 0.8), 0.34);
    _ground(const Color(0xFF2B5139), 0.9);
  }

  /// From the beach to the next island.
  void _overseas() {
    _sky(const [Color(0xFF4A90B5), Color(0xFFB5DBDD), Color(0xFFFDF0CF)], 0.57);
    _clouds();
    _hills(const Color(0xFF6B9B86), 0.56, 0.2, from: 0.1, to: 1.5, seed: 7);
    _houses(0.72, 0.5, 5, const Color(0xFF44695F), const Color(0xFFFFE9B8));
    _sea(const [Color(0xFF7DBBC2), Color(0xFF2F7F96), Color(0xFF16506A)], 0.56);
    _glitter(0.1, 0.58, const Color(0xFFFDF6E0), width: 0.7, count: 40);
    _ship(UnitType.transport, -0.18, 0.8, 0.52, const Color(0xFF17303F));
    _foam(-0.2, 0.8, 0.22);
    // Palms and sand in front.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.84)
        ..quadraticBezierTo(at(-0.6, 0.86).dx, h * 0.84, at(0.1, 1).dx, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFFE8D29A),
    );
    _flag(at(-0.98, 0.9), 0.4);
  }

  /// Two destroyers, and shots that fall short.
  void _contact() {
    _sky(const [Color(0xFF34566B), Color(0xFF93AFB0), Color(0xFFF0C98F)], 0.62);
    _clouds();
    _hills(const Color(0xFF5B7D80), 0.63, 0.1, from: -0.4, to: 0.6, seed: 3);
    _sea(const [Color(0xFF8FA89D), Color(0xFF2F5F6E), Color(0xFF12313F)], 0.62);
    for (final (x, y, s) in const [
      (0.02, 0.8, 0.3),
      (-0.16, 0.74, 0.2),
      (0.2, 0.72, 0.16),
    ]) {
      _splash(at(x, y), s);
    }
    _ship(UnitType.destroyer, -0.72, 0.82, 0.62, const Color(0xFF123A5C));
    canvas
      ..save()
      ..translate(at(0.72, 0).dx, 0)
      ..scale(-1, 1)
      ..translate(-at(0.72, 0).dx, 0);
    _ship(UnitType.destroyer, 0.72, 0.76, 0.46, const Color(0xFF7A2E1C));
    canvas.restore();
    _foam(-0.72, 0.82, 0.26);
    final flash = at(0.5, 0.63);
    canvas.drawCircle(
      flash,
      h * 0.1,
      Paint()
        ..shader = ui.Gradient.radial(flash, h * 0.1, const [
          Color(0xFFFFF0B8),
          Color(0x00FF9A3C),
        ]),
    );
  }

  /// A fighter above the fog, hills and a tower below.
  void _inFog() {
    _sky(const [Color(0xFF3F6684), Color(0xFF9DB9C2), Color(0xFFE6E4D4)], 1);
    _light(at(-0.6, 0.24), 0.07, const Color(0xFFFFF8E2), 0.6);
    _hills(const Color(0xFF7C98A3), 0.72, 0.3, seed: 14);
    _fog(0.62, const Color(0xFFEDF0EA), 0.8);
    _hills(const Color(0xFF4F6F7D), 0.86, 0.28, seed: 21);
    _houses(0.62, 0.72, 6, const Color(0xFF3B5664), const Color(0xFFFFE2A6));
    _tower(at(0.62, 0.72), 0.26, const Color(0xFF3B5664));
    _fog(0.76, const Color(0xFFEDF0EA), 0.85);
    _fog(0.9, const Color(0xFFEDF0EA), 0.9);
    _ground(const Color(0xCCEDF0EA), 0.93);
    _plane(-0.12, 0.36, 0.34, 1.2, const Color(0xFF14303F));
    _plane(-0.62, 0.52, 0.18, 1.2, const Color(0xFF3B5664));
  }

  /// Below the keel of a transport.
  void _depths() {
    _sky(const [Color(0xFF7FB4C4), Color(0xFFD9E8DC)], 0.28);
    _ship(UnitType.transport, 0.42, 0.29, 0.44, const Color(0xFF7A2E1C));
    _ship(UnitType.transport, 0.98, 0.28, 0.3, const Color(0xFF8D4A36));
    _sea(const [Color(0xFF3F9AA6), Color(0xFF125468), Color(0xFF041C28)], 0.27);
    _line(0.27, const Color(0xAAE4F3EA));
    final hull = at(0.42, 0.27);
    canvas.drawPath(
      Path()
        ..moveTo(hull.dx - h * 0.17, hull.dy)
        ..quadraticBezierTo(
          hull.dx,
          hull.dy + h * 0.12,
          hull.dx + h * 0.18,
          hull.dy,
        )
        ..close(),
      Paint()..color = const Color(0xFF0C3442),
    );
    _hills(const Color(0xFF06222E), 1.02, 0.2, seed: 5);
    _ship(UnitType.submarine, -0.42, 0.79, 0.74, const Color(0xFF03141D));
    _ship(UnitType.submarine, 0.78, 0.76, 0.24, const Color(0xFF0D3F4E));
    final from = at(-0.02, 0.62), to = at(0.32, 0.4);
    canvas.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = h * 0.014
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(from, to, const [
          Color(0x00E4F3EA),
          Color(0xDDE4F3EA),
        ]),
    );
    final random = math.Random(8);
    for (var i = 0; i < 16; i++) {
      canvas.drawCircle(
        at(-0.7 + 0.12 * random.nextDouble(), 0.36 + 0.3 * random.nextDouble()),
        h * (0.004 + 0.01 * random.nextDouble()),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0x99E4F3EA),
      );
    }
  }

  /// Two cities on their hills, each with its star.
  void _capitals() {
    _sky(const [Color(0xFF3A6C93), Color(0xFFE3B98C), Color(0xFFFFEAC2)], 0.78);
    _clouds();
    _light(at(0, 0.66), 0.1, const Color(0xFFFFF4D6), 0.6);
    _hills(const Color(0xFF8C8C7C), 0.8, 0.22, seed: 6);
    const blue = Color(0xFF1F3F5C), red = Color(0xFF5C2626);
    for (final (x, color) in const [(-0.58, blue), (0.62, red)]) {
      canvas.drawOval(
        Rect.fromCenter(center: at(x, 0.86), width: h * 1.1, height: h * 0.5),
        Paint()..color = const Color(0xFF55704F),
      );
      _houses(x, 0.66, 11, color, const Color(0xFFFFE2A6), tall: 1.3);
      _tower(at(x - 0.02, 0.68), 0.42, color);
      final size = h * 0.5;
      // It is drawn in the corner of a field.
      paintCapital(
        canvas,
        at(x - 0.02, 0.17) + Offset(-size * 0.2, -size * 0.8) &
            Size.square(size),
      );
    }
    _ground(const Color(0xFF3B5A3E), 0.84);
    for (final (x, y, s) in const [
      (-0.22, 0.92, 0.2),
      (-0.04, 0.9, 0.17),
      (0.11, 0.92, 0.2),
    ]) {
      _ship(UnitType.army, x, y, s, const Color(0xFF12202C));
    }
  }

  /// Campfires all around a walled city at night.
  void _encircle() {
    _sky(const [Color(0xFF101C33), Color(0xFF3B3A5C), Color(0xFF9A6A63)], 0.72);
    _stars(0.4);
    _hills(const Color(0xFF2B2E45), 0.74, 0.2, seed: 9);
    _ground(const Color(0xFF27382F), 0.72);
    _houses(0, 0.62, 13, const Color(0xFF4A2424), const Color(0xFFFFD98A));
    _tower(at(-0.02, 0.64), 0.38, const Color(0xFF4A2424));
    _rampart(0, 0.78, 0.62, const Color(0xFF6B4A44));
    for (final (x, y, s) in const [
      (-0.95, 0.8, 0.17),
      (-0.52, 0.92, 0.21),
      (0.02, 0.96, 0.22),
      (0.55, 0.92, 0.21),
      (0.97, 0.8, 0.17),
    ]) {
      _light(at(x + 0.13, y), 0.018, const Color(0xFFFFB25C), 0.3);
      _ship(UnitType.army, x, y, s, const Color(0xFF0C141B));
    }
  }

  /// Help comes over the hill and from the sea.
  void _besieged() {
    _sky(const [Color(0xFF3B6E8F), Color(0xFFD9A77B), Color(0xFFFFE7B8)], 0.66);
    _clouds();
    _light(at(-0.9, 0.52), 0.11, const Color(0xFFFFF4D6), 0.7);
    _sea(const [Color(0xFFE2B98A), Color(0xFF3C7188), Color(0xFF15394E)], 0.66);
    _ship(UnitType.destroyer, 0.95, 0.76, 0.3, const Color(0xFF1F3F5C));
    _ground(const Color(0xFF45644A), 0.86);
    canvas.drawOval(
      Rect.fromCenter(center: at(0.1, 0.9), width: h * 1.3, height: h * 0.5),
      Paint()..color = const Color(0xFF55704F),
    );
    _houses(0.1, 0.68, 11, const Color(0xFF1F3F5C), const Color(0xFFFFE2A6));
    _tower(at(0.08, 0.7), 0.38, const Color(0xFF1F3F5C));
    _rampart(0.1, 0.8, 0.56, const Color(0xFF7C8A8C));
    for (final (x, y, s) in const [(-0.28, 0.94, 0.19), (0.12, 0.97, 0.19)]) {
      _ship(UnitType.army, x, y, s, const Color(0xFF5C2020));
    }
    _flag(at(-1.02, 0.84), 0.36);
    for (final (x, y, s) in const [(-0.84, 0.9, 0.2), (-0.62, 0.93, 0.2)]) {
      _ship(UnitType.army, x, y, s, const Color(0xFF16324A));
    }
  }

  /// A wall with battlements in front of a city.
  void _rampart(double x, double y, double width, Color color) {
    final foot = at(x, y), w = h * width, high = h * 0.11;
    final wall = Path()
      ..addRect(Rect.fromLTWH(foot.dx - w / 2, foot.dy - high, w, high));
    const count = 9;
    for (var i = 0; i < count; i++) {
      wall.addRect(
        Rect.fromLTWH(
          foot.dx - w / 2 + w * i / count,
          foot.dy - high * 1.35,
          w / count * 0.55,
          high * 0.4,
        ),
      );
    }
    canvas.drawPath(wall, Paint()..color = color);
  }

  /// Fighters take off towards the evening sun.
  void _carrier() {
    _sky(const [Color(0xFF2F5D86), Color(0xFFE3A06A), Color(0xFFFFE3A8)], 0.66);
    _clouds();
    _light(at(0.55, 0.56), 0.12, const Color(0xFFFFF3D0), 0.6);
    _sea(const [Color(0xFFEDBE82), Color(0xFF3E7288), Color(0xFF14384D)], 0.66);
    _glitter(0.55, 0.68, const Color(0xFFFFF0C4), width: 0.26, count: 34);
    _ship(UnitType.destroyer, 0.98, 0.72, 0.24, const Color(0xFF2B4B5C));
    _ship(UnitType.carrier, -0.26, 0.88, 0.96, const Color(0xFF0F2635));
    _foam(-0.26, 0.88, 0.38);
    _plane(0.36, 0.42, 0.15, 1.15, const Color(0xFF0F2635));
    _plane(0.58, 0.28, 0.13, 1.1, const Color(0xFF0F2635));
    _plane(0.78, 0.16, 0.11, 1.05, const Color(0xFF0F2635));
  }

  // ------------------------------------------------------------ The courses

  void _peaks(Color color, double base, List<(double, double)> tops) {
    for (final (x, tall) in tops) {
      final top = at(x, base - tall);
      canvas
        ..drawPath(
          Path()..addPolygon([
            at(x - tall * 0.8, base),
            top,
            at(x + tall * 0.8, base),
          ], true),
          Paint()..color = color,
        )
        ..drawPath(
          Path()..addPolygon([
            top,
            at(x + tall * 0.24, base - tall * 0.7),
            at(x + tall * 0.05, base - tall * 0.76),
            at(x - tall * 0.08, base - tall * 0.66),
            at(x - tall * 0.24, base - tall * 0.7),
          ], true),
          Paint()..color = const Color(0xFFF1F5F2),
        );
    }
  }

  void _flash(double x, double y, double size) {
    final c = at(x, y);
    canvas.drawCircle(
      c,
      h * size,
      Paint()
        ..shader = ui.Gradient.radial(c, h * size, const [
          Color(0xFFFFF0B8),
          Color(0x00FF9A3C),
        ]),
    );
  }

  /// A curved trail of light.
  void _trail(Offset from, Offset over, Offset to, Color color) =>
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(over.dx, over.dy, to.dx, to.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(1.5, h * 0.016)
          ..shader = ui.Gradient.linear(from, to, [
            color.withValues(alpha: 0),
            color,
          ]),
      );

  /// Tanks on the way around the peaks.
  void _passes() {
    _sky(const [Color(0xFF5A93B8), Color(0xFFBBD8DD), Color(0xFFF3EBD0)], 0.9);
    _clouds();
    _peaks(const Color(0xFF7D93A0), 0.83, const [
      (-0.9, 0.42),
      (-0.3, 0.56),
      (0.35, 0.46),
      (0.95, 0.5),
    ]);
    _peaks(const Color(0xFF5B7280), 0.86, const [(-0.6, 0.36), (0.68, 0.38)]);
    _hills(const Color(0xFF5E8560), 0.88, 0.16, seed: 6);
    _ground(const Color(0xFF3F6A45), 0.84);
    _ship(UnitType.tank, -0.5, 0.94, 0.38, const Color(0xFF16301F));
    _ship(UnitType.tank, 0.0, 0.9, 0.28, const Color(0xFF1F3E2A));
    _ship(UnitType.tank, 0.36, 0.87, 0.2, const Color(0xFF2A4D36));
  }

  /// Halls at dawn with tanks before them.
  void _workshops() {
    _sky(const [Color(0xFF3B4A66), Color(0xFFC98B6B), Color(0xFFF9DDA4)], 0.8);
    _light(at(0.1, 0.52), 0.09, const Color(0xFFFFF1CC), 0.6);
    _smoke(at(-0.86, 0.36), 0.32, const Color(0xFF4A4550));
    _smoke(at(0.5, 0.4), 0.3, const Color(0xFF4A4550));
    _houses(0.1, 0.72, 20, const Color(0xFF7A6A72), null, tall: 1.2);
    const near = Color(0xFF2A2C3C);
    _hall(at(-0.8, 0.8), 0.56, 0.24, near, lit: true);
    _hall(at(-0.08, 0.8), 0.6, 0.28, near, lit: true);
    _hall(at(0.72, 0.8), 0.6, 0.22, near, lit: true);
    _ground(const Color(0xFF3B3A42), 0.8);
    for (final x in const [-0.6, -0.1, 0.4]) {
      _ship(UnitType.tank, x, 0.96, 0.3, const Color(0xFF11131C));
    }
  }

  /// Bombers above two transports.
  void _bombing() {
    _sky(const [Color(0xFF27506E), Color(0xFF8DB4BE), Color(0xFFF2DFB4)], 0.7);
    _clouds();
    _sea(const [Color(0xFF8FB3AE), Color(0xFF2C6478), Color(0xFF103142)], 0.7);
    _splash(at(0.24, 0.82), 0.26);
    _splash(at(0.62, 0.78), 0.18);
    _ship(UnitType.transport, 0.42, 0.82, 0.36, const Color(0xFF7A2E1C));
    _ship(UnitType.transport, 0.92, 0.77, 0.24, const Color(0xFF8D4A36));
    for (final (x, y, s) in const [
      (-0.62, 0.36, 0.4),
      (-0.1, 0.22, 0.28),
      (0.34, 0.14, 0.2),
    ]) {
      _ship(UnitType.bomber, x, y + s * 0.25, s, const Color(0xFF10293A));
    }
  }

  /// A strip on a lonely island.
  void _outpost() {
    _sky(const [Color(0xFF3E7FA6), Color(0xFFAED6D8), Color(0xFFFBEFCB)], 0.6);
    _clouds();
    _sea(const [Color(0xFF7DBBC2), Color(0xFF2F7F96), Color(0xFF16506A)], 0.6);
    _hills(const Color(0xFF6B9B78), 0.72, 0.16, from: -0.9, to: 1.3, seed: 11);
    _ground(const Color(0xFF477A55), 0.72);
    canvas.drawPath(
      Path()..addPolygon([
        at(-0.5, 1),
        at(0.12, 0.76),
        at(0.24, 0.76),
        at(0.2, 1),
      ], true),
      Paint()..color = const Color(0xFFB9B39A),
    );
    _tower(at(0.58, 0.8), 0.3, const Color(0xFF20402E));
    _hall(at(0.92, 0.82), 0.36, 0.12, const Color(0xFF20402E));
    _ship(UnitType.fighter, -0.72, 0.92, 0.26, const Color(0xFF17303F));
    _plane(-0.3, 0.34, 0.26, 1.2, const Color(0xFF17303F));
    _flag(at(0.4, 0.86), 0.3);
  }

  /// Tanks on the beach, aircraft above.
  void _pincer() {
    _sky(const [Color(0xFF3A3550), Color(0xFFBF6A4A), Color(0xFFF8C67A)], 0.62);
    _light(at(0.3, 0.5), 0.1, const Color(0xFFFFE9BC), 0.5);
    _sea(const [Color(0xFFD08A5C), Color(0xFF5B4356), Color(0xFF2A2338)], 0.62);
    _ship(UnitType.transport, -0.86, 0.72, 0.3, const Color(0xFF2A2338));
    _ship(UnitType.destroyer, -0.4, 0.68, 0.2, const Color(0xFF3B2F46));
    _hills(const Color(0xFF3B2F3E), 0.78, 0.2, from: 0.2, seed: 18);
    _houses(0.8, 0.64, 7, const Color(0xFF2A212E), const Color(0xFFFFC46B));
    _smoke(at(0.94, 0.52), 0.34, const Color(0xFF2A212E));
    _ground(const Color(0xFF241B26), 0.84);
    _ship(UnitType.tank, -0.2, 0.96, 0.32, const Color(0xFF0E0A12));
    _ship(UnitType.tank, 0.26, 0.92, 0.24, const Color(0xFF0E0A12));
    _ship(UnitType.bomber, -0.34, 0.3, 0.26, const Color(0xFF1F1A2C));
    _ship(UnitType.bomber, 0.06, 0.2, 0.18, const Color(0xFF1F1A2C));
  }

  /// Guns firing over a forest.
  void _barrage() {
    _sky(const [Color(0xFF2B3440), Color(0xFF8A7F72), Color(0xFFE8B978)], 0.85);
    _smoke(at(0.7, 0.62), 0.5, const Color(0xFF2B2A2C));
    _flash(0.62, 0.64, 0.16);
    _hills(const Color(0xFF4B574C), 0.86, 0.2, seed: 13);
    _ground(const Color(0xFF26332A), 0.84);
    for (var i = 0; i < 15; i++) {
      _fir(at(0.14 + i * 0.08, 0.82 + (i % 3) * 0.02), 0.17 + (i % 4) * 0.02);
    }
    for (final (x, y, s) in const [
      (-0.86, 0.9, 0.34),
      (-0.46, 0.88, 0.27),
      (-0.14, 0.87, 0.2),
    ]) {
      _ship(UnitType.lightArtillery, x, y, s, const Color(0xFF0D1510));
    }
    _trail(at(-0.7, 0.72), at(0, 0.02), at(0.58, 0.6), const Color(0xFFFFD98A));
  }

  void _fir(Offset foot, double tall) {
    final t = h * tall;
    canvas.drawPath(
      Path()..addPolygon([
        foot + Offset(-t * 0.3, 0),
        foot + Offset(0, -t),
        foot + Offset(t * 0.3, 0),
      ], true),
      Paint()..color = const Color(0xFF1C2A21),
    );
  }

  /// A trench in the rain-grey evening, obstacles before it.
  void _trenches() {
    _sky(const [Color(0xFF39434C), Color(0xFF7F8A86), Color(0xFFD8CFA8)], 0.7);
    _smoke(at(-0.3, 0.6), 0.36, const Color(0xFF2E3336));
    _smoke(at(0.9, 0.6), 0.42, const Color(0xFF2E3336));
    _hills(const Color(0xFF6B705C), 0.72, 0.14, seed: 17);
    _houses(0.02, 0.66, 8, const Color(0xFF454B42), const Color(0xFFFFE2A6));
    _ground(const Color(0xFF5B5138), 0.72);
    for (var i = 0; i < 9; i++) {
      _cross(at(-1.0 + i * 0.25, 0.77), 0.035, const Color(0xFF2A2518));
    }
    final edge = Path()..moveTo(0, h);
    for (var x = 0; x <= 12; x++) {
      edge.lineTo(w * x / 12, h * (x.isEven ? 0.86 : 0.9));
    }
    canvas.drawPath(
      edge
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xFF241E12),
    );
    for (final x in const [-0.7, -0.24, 0.22, 0.68]) {
      _ship(UnitType.army, x, 0.97, 0.2, const Color(0xFFC9BE97));
    }
  }

  /// A column of trucks with a heavy gun.
  void _haulage() {
    _sky(const [Color(0xFF6C8FA0), Color(0xFFD5CFAE), Color(0xFFF6DDA0)], 0.9);
    _light(at(-0.6, 0.4), 0.09, const Color(0xFFFFF4D2), 0.5);
    _hills(const Color(0xFF9A9670), 0.86, 0.26, seed: 15);
    _hills(const Color(0xFF77784F), 0.88, 0.14, seed: 22);
    _ground(const Color(0xFF5E5F3C), 0.82);
    canvas.drawRect(
      Rect.fromLTRB(0, h * 0.9, w, h * 0.97),
      Paint()..color = const Color(0xFFC6B27C),
    );
    const near = Color(0xFF23260F);
    _ship(UnitType.truck, 0.3, 0.95, 0.4, near);
    _ship(UnitType.heavyArtillery, -0.14, 0.91, 0.36, near);
    _ship(UnitType.truck, -0.72, 0.95, 0.4, near);
    _ship(UnitType.antiAir, 0.86, 0.9, 0.24, const Color(0xFF3A3D1F));
  }

  /// Helicopters above the cliffs.
  void _paradrop() {
    _sky(const [Color(0xFF223A57), Color(0xFF7F9FB3), Color(0xFFF1D5A6)], 0.72);
    _light(at(0.7, 0.3), 0.07, const Color(0xFFFFF3D6), 0.5);
    _sea(const [Color(0xFF7D9FA6), Color(0xFF29546A), Color(0xFF0F2A3B)], 0.72);
    _peaks(const Color(0xFF4A5F6E), 0.8, const [
      (0.2, 0.36),
      (0.56, 0.46),
      (0.96, 0.4),
    ]);
    _hills(const Color(0xFF24382F), 0.94, 0.16, from: 0.0, seed: 6);
    for (final (x, y, s) in const [
      (-0.72, 0.5, 0.4),
      (-0.24, 0.32, 0.29),
      (0.12, 0.18, 0.2),
    ]) {
      _ship(UnitType.helicopter, x, y + s * 0.25, s, const Color(0xFF0E2030));
    }
  }

  /// Three depths, and somebody in each.
  void _stalking() {
    _sky(const [Color(0xFF1E3347), Color(0xFF6E8E98)], 0.3);
    _light(at(0.55, 0.13), 0.05, const Color(0xFFEFF3E2), 0.4);
    _ship(UnitType.surfacedSub, -0.72, 0.34, 0.42, const Color(0xFF0B1A26));
    _ship(UnitType.transport, 0.62, 0.3, 0.32, const Color(0xFF7A2E1C));
    _sea(const [Color(0xFF2E7486), Color(0xFF0D3B50), Color(0xFF020E18)], 0.29);
    _line(0.29, const Color(0x99E4F3EA));
    _ship(UnitType.submarine, 0.0, 0.62, 0.5, const Color(0xFF04202D));
    _ship(UnitType.deepSub, 0.68, 0.88, 0.4, const Color(0xFF01080E));
    _hills(const Color(0xFF020C13), 1.02, 0.14, seed: 7);
    canvas.drawLine(
      at(0.2, 0.52),
      at(0.52, 0.34),
      Paint()
        ..strokeWidth = h * 0.012
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x99E4F3EA),
    );
  }

  /// A road up to the pass.
  void _roadworks() {
    _sky(const [Color(0xFF7FB0C6), Color(0xFFD6E4DA), Color(0xFFFBEBC4)], 0.9);
    _clouds();
    _peaks(const Color(0xFF74808A), 0.84, const [
      (-0.8, 0.5),
      (-0.34, 0.4),
      (0.42, 0.44),
      (0.88, 0.54),
    ]);
    _hills(const Color(0xFF6D7F5E), 0.88, 0.12, seed: 10);
    _ground(const Color(0xFF55683F), 0.84);
    canvas.drawPath(
      Path()
        ..moveTo(at(-0.7, 1).dx, h)
        ..quadraticBezierTo(
          at(0.3, 0.88).dx,
          at(0.3, 0.88).dy,
          at(0.03, 0.68).dx,
          at(0.03, 0.68).dy,
        )
        ..lineTo(at(0.07, 0.68).dx, at(0.07, 0.68).dy)
        ..quadraticBezierTo(
          at(0.52, 0.9).dx,
          at(0.52, 0.9).dy,
          at(-0.2, 1).dx,
          h,
        )
        ..close(),
      Paint()..color = const Color(0xFFD8C692),
    );
    _ship(UnitType.engineer, 0.56, 0.86, 0.34, const Color(0xFF26301A));
    _ship(UnitType.tank, -0.84, 0.94, 0.32, const Color(0xFF26301A));
  }

  /// The edge of the world from above.
  void _orbiting() {
    _sky(const [Color(0xFF05070F), Color(0xFF0C1A30), Color(0xFF1C3A5C)], 1);
    _stars(0.75);
    final center = at(0.1, 2.35), r = h * 1.75;
    // Only what is on screen: on Linux, Flutter turns whole circles of this size
    // into squares.
    Path dome(double radius) {
      final down = center.dy - h;
      final half = math.sqrt(radius * radius - down * down);
      return Path()
        ..moveTo(center.dx - half, h)
        ..arcToPoint(
          Offset(center.dx + half, h),
          radius: Radius.circular(radius),
        )
        ..close();
    }

    canvas
      ..drawPath(
        dome(r * 1.05),
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            r * 1.05,
            const [Color(0x9973C2E8), Color(0x0073C2E8)],
            const [0.95, 1],
          ),
      )
      ..drawPath(
        dome(r),
        Paint()
          ..shader = ui.Gradient.linear(at(0, 0.6), at(0, 1), const [
            Color(0xFF3F8FB5),
            Color(0xFF12405F),
          ]),
      );
    for (final (x, y, rx, ry) in const [
      (-0.42, 0.84, 0.24, 0.045),
      (0.34, 0.78, 0.2, 0.035),
      (0.86, 0.93, 0.22, 0.04),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: at(x, y),
          width: h * rx * 2,
          height: h * ry * 2,
        ),
        Paint()..color = const Color(0xFF4E8A66),
      );
    }
    _ship(UnitType.scoutSatellite, -0.34, 0.42, 0.42, const Color(0xFFE3EAF0));
    _trail(at(0.3, 0.76), at(0.4, 0.3), at(0.82, 0.2), const Color(0xFFFFD98A));
    _flash(0.82, 0.2, 0.06);
  }

  /// A silent land under a pale sun.
  void _fallout() {
    _sky(const [Color(0xFF3A332E), Color(0xFF9A7B55), Color(0xFFDDBB7F)], 0.86);
    _light(at(-0.6, 0.3), 0.08, const Color(0xFFF3E2B4), 0.35);
    _fog(0.4, const Color(0xFF5E4C3A), 0.5);
    _hills(const Color(0xFF6B5943), 0.87, 0.2, seed: 16);
    const ruin = Color(0xFF2B231C);
    // Walls without roofs.
    for (final (x, wide, tall) in const [
      (0.1, 0.12, 0.3),
      (0.3, 0.16, 0.18),
      (0.56, 0.1, 0.36),
      (0.74, 0.18, 0.14),
      (0.98, 0.1, 0.26),
    ]) {
      canvas.drawPath(
        Path()..addPolygon([
          at(x, 0.84),
          at(x, 0.8 - tall),
          at(x + wide * 0.3, 0.84 - tall),
          at(x + wide * 0.5, 0.78 - tall * 0.7),
          at(x + wide * 0.8, 0.82 - tall * 0.8),
          at(x + wide, 0.8 - tall * 0.4),
          at(x + wide, 0.84),
        ], true),
        Paint()..color = ruin,
      );
    }
    _ground(const Color(0xFF3B3026), 0.83);
    // Trees without leaves.
    final wood = Paint()
      ..color = const Color(0xFF1C1611)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.5, h * 0.016);
    for (final (x, s) in const [(-0.86, 0.36), (-0.4, 0.26)]) {
      canvas
        ..drawLine(at(x, 0.94), at(x + 0.01, 0.94 - s), wood)
        ..drawLine(
          at(x, 0.94 - s * 0.5),
          at(x + s * 0.3, 0.94 - s * 0.85),
          wood,
        )
        ..drawLine(at(x, 0.94 - s * 0.65), at(x - s * 0.25, 0.94 - s), wood);
    }
    _fog(0.86, const Color(0xFFC9A876), 0.4);
  }

  /// Derricks in the desert at dusk.
  void _blackGold() {
    _sky(const [Color(0xFF3C2F55), Color(0xFFD0704B), Color(0xFFFBCB78)], 0.86);
    _light(at(-0.2, 0.6), 0.13, const Color(0xFFFFE7AE), 0.6);
    _hills(const Color(0xFFB56C41), 0.86, 0.18, seed: 19);
    _ground(const Color(0xFF7A4530), 0.8);
    _smoke(at(0.66, 0.36), 0.3, const Color(0xFF2B1D26));
    final iron = Paint()
      ..color = const Color(0xFF241722)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.5, h * 0.014);
    for (final (x, y, s) in const [
      (0.62, 0.88, 0.52),
      (0.12, 0.84, 0.34),
      (-0.36, 0.82, 0.24),
    ]) {
      final half = s * 0.2;
      double wide(double t) => half * (1 - t * 0.8);
      canvas
        ..drawLine(at(x - half, y), at(x - half * 0.2, y - s), iron)
        ..drawLine(at(x + half, y), at(x + half * 0.2, y - s), iron);
      for (var i = 0; i < 4; i++) {
        final a = i / 4, b = (i + 1) / 4;
        canvas
          ..drawLine(
            at(x - wide(a), y - s * a),
            at(x + wide(b), y - s * b),
            iron,
          )
          ..drawLine(
            at(x + wide(a), y - s * a),
            at(x - wide(b), y - s * b),
            iron,
          )
          ..drawLine(
            at(x - wide(b), y - s * b),
            at(x + wide(b), y - s * b),
            iron,
          );
      }
    }
    _ship(UnitType.engineer, -0.84, 0.87, 0.3, const Color(0xFF1C1119));
  }

  /// A look from the hill over the guns in the valley.
  void _lookout() {
    _sky(const [Color(0xFF2F4A66), Color(0xFFC79A7C), Color(0xFFF7D9A4)], 0.74);
    _light(at(0.95, 0.56), 0.1, const Color(0xFFFFEFC8), 0.7);
    _hills(const Color(0xFF8D7B74), 0.76, 0.26, seed: 15);
    _ground(const Color(0xFF5B6550), 0.74);
    for (final (x, y, s) in const [
      (0.2, 0.79, 0.14),
      (0.48, 0.84, 0.17),
      (0.76, 0.79, 0.14),
    ]) {
      _ship(UnitType.heavyArtillery, x, y, s, const Color(0xFF4A1F1F));
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.62)
        ..quadraticBezierTo(at(-0.75, 0).dx, h * 0.3, at(-0.3, 0).dx, h * 0.56)
        ..quadraticBezierTo(at(0.05, 0).dx, h * 0.8, at(0.5, 0).dx, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF1F2E26),
    );
    _flag(at(-0.74, 0.46), 0.34);
    _ship(UnitType.army, -0.46, 0.45, 0.22, const Color(0xFF0D1510));
  }

  /// Soldiers between the firs, searchlights outside.
  void _undergrowth() {
    _sky(const [Color(0xFF0E1A26), Color(0xFF24404A), Color(0xFF5C7A70)], 0.8);
    _stars(0.4);
    _light(at(-0.9, 0.2), 0.06, const Color(0xFFF1F0D8), 0.4);
    _houses(1.0, 0.72, 9, const Color(0xFF101C22), const Color(0xFFFFD98A));
    _beam(at(0.86, 0.7), -0.7, const Color(0xFFFFF3C4));
    _beam(at(1.1, 0.7), 0.25, const Color(0xFFFFF3C4));
    _ground(const Color(0xFF1B2F2A), 0.78);
    for (var i = 0; i < 26; i++) {
      _fir(at(-1.5 + i * 0.085, 0.8 + (i % 3) * 0.02), 0.3 + (i % 5) * 0.05);
    }
    _fog(0.8, const Color(0xFFB9D0C4), 0.35);
    for (final (x, y, s) in const [
      (-0.72, 0.89, 0.2),
      (-0.36, 0.87, 0.18),
      (0.02, 0.89, 0.2),
    ]) {
      _ship(UnitType.army, x, y, s, const Color(0xFF8FB3A6));
    }
    for (var i = 0; i < 7; i++) {
      _fir(at(-1.4 + i * 0.42, 1.04), 0.24 + (i % 3) * 0.05);
    }
  }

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

  void _plane(double x, double y, double size, double turn, Color color) {
    canvas
      ..save()
      ..translate(at(x, y).dx, at(x, y).dy)
      ..rotate(turn);
    paintGlyph(
      canvas,
      UnitType.fighter,
      Rect.fromCenter(center: Offset.zero, width: h * size, height: h * size),
      color,
    );
    canvas.restore();
  }

  void _flag(Offset foot, double height) {
    final top = foot - Offset(0, h * height);
    canvas
      ..drawLine(
        foot,
        top,
        Paint()
          ..strokeWidth = math.max(1.5, h * 0.014)
          ..color = const Color(0xFF1B2B33),
      )
      ..drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(
            top.dx + h * 0.09,
            top.dy - h * 0.03,
            top.dx + h * 0.2,
            top.dy + h * 0.02,
          )
          ..lineTo(top.dx + h * 0.2, top.dy + h * 0.13)
          ..quadraticBezierTo(
            top.dx + h * 0.09,
            top.dy + h * 0.08,
            top.dx,
            top.dy + h * 0.12,
          )
          ..close(),
        Paint()..color = const Color(0xFF2B6FD6),
      );
  }

  void _clouds() {
    final random = math.Random(10);
    final paint = Paint()..color = const Color(0x44FFFFFF);
    for (var x = -side; x < side; x += 0.55) {
      final y = 0.1 + 0.2 * random.nextDouble();
      final dx = x + 0.3 * random.nextDouble();
      for (var i = 0; i < 3; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: at(dx + 0.06 * (i - 1), y - 0.022 * (i % 2)),
              width: h * (0.2 + 0.1 * random.nextDouble()),
              height: h * 0.045,
            ),
            Radius.circular(h * 0.03),
          ),
          paint,
        );
      }
    }
  }

  /// White water along the hull.
  void _foam(double x, double y, double reach) => canvas.drawLine(
    at(x - reach, y),
    at(x + reach, y),
    Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1, h * 0.014)
      ..color = const Color(0x88FFFFFF),
  );

  /// A column of water.
  void _splash(Offset foot, double size) {
    final s = h * size;
    for (final (x, tall) in const [(-0.22, 0.6), (0.0, 1.0), (0.22, 0.7)]) {
      canvas.drawPath(
        Path()
          ..moveTo(foot.dx - s * 0.12, foot.dy)
          ..quadraticBezierTo(
            foot.dx + s * x * 0.4,
            foot.dy - s * tall * 0.6,
            foot.dx + s * x,
            foot.dy - s * tall,
          )
          ..quadraticBezierTo(
            foot.dx + s * x * 0.9 + s * 0.08,
            foot.dy - s * tall * 0.5,
            foot.dx + s * 0.12,
            foot.dy,
          )
          ..close(),
        Paint()..color = const Color(0xBBF2F7F2),
      );
    }
  }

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
  const CampaignChart(
    this.part, {
    super.key,
    required this.isOpen,
    required this.isWon,
  }) : missions = null;

  /// Of a campaign made by a player.
  const CampaignChart.own(
    List<MissionRef> this.missions, {
    super.key,
    required this.isOpen,
    required this.isWon,
  }) : part = null;
  final CampaignPart? part;
  final List<MissionRef>? missions;
  final bool Function(MissionRef) isOpen;
  final bool Function(MissionRef) isWon;

  List<MissionRef> get _all => missions ?? part!.missions;

  /// For how many missions of [part] there is room.
  @visibleForTesting
  static int placesOf(CampaignPart part) =>
      _ChartPainter(part, const [], const [])._places.length;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 2,
        child: CustomPaint(
          painter: _ChartPainter(
            part,
            [for (final id in _all) isOpen(id)],
            [for (final id in _all) isWon(id)],
          ),
        ),
      ),
    ),
  );
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter(this.part, this.open, this.won);
  final CampaignPart? part;
  final List<bool> open, won;

  /// In shares of the width and the height, in the order of the missions.
  List<Offset> get _places => switch (part) {
    CampaignPart.training => _exercises,
    CampaignPart.fogWar => _war,
    CampaignPart.advanced => _advanced,
    CampaignPart.expert => _expert,
    CampaignPart.highlands => _highlands,
    CampaignPart.stormPetrel => _petrel,
    // Each on its own map.
    CampaignPart.scenarios => const [],
    // Up and down from west to east.
    null => [
      for (var i = 0; i < open.length; i++)
        Offset(
          open.length == 1 ? 0.55 : 0.24 + 0.64 * i / (open.length - 1),
          0.52 + (i.isEven ? 0.2 : -0.2) * (0.7 + 0.3 * math.sin(i * 2.4 + 1)),
        ),
    ],
  };

  /// Drawn like a plan, not like an old chart.
  bool get _isTraining => part?.teaches ?? false;

  /// Of the sea and of land.
  (Color, Color) get _colors => switch (part) {
    CampaignPart.training => (const Color(0xFF1D4263), const Color(0xFF2F6188)),
    CampaignPart.fogWar ||
    null => (const Color(0xFFE9D9B0), const Color(0xFFC9BE84)),
    CampaignPart.advanced => (const Color(0xFF1F4A45), const Color(0xFF39706A)),
    CampaignPart.expert => (const Color(0xFF3A3350), const Color(0xFF5D5480)),
    CampaignPart.highlands => (
      const Color(0xFFDDE0D2),
      const Color(0xFFA9B79A),
    ),
    CampaignPart.stormPetrel || CampaignPart.scenarios => (
      const Color(0xFFD9CDB8),
      const Color(0xFFB59C80),
    ),
  };

  static const _highlands = [
    Offset(0.26, 0.66),
    Offset(0.42, 0.34),
    Offset(0.54, 0.7),
    Offset(0.7, 0.42),
    Offset(0.86, 0.68),
  ];

  static const _petrel = [
    Offset(0.24, 0.72),
    Offset(0.36, 0.44),
    Offset(0.5, 0.74),
    Offset(0.6, 0.36),
    Offset(0.75, 0.68),
    Offset(0.88, 0.32),
  ];

  static const _advanced = [
    Offset(0.13, 0.62),
    Offset(0.31, 0.3),
    Offset(0.48, 0.68),
    Offset(0.67, 0.36),
    Offset(0.85, 0.68),
  ];

  static const _expert = [
    Offset(0.08, 0.74),
    Offset(0.11, 0.28),
    Offset(0.23, 0.54),
    Offset(0.32, 0.2),
    Offset(0.37, 0.78),
    Offset(0.47, 0.46),
    Offset(0.57, 0.18),
    Offset(0.61, 0.76),
    Offset(0.72, 0.42),
    Offset(0.8, 0.78),
    Offset(0.92, 0.54),
  ];

  static const _exercises = [
    Offset(0.08, 0.72),
    Offset(0.13, 0.28),
    Offset(0.26, 0.54),
    Offset(0.36, 0.2),
    Offset(0.4, 0.78),
    Offset(0.5, 0.46),
    Offset(0.62, 0.2),
    Offset(0.66, 0.76),
    Offset(0.79, 0.42),
    Offset(0.91, 0.74),
  ];

  static const _war = [
    Offset(0.3, 0.27),
    Offset(0.2, 0.74),
    Offset(0.45, 0.62),
    Offset(0.57, 0.3),
    Offset(0.73, 0.66),
    Offset(0.86, 0.3),
  ];

  Color get _brown => Color(_isTraining ? 0xFFBFD9EC : 0xFF6B4A2B);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..color = _colors.$1);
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
    if (!_isTraining) {
      _island(canvas, size, const Offset(0.09, 0.42), 0.13, 1);
    }
    final sizes = switch (part) {
      CampaignPart.training => const [
        0.08,
        0.08,
        0.07,
        0.06,
        0.08,
        0.05,
        0.07,
        0.07,
        0.07,
        0.08,
      ],
      CampaignPart.fogWar => const [0.1, 0.12, 0.07, 0.06, 0.13, 0.16],
      CampaignPart.advanced => const [0.12, 0.1, 0.11, 0.1, 0.13],
      CampaignPart.expert => const [
        0.07,
        0.08,
        0.06,
        0.06,
        0.07,
        0.07,
        0.06,
        0.08,
        0.06,
        0.07,
        0.06,
      ],
      // One large country.
      CampaignPart.highlands => const [0.15, 0.15, 0.16, 0.16, 0.15],
      CampaignPart.stormPetrel => const [0.08, 0.05, 0.12, 0.09, 0.1, 0.13],
      CampaignPart.scenarios => const <double>[],
      null => [
        for (var i = 0; i < open.length; i++)
          math.min(0.12, 0.5 / open.length) * (0.75 + 0.25 * math.cos(i * 1.7)),
      ],
    };
    for (final (i, s) in sizes.indexed) {
      _island(canvas, size, _places[i] + const Offset(0.015, 0.02), s, i + 2);
    }
    _compass(
      canvas,
      _isTraining ? Offset(w * 0.91, h * 0.2) : Offset(w * 0.4, h * 0.2),
      h * 0.12,
    );

    var last = _isTraining
        ? Offset(_places.first.dx * w, _places.first.dy * h)
        : Offset(w * 0.09, h * 0.42);
    final route = Path()..moveTo(last.dx, last.dy);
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
      ..color = Color(_isTraining ? 0xFFF7F0DC : 0xFFB3261E)
          .withValues(alpha: 0.75);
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
            [
              const Color(0x00000000),
              Color(_isTraining ? 0x4406121C : 0x446B4A2B),
            ],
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
      ..drawPath(outline(0), Paint()..color = _colors.$2)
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
