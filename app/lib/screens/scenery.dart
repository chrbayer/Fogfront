import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../map/glyphs.dart';
import '../theme.dart';
import '../version.dart';

/// A fleet at dusk, as the background of titles.
class Scenery extends StatelessWidget {
  const Scenery({super.key, this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(painter: const _SceneryPainter(), child: child),
  );
}

class _SceneryPainter extends CustomPainter {
  const _SceneryPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizon = h * 0.7;
    // Ships and sun keep their size on very wide windows.
    final unit = math.min(w, h * 1.45);
    final sky = Rect.fromLTRB(0, 0, w, horizon);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = ui.Gradient.linear(
          sky.topCenter,
          sky.bottomCenter,
          const [
            Color(0xFF0E2233),
            Color(0xFF2A4C63),
            Color(0xFFB9714A),
            Color(0xFFF2BE6B),
          ],
          const [0, 0.5, 0.86, 1],
        ),
    );
    final sun = Offset(w / 2 + unit * 0.2, horizon - unit * 0.02);
    canvas
      ..drawCircle(
        sun,
        unit * 0.42,
        Paint()
          ..shader = ui.Gradient.radial(sun, unit * 0.42, const [
            Color(0x88FFD88A),
            Color(0x00FFD88A),
          ]),
      )
      ..drawCircle(sun, unit * 0.095, Paint()..color = const Color(0xFFFFE9B8));
    final sea = Rect.fromLTRB(0, horizon, w, h);
    canvas.drawRect(
      sea,
      Paint()
        ..shader = ui.Gradient.linear(
          sea.topCenter,
          sea.bottomCenter,
          const [Color(0xFF8A6A5A), Color(0xFF2A4C63), Color(0xFF0E2233)],
          const [0, 0.25, 1],
        ),
    );
    final random = math.Random(4);
    for (var i = 0; i < 46; i++) {
      final depth = random.nextDouble();
      final y = horizon + (h - horizon) * (0.03 + 0.9 * depth);
      final spread = unit * (0.06 + 0.16 * depth);
      final x = sun.dx + (random.nextDouble() * 2 - 1) * spread;
      final length = unit * (0.015 + 0.05 * random.nextDouble());
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y),
            width: length,
            height: 1 + 1.6 * depth,
          ),
          const Radius.circular(2),
        ),
        Paint()
          ..color = const Color(0xFFFFD88A)
              .withValues(alpha: 0.65 * (1 - 0.7 * depth)),
      );
    }
    void ship(UnitType type, double x, double size, double sink, Color color) {
      final s = unit * size;
      final center = Offset(w / 2 + unit * x, horizon + unit * sink);
      // The hull ends at 19 of 24 on the drawing.
      paintGlyph(
        canvas,
        type,
        Rect.fromCenter(
          center: center - Offset(0, s * 0.25),
          width: s,
          height: s,
        ),
        color,
      );
    }

    ship(UnitType.destroyer, -0.42, 0.12, 0, const Color(0xFF7A5F58));
    ship(UnitType.carrier, 0.42, 0.17, 0.004, const Color(0xFF6B5450));
    _haze(canvas, Rect.fromLTRB(0, horizon - unit * 0.05, w, horizon + 6));
    ship(UnitType.battleship, -0.13, 0.42, 0.05, const Color(0xFF14222E));

    for (final (x, y, size) in const [
      (0.3, 0.42, 0.055),
      (0.37, 0.47, 0.045),
      (0.25, 0.49, 0.045),
    ]) {
      canvas
        ..save()
        ..translate(w / 2 + unit * x, h * y)
        ..rotate(-0.9);
      paintGlyph(
        canvas,
        UnitType.fighter,
        Rect.fromCenter(
          center: Offset.zero,
          width: unit * size,
          height: unit * size,
        ),
        const Color(0xFF14222E),
      );
      canvas.restore();
    }
  }

  void _haze(Canvas canvas, Rect area) => canvas.drawRect(
    area,
    Paint()
      ..shader = ui.Gradient.linear(
        area.topCenter,
        area.bottomCenter,
        const [Color(0x00F2BE6B), Color(0x88F2BE6B), Color(0x00F2BE6B)],
        const [0, 0.7, 1],
      ),
  );

  @override
  bool shouldRepaint(_SceneryPainter old) => false;
}

/// The name of the game above the fleet.
class TitleBanner extends StatelessWidget {
  const TitleBanner(this.title, {super.key, this.action, this.leading});
  final String title;
  final Widget? action;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final height = (MediaQuery.sizeOf(context).height * 0.36).clamp(
      170.0,
      360.0,
    );
    return SizedBox(
      height: height + top,
      child: Scenery(
        child: Padding(
          padding: EdgeInsets.only(top: top),
          child: Stack(
            children: [
              Align(
                alignment: const Alignment(0, -0.9),
                // Beside the buttons, also on small phones.
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 52),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title.toUpperCase(),
                      textAlign: TextAlign.center,
                      style:
                          display(
                            Theme.of(context).textTheme.displayMedium,
                            weight: FontWeight.w600,
                          ).copyWith(
                            color: paper,
                            letterSpacing: 6,
                            shadows: const [
                              Shadow(blurRadius: 12, color: Color(0xAA0E2233)),
                            ],
                          ),
                    ),
                  ),
                ),
              ),
              if (leading != null) Positioned(top: 4, left: 4, child: leading!),
              if (action != null) Positioned(top: 4, right: 4, child: action!),
              Positioned(
                right: 12,
                bottom: 6,
                child: Text(
                  appVersion,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: paper.withValues(alpha: 0.8)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
