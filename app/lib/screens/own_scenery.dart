part of 'mission_scenery.dart';

/// Paints what a [Picture] describes.
class PictureView extends StatelessWidget {
  const PictureView(this.picture, {super.key});
  final Picture picture;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PicturePainter(picture),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.picture);
  final Picture picture;

  @override
  void paint(Canvas canvas, Size size) {
    final scene = _Scene(canvas, size);
    if (picture.like case final id?) return scene.paint(id);
    scene._own(picture);
  }

  @override
  bool shouldRepaint(_PicturePainter old) => old.picture != picture;
}

/// The light of a time of day.
class _Light {
  const _Light({
    required this.sky,
    required this.water,
    required this.haze,
    required this.color,
    required this.at,
    required this.size,
    required this.dark,
  });
  final List<Color> sky, water;
  final Color haze;

  /// Of sun or moon, and where it stands.
  final Color color;
  final (double, double) at;
  final double size;

  /// How much of the colour of things is lost, from 0 to 1.
  final double dark;

  static const of = {
    PictureTime.dawn: _Light(
      sky: [Color(0xFF3E5E7E), Color(0xFFD9A78E), Color(0xFFFFE3B6)],
      water: [Color(0xFFE3B897), Color(0xFF5F8096), Color(0xFF25425A)],
      haze: Color(0xFFF6DFC6),
      color: Color(0xFFFFF3D6),
      at: (0.5, 0.52),
      size: 0.08,
      dark: 0.42,
    ),
    PictureTime.day: _Light(
      sky: [Color(0xFF4E93BF), Color(0xFFA3CCDA), Color(0xFFF2EBD2)],
      water: [Color(0xFF8CC0C8), Color(0xFF34809C), Color(0xFF174D68)],
      haze: Color(0xFFEAF1EE),
      color: Color(0xFFFFF9E2),
      at: (-0.62, 0.22),
      size: 0.07,
      dark: 0.16,
    ),
    PictureTime.dusk: _Light(
      sky: [Color(0xFF2B1F3E), Color(0xFFA94A42), Color(0xFFF9B662)],
      water: [Color(0xFFC6784E), Color(0xFF5B3143), Color(0xFF20172A)],
      haze: Color(0xFFE8A57A),
      color: Color(0xFFFFE2A6),
      at: (0.16, 0.56),
      size: 0.12,
      dark: 0.62,
    ),
    PictureTime.night: _Light(
      sky: [Color(0xFF0A1422), Color(0xFF1E3348), Color(0xFF4E677A)],
      water: [Color(0xFF486575), Color(0xFF193043), Color(0xFF0A1622)],
      haze: Color(0xFF93A7B2),
      color: Color(0xFFEAF0E4),
      at: (-0.6, 0.24),
      size: 0.075,
      dark: 0.76,
    ),
  };
}

extension _Own on _Scene {
  void _own(Picture p) {
    final light = _Light.of[p.time]!;
    final bad = switch (p.sky) {
      PictureSky.clear => 0.0,
      PictureSky.clouds => 0.15,
      PictureSky.fog => 0.4,
      PictureSky.rain || PictureSky.snow => 0.55,
    };
    final gray = Color.lerp(const Color(0xFFA9B4B8), _ink, light.dark * 0.7)!;
    // Colours fade with the weather, and into the dark.
    Color dull(Color c) => Color.lerp(c, gray, bad)!;
    Color tone(Color c, [double near = 0.5]) => Color.lerp(
      Color.lerp(dull(c), light.sky.last, 0.35 * (1 - near))!,
      _ink,
      (light.dark * (0.55 + 0.45 * near)).clamp(0.0, 1.0),
    )!;

    // Ships need water, whatever was chosen.
    bool sails(UnitType? t) => t != null && _domains[t] == Domain.sea;
    final place =
        (sails(p.front) || sails(p.back)) &&
            p.place != PicturePlace.sea &&
            p.place != PicturePlace.coast
        ? PicturePlace.coast
        : p.place;
    final atSea = place == PicturePlace.sea || place == PicturePlace.coast;
    final horizon = atSea ? 0.6 : 0.68;

    // On land the hills begin a little lower than the sky ends.
    _sky([for (final c in light.sky) dull(c)], atSea ? horizon : 0.76);
    if (p.time == PictureTime.night && bad < 0.3) _stars(0.45);
    if (bad < 0.5) {
      final (x, y) = light.at;
      _light(at(x, y), light.size, light.color, 0.55 * (1 - bad));
    }
    if (p.sky != PictureSky.clear) _clouds();
    if (p.extras.contains(PictureExtra.lights)) {
      for (final (x, lean) in const [(0.2, 0.35), (0.45, -0.2), (0.7, 0.3)]) {
        _beam(at(x, horizon), lean, const Color(0xFFFFE9B8));
      }
    }

    final base = switch (place) {
      PicturePlace.desert => const Color(0xFFC79A5B),
      PicturePlace.winter => const Color(0xFFD7E1E6),
      PicturePlace.mountains => const Color(0xFF8A9186),
      PicturePlace.town => const Color(0xFF8D9079),
      _ => const Color(0xFF6E9A5E),
    };
    final far = tone(base, 0.1), mid = tone(base, 0.5), near = tone(base, 1);
    final isLit = light.dark > 0.5;
    final window = isLit ? const Color(0xFFFFC46B) : null;

    // Behind everything.
    if (p.extras.contains(PictureExtra.smoke)) {
      _smoke(at(0.72, horizon), 0.5, Color.lerp(_ink, gray, 0.2)!);
    }
    switch (place) {
      case PicturePlace.sea:
        break;
      case PicturePlace.coast:
        _hills(far, horizon + 0.005, 0.2, from: 0.05, seed: p.seed);
        _houses(
          0.72,
          horizon - 0.02,
          7,
          tone(const Color(0xFF75706C), 0.7),
          window,
          deep: 0.02,
        );
      case PicturePlace.mountains || PicturePlace.winter:
        final random = math.Random(p.seed);
        _peaks(far, horizon + 0.01, [
          for (var x = -1.5; x < 1.6; x += 0.42)
            (x + 0.2 * random.nextDouble(), 0.2 + 0.24 * random.nextDouble()),
        ]);
        _hills(mid, horizon + 0.05, 0.14, seed: p.seed + 1);
      case _:
        _hills(far, horizon + 0.01, 0.2, seed: p.seed);
        _hills(mid, horizon + 0.05, 0.12, seed: p.seed + 1);
    }

    if (atSea) {
      _sea([for (final c in light.water) dull(c)], horizon);
      if (bad < 0.5) {
        _glitter(light.at.$1, horizon, light.color);
      }
    } else {
      _ground(tone(base, 0.75), horizon + 0.04);
    }
    if (place == PicturePlace.town) {
      final wall = tone(const Color(0xFF75706C), 0.8);
      _houses(0.2, horizon + 0.03, 22, wall, window, tall: 1.5);
      _tower(at(0.5, horizon + 0.04), 0.4, wall);
      _tower(at(-0.5, horizon + 0.04), 0.3, wall);
    }
    if (place == PicturePlace.forest || place == PicturePlace.winter) {
      final random = math.Random(p.seed + 2);
      for (var x = -1.6; x < 1.6; x += 0.09) {
        final tall = 0.12 + 0.12 * random.nextDouble();
        _tree(
          at(x + 0.04 * random.nextDouble(), horizon + 0.07),
          tall,
          tone(const Color(0xFF38604A), 0.7),
        );
      }
    }
    if (p.sky == PictureSky.fog) _fog(horizon + 0.02, light.haze, 0.6);

    if (p.extras.contains(PictureExtra.derrick)) {
      final iron = tone(const Color(0xFF3B3630), 1);
      _derrick(0.92, horizon + 0.08, 0.34, iron);
      _derrick(0.66, horizon + 0.05, 0.24, iron);
    }
    if (p.extras.contains(PictureExtra.fort)) {
      if (place == PicturePlace.sea) {
        _hills(near, 0.8, 0.12, from: 0.3, seed: p.seed + 3);
      }
      _fort(
        0.72,
        switch (place) {
          PicturePlace.sea => 0.74,
          // On the hill, not in the water.
          PicturePlace.coast => horizon + 0.01,
          _ => horizon + 0.12,
        },
        0.3,
        tone(const Color(0xFF5C625F), 1),
      );
    }

    final dark = Color.lerp(_ink, base, light.dark > 0.5 ? 0.04 : 0.14)!;
    if (p.extras.contains(PictureExtra.blast)) {
      _flash(0.34, horizon + 0.02, 0.2);
    }
    if (p.back case final type?) {
      _motif(
        type,
        const (0.34, 0.8),
        0.3,
        Color.lerp(dark, dull(light.sky[1]), 0.22)!,
        horizon: horizon,
        atSea: atSea,
        toLeft: true,
        shore: mid,
      );
    }
    if (p.extras.contains(PictureExtra.planes)) {
      for (final (x, y, s) in const [
        (-0.1, 0.3, 0.12),
        (0.1, 0.2, 0.1),
        (0.13, 0.36, 0.1),
      ]) {
        _plane(x, y, s, 1.15, dark);
      }
    }
    if (p.extras.contains(PictureExtra.birds)) {
      for (final (x, y, s) in const [
        (-0.2, 0.2, 0.06),
        (-0.04, 0.3, 0.045),
        (0.2, 0.16, 0.05),
        (0.66, 0.28, 0.04),
      ]) {
        _bird(at(x, y), s * h);
      }
    }
    if (p.front case final type?) {
      _motif(
        type,
        const (-0.34, 0.92),
        0.62,
        dark,
        horizon: horizon,
        atSea: atSea,
        shore: near,
      );
    }
    if (p.extras.contains(PictureExtra.flag)) {
      if (atSea) _hills(near, 1.02, 0.13, to: -0.5, seed: p.seed + 4);
      _flag(at(-0.78, 0.94), 0.5);
    }
    if (p.sky == PictureSky.fog) _fog(0.88, light.haze, 0.35);
    if (p.sky == PictureSky.rain) _rain(p.seed);
    if (p.sky == PictureSky.snow) _snow(110);
  }

  /// A unit where it belongs: afloat, on firm ground or above both.
  void _motif(
    UnitType type,
    (double, double) place,
    double size,
    Color color, {
    required double horizon,
    required bool atSea,
    required Color shore,
    bool toLeft = false,
  }) {
    final (x, y) = place;
    switch (_domains[type]!) {
      case Domain.sea:
        if (toLeft) {
          _facingLeft(type, x, y - 0.02, size, color);
        } else {
          _ship(type, x, y - 0.06, size, color);
        }
        _foam(x, y - (toLeft ? 0.02 : 0.05), size * 0.42);
      case Domain.land:
        if (atSea) {
          // The beach it stands on.
          if (toLeft) {
            _hills(shore, y + 0.02, 0.09, from: x - 0.35, seed: 5);
          } else {
            _hills(shore, 1.02, 0.3, to: x + 0.75, seed: 9);
          }
        }
        if (toLeft) {
          _facingLeft(type, x, y - (atSea ? 0.05 : 0), size, color);
        } else {
          // High enough for all of it to be seen.
          _ship(type, x, y - 0.08, size, color);
        }
      case Domain.air when type != UnitType.helicopter:
        final c = at(x, toLeft ? 0.24 : 0.4);
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..rotate(toLeft ? -1.15 : 1.15);
        final s = h * size * 0.72;
        paintGlyph(
          canvas,
          type,
          Rect.fromCenter(center: Offset.zero, width: s, height: s),
          color,
        );
        canvas.restore();
      case Domain.air || Domain.orbit:
        final high = toLeft ? 0.32 : 0.52;
        if (toLeft) {
          _facingLeft(type, x, high, size * 0.8, color);
        } else {
          _ship(type, x, high, size * 0.8, color);
        }
    }
  }

  void _tree(Offset foot, double tall, Color color) {
    final t = h * tall;
    canvas.drawPath(
      Path()..addPolygon([
        foot + Offset(-t * 0.3, 0),
        foot + Offset(0, -t),
        foot + Offset(t * 0.3, 0),
      ], true),
      Paint()..color = color,
    );
  }

  void _rain(int seed) {
    final random = math.Random(seed);
    final paint = Paint()
      ..color = const Color(0x55E6EEF2)
      ..strokeWidth = math.max(0.8, h * 0.005);
    for (var i = 0; i < 130; i++) {
      final from = Offset(
        random.nextDouble() * w * 1.1,
        random.nextDouble() * h,
      );
      canvas.drawLine(from, from + Offset(-h * 0.025, h * 0.09), paint);
    }
  }
}

/// Where units belong, the same under all rules.
final _domains = {
  for (final rules in [
    RuleSet.expertWith({...RuleOption.values}),
    ...RuleSet.all,
  ])
    for (final type in rules.types) type: rules[type].domain,
};
