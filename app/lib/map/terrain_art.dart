import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/widgets.dart';

/// Paints land, sea and fog. Everything comes from what the player knows, so
/// the artwork gives nothing away.
///
/// The ground is drawn once per block of fields and kept as an image; only
/// blocks that change are drawn again.
class TerrainArt {
  static const _block = 8;

  /// Pixels per field of the images, by zoom level.
  static const _sizes = [16, 32, 64, 96, 128];

  static const _deep = Color(0xFF24638C);
  static const _shelf = Color(0xFF3E8CB0);
  static const _shallow = Color(0xFF6FB8C6);
  static const _sand = Color(0xFFE3D2A0);
  static const _wetSand = Color(0xFFC9B684);
  static const _grass = Color(0xFF7DA453);
  static const fog = Color(0xFF0D1822);

  PlayerView? _view;
  int _size = 0;
  final Map<int, _Block> _blocks = {};
  ui.Image? _fog;

  /// Frees all images. They are drawn again when they are needed.
  void dispose() {
    _clear();
    _fog?.dispose();
    _fog = null;
    _view = null;
  }

  void _clear() {
    for (final b in _blocks.values) {
      b.image.dispose();
    }
    _blocks.clear();
  }

  /// Draws the fields [x0] to [x1] and [y0] to [y1] with [tile] logical pixels
  /// each. [origin] is where the map begins on screen.
  void paint(
    Canvas canvas,
    PlayerView view,
    Offset origin,
    double tile,
    double pixelRatio,
    (int, int, int, int) fields,
  ) {
    final (x0, y0, x1, y1) = fields;
    final wanted = tile * pixelRatio * 0.8;
    final size = _sizes.firstWhere((s) => s >= wanted, orElse: () => 128);
    if (size != _size) {
      _clear();
      _size = size;
    }
    final changed = !identical(view, _view);
    if (changed) {
      final before = _view;
      if (before != null &&
          (before.grid.width != view.grid.width ||
              before.grid.height != view.grid.height)) {
        _clear();
      }
      _view = view;
      _fog?.dispose();
      _fog = _drawFog(view);
      for (final b in _blocks.values) {
        b.checked = false;
      }
    }

    final paint = Paint()..filterQuality = FilterQuality.medium;
    final across = (view.grid.width + _block - 1) ~/ _block;
    final used = <int>{};
    for (var by = y0 ~/ _block; by <= y1 ~/ _block; by++) {
      for (var bx = x0 ~/ _block; bx <= x1 ~/ _block; bx++) {
        final key = by * across + bx;
        used.add(key);
        final image = _imageOf(view, key, bx, by);
        canvas.drawImageRect(
          image,
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
          Rect.fromLTWH(
            origin.dx + bx * _block * tile,
            origin.dy + by * _block * tile,
            // A little more hides the seams between blocks.
            _block * tile + 0.5,
            _block * tile + 0.5,
          ),
          paint,
        );
      }
    }
    // Keep some neighbours for scrolling back, but not a whole large world.
    if (_blocks.length > used.length + 8) {
      _blocks.removeWhere((key, b) {
        if (used.contains(key)) return false;
        b.image.dispose();
        return true;
      });
    }
  }

  /// Darkens what is out of sight. Belongs right above the ground, as cities
  /// and old sightings have to stay legible.
  void paintFog(Canvas canvas, Rect map) {
    final image = _fog;
    if (image == null) return;
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      map,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  /// Two pixels per field; scaling it up makes the soft edges.
  static ui.Image _drawFog(PlayerView view) {
    final grid = view.grid;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final hidden = Paint()..color = fog;
    final remembered = Paint()..color = fog.withValues(alpha: 0.42);
    for (var y = 0; y < grid.height; y++) {
      var start = 0;
      int kind(int x) {
        final pos = grid.at(x, y);
        return view.terrain[pos] == null
            ? 0
            : view.visible.contains(pos)
            ? 2
            : 1;
      }

      while (start < grid.width) {
        final k = kind(start);
        var end = start + 1;
        while (end < grid.width && kind(end) == k) {
          end++;
        }
        if (k != 2) {
          canvas.drawRect(
            Rect.fromLTRB(start * 2, y * 2, end * 2, y * 2 + 2),
            k == 0 ? hidden : remembered,
          );
        }
        start = end;
      }
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(grid.width * 2, grid.height * 2);
    picture.dispose();
    return image;
  }

  ui.Image _imageOf(PlayerView view, int key, int bx, int by) {
    final known = _blocks[key];
    if (known != null && known.checked) return known.image;
    // Two more fields on each side shape what is seen of the coast.
    final code = StringBuffer();
    for (var y = by * _block - 2; y < (by + 1) * _block + 2; y++) {
      for (var x = bx * _block - 2; x < (bx + 1) * _block + 2; x++) {
        if (view.ground.isNotEmpty &&
            _terrain(view, x, y) != null &&
            view.knownCities.containsKey(view.grid.at(x, y))) {
          code.write('c');
        }
        if (_hasRoad(view, x, y)) code.write('/');
        code.write(switch (_terrain(view, x, y)) {
          null => '?',
          Terrain.land =>
            view.ground.isEmpty ? '#' : view.groundAt(view.grid.at(x, y)).index,
          Terrain.sea when _isWaste(view, x, y) => 'x',
          Terrain.sea => _isDeep(view, x, y) ? '~' : '.',
        });
      }
    }
    final content = '$code';
    if (known != null) {
      known.checked = true;
      if (known.content == content) return known.image;
      known.image.dispose();
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(_size.toDouble())
      ..translate(-bx * _block.toDouble(), -by * _block.toDouble());
    _Ground(
      view,
      bx * _block,
      by * _block,
      _block,
      detailed: _size > 16,
    ).paint(canvas);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_block * _size, _block * _size);
    picture.dispose();
    _blocks[key] = _Block(content, image);
    return image;
  }

  static bool _isDeep(PlayerView view, int x, int y) =>
      _terrain(view, x, y) == Terrain.sea &&
      view.groundAt(view.grid.at(x, y)) == Ground.deep;

  static bool _isWaste(PlayerView view, int x, int y) =>
      _terrain(view, x, y) != null &&
      view.groundAt(view.grid.at(x, y)) == Ground.waste;

  static bool _hasRoad(PlayerView view, int x, int y) =>
      _terrain(view, x, y) != null && view.roads.contains(view.grid.at(x, y));

  static Terrain? _terrain(PlayerView view, int x, int y) {
    final grid = view.grid;
    return x < 0 || y < 0 || x >= grid.width || y >= grid.height
        ? null
        : view.terrain[grid.at(x, y)];
  }
}

class _Block {
  _Block(this.content, this.image);
  final String content;
  final ui.Image image;
  bool checked = true;
}

/// Draws one block. One field is one unit long.
class _Ground {
  _Ground(this.view, this.left, this.top, this.count, {required this.detailed});

  final PlayerView view;
  final int left;
  final int top;
  final int count;
  final bool detailed;

  Terrain? _at(int x, int y) => TerrainArt._terrain(view, x, y);
  bool _isLand(int x, int y) => _at(x, y) == Terrain.land;
  bool _isSea(int x, int y) => _at(x, y) == Terrain.sea;

  /// The same number from 0 to 1 for the same field every time.
  static double _random(int x, int y, int salt) {
    var h = (x * 374761 + y * 668265 + salt * 144269) & 0x3FFFFFF;
    h = ((h ^ (h >> 13)) * 1597) & 0x3FFFFFF;
    h = ((h ^ (h >> 11)) * 1229) & 0x3FFFFFF;
    return ((h ^ (h >> 9)) & 0xFFFF) / 0x10000;
  }

  /// Bends straight lines a little, the same way in every block.
  static Offset _bend(double x, double y) => Offset(
    x +
        0.045 * math.sin(2.3 * y + 0.9 * x) +
        0.03 * math.sin(6.1 * y - 2.2 * x + 1),
    y +
        0.045 * math.sin(2.1 * x - 1.1 * y + 2) +
        0.03 * math.sin(5.7 * x + 2.6 * y),
  );

  void paint(Canvas canvas) {
    final area = Rect.fromLTWH(
      left.toDouble(),
      top.toDouble(),
      count.toDouble(),
      count.toDouble(),
    );
    canvas
      ..clipRect(area)
      ..drawRect(area, Paint()..color = TerrainArt._deep);
    _spots(canvas, const [Color(0xFF1C5278), Color(0xFF2E7299)], 0.5, 11);
    if (view.ground.isNotEmpty) _depths(canvas);

    // The sea becomes lighter towards the coast.
    _layer(canvas, TerrainArt._shelf, 0.5, blur: 0.16);
    _layer(canvas, TerrainArt._shallow, 0.2, blur: 0.07);
    if (detailed) _waves(canvas);
    _layer(canvas, TerrainArt._wetSand, 0.045);
    _layer(canvas, TerrainArt._sand, 0);

    canvas.saveLayer(area, Paint());
    _layer(canvas, TerrainArt._grass, -0.1);
    _spots(
      canvas,
      const [Color(0xFF668E43), Color(0xFF94B565), Color(0xFF86A650)],
      0.55,
      23,
      BlendMode.srcATop,
    );
    if (view.ground.isNotEmpty) _patches(canvas);
    canvas.restore();
    if (view.ground.isNotEmpty) {
      _GroundArt(this).paint(canvas);
      if (view.roads.isNotEmpty) _roads(canvas);
    } else if (detailed) {
      _plants(canvas);
    }
  }

  /// Connects every road with those next to it and with cities.
  void _roads(Canvas canvas) {
    final path = Path();
    Offset middle(int x, int y) => Offset(
      x + 0.5 + 0.12 * (_random(x, y, 211) - 0.5),
      y + 0.5 + 0.12 * (_random(x, y, 212) - 0.5),
    );
    for (var y = top - 1; y <= top + count; y++) {
      for (var x = left - 1; x <= left + count; x++) {
        if (!TerrainArt._hasRoad(view, x, y)) continue;
        final from = middle(x, y);
        // Also a road all by itself is to be seen.
        var alone = true;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0 || _at(x + dx, y + dy) == null) continue;
            bool goesOn(int dx, int dy) =>
                TerrainArt._hasRoad(view, x + dx, y + dy) ||
                _at(x + dx, y + dy) != null &&
                    view.knownCities.containsKey(view.grid.at(x + dx, y + dy));
            if (!goesOn(dx, dy)) continue;
            // Around a corner instead of across it.
            if (dx != 0 && dy != 0 && (goesOn(dx, 0) || goesOn(0, dy))) {
              continue;
            }
            alone = false;
            final to = middle(x + dx, y + dy);
            path
              ..moveTo(from.dx, from.dy)
              ..lineTo(to.dx, to.dy);
          }
        }
        if (!alone) continue;
        path
          ..moveTo(from.dx - 0.25, from.dy)
          ..lineTo(from.dx + 0.25, from.dy);
      }
    }
    for (final (color, width) in const [
      (Color(0xFF6B5A3C), 0.2),
      (Color(0xFFD8C49A), 0.13),
    ]) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width
          ..color = color,
      );
    }
  }

  /// Darkens water that is deep according to the rules, without hard edges.
  void _depths(Canvas canvas) {
    final path = Path();
    for (var y = top - 2; y < top + count + 2; y++) {
      for (var x = left - 2; x < left + count + 2; x++) {
        if (!TerrainArt._isDeep(view, x, y)) continue;
        path.addRect(
          Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1).inflate(0.02),
        );
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xA00A2A44)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.18),
    );
  }

  Ground? _groundAt(int x, int y) =>
      _isLand(x, y) ? view.groundAt(view.grid.at(x, y)) : null;

  static const _tones = {
    Ground.forest: Color(0xFF5F8A40),
    Ground.hills: Color(0xFF9AA65C),
    Ground.swamp: Color(0xFF6F8C62),
    Ground.desert: Color(0xFFDCC381),
    Ground.mountain: Color(0xFF9A9583),
    Ground.peak: Color(0xFFA9A79E),
    Ground.waste: Color(0xFF5A504A),
  };

  /// The colour of the ground below everything that stands on it, with soft
  /// edges between different kinds.
  void _patches(Canvas canvas) {
    canvas.saveLayer(
      null,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: 0.17,
          sigmaY: 0.17,
          tileMode: TileMode.decal,
        ),
    );
    for (var y = top - 1; y <= top + count; y++) {
      for (var x = left - 1; x <= left + count; x++) {
        final tone = _tones[_groundAt(x, y)];
        if (tone == null) continue;
        canvas.drawPath(
          _bent([
            // Uneven corners, so that the fields do not show.
            for (final (cx, cy) in const [(0, 0), (1, 0), (1, 1), (0, 1)])
              Offset(
                x + cx + 0.3 * (_random(x + cx, y + cy, 191) - 0.5),
                y + cy + 0.3 * (_random(x + cx, y + cy, 192) - 0.5),
              ),
          ]),
          Paint()..color = tone,
        );
      }
    }
    canvas.restore();
  }

  /// All land, larger by [grow] towards the sea, as one connected shape.
  void _layer(Canvas canvas, Color color, double grow, {double blur = 0}) {
    if (blur > 0) {
      canvas.saveLayer(
        null,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: blur,
            sigmaY: blur,
            tileMode: TileMode.decal,
          ),
      );
    }
    final paint = Paint()..color = color;
    for (var y = top - 1; y <= top + count; y++) {
      for (var x = left - 1; x <= left + count; x++) {
        if (_isLand(x, y)) {
          canvas.drawPath(_land(x, y, grow), paint);
        } else if (_isSea(x, y)) {
          _bays(canvas, x, y, grow, paint);
        }
      }
    }
    if (blur > 0) canvas.restore();
  }

  Path _land(int x, int y, double grow) {
    const overlap = 0.02;
    // Goes on below the fog, so that its soft edge does not look like a coast.
    double edge(int dx, int dy) => switch (_at(x + dx, y + dy)) {
      Terrain.sea => grow,
      Terrain.land => overlap,
      null => 0.3,
    };
    final l = x - edge(-1, 0), r = x + 1 + edge(1, 0);
    final t = y - edge(0, -1), b = y + 1 + edge(0, 1);
    double radius(int dx, int dy) =>
        _isSea(x + dx, y) && _isSea(x, y + dy) && _isSea(x + dx, y + dy)
        ? math.max(0.05, 0.36 + grow)
        : 0;
    final points = <Offset>[];
    void corner(double cx, double cy, double rad, double from) {
      final dx = cx == l ? -1 : 1, dy = cy == t ? -1 : 1;
      if (grow < 0 &&
          _isSea(x + dx, y + dy) &&
          !_isSea(x + dx, y) &&
          !_isSea(x, y + dy)) {
        // The neighbours keep their distance from the sea, so this has to, too.
        final inner = Offset(
          cx + dx * (grow - overlap),
          cy + dy * (grow - overlap),
        );
        final a = Offset(cx, inner.dy), b = Offset(inner.dx, cy);
        points.addAll(dx == dy ? [a, inner, b] : [b, inner, a]);
        return;
      }
      if (rad == 0) return points.add(Offset(cx, cy));
      for (var i = 0; i <= 5; i++) {
        final a = from + i * math.pi / 10;
        points.add(
          Offset(
            (cx == l ? l + rad : r - rad) + rad * math.cos(a),
            (cy == t ? t + rad : b - rad) + rad * math.sin(a),
          ),
        );
      }
    }

    corner(l, t, radius(-1, -1), math.pi);
    corner(r, t, radius(1, -1), -math.pi / 2);
    corner(r, b, radius(1, 1), 0);
    corner(l, b, radius(-1, 1), math.pi / 2);
    return _bent(points);
  }

  /// Rounds the inner corners of the coast from the sea side.
  void _bays(Canvas canvas, int x, int y, double grow, Paint paint) {
    for (final (dx, dy) in const [(-1, -1), (1, -1), (1, 1), (-1, 1)]) {
      if (!_isLand(x + dx, y) || !_isLand(x, y + dy)) continue;
      final p = Offset(
        dx < 0 ? x + grow : x + 1 - grow,
        dy < 0 ? y + grow : y + 1 - grow,
      );
      const size = 0.3;
      final a = p - Offset(dx * size, 0), b = p - Offset(0, dy * size);
      final out = Offset(dx * 0.03, dy * 0.03);
      canvas.drawPath(
        _bent([
          p + out,
          a + Offset(0, out.dy),
          for (var i = 0; i <= 4; i++)
            Offset.lerp(
              Offset.lerp(a, p, i / 4),
              Offset.lerp(p, b, i / 4),
              i / 4,
            )!,
          b + Offset(out.dx, 0),
        ]),
        paint,
      );
    }
  }

  static Path _bent(List<Offset> points) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final a = points[i], b = points[(i + 1) % points.length];
      final steps = math.max(1, ((b - a).distance * 6).ceil());
      for (var s = 0; s < steps; s++) {
        final p = Offset.lerp(a, b, s / steps)!;
        final q = _bend(p.dx, p.dy);
        i == 0 && s == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
    }
    return path..close();
  }

  /// Large soft patches that break up plain areas.
  void _spots(
    Canvas canvas,
    List<Color> colors,
    double strength,
    int salt, [
    BlendMode mode = BlendMode.srcOver,
  ]) {
    for (var y = top - 2; y < top + count + 2; y++) {
      for (var x = left - 2; x < left + count + 2; x++) {
        final chance = _random(x, y, salt);
        if (chance > 0.4) continue;
        final center = Offset(
          x + _random(x, y, salt + 1),
          y + _random(x, y, salt + 2),
        );
        final radius = 0.7 + _random(x, y, salt + 3);
        final color = colors[(chance * 100).floor() % colors.length];
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..blendMode = mode
            ..shader = ui.Gradient.radial(center, radius, [
              color.withValues(alpha: strength),
              color.withValues(alpha: 0),
            ]),
        );
      }
    }
  }

  void _waves(Canvas canvas) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x30FFFFFF);
    for (var y = top - 1; y <= top + count; y++) {
      for (var x = left - 1; x <= left + count; x++) {
        if (!_isSea(x, y) || _random(x, y, 41) > 0.35) continue;
        final cx = x + 0.2 + 0.4 * _random(x, y, 42);
        final cy = y + 0.2 + 0.6 * _random(x, y, 43);
        canvas.drawPath(
          Path()
            ..moveTo(cx, cy)
            ..quadraticBezierTo(cx + 0.07, cy - 0.07, cx + 0.14, cy)
            ..quadraticBezierTo(cx + 0.21, cy - 0.07, cx + 0.28, cy),
          paint,
        );
      }
    }
  }

  /// Trees and grass. Only decoration: all land is alike in the rules, so
  /// they stay small and quiet.
  void _plants(Canvas canvas) {
    final shade = Paint()..color = const Color(0x33203010);
    final dark = Paint()..color = const Color(0xFF557A3A);
    final light = Paint()..color = const Color(0xFF6B9148);
    final blade = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.022
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x5046682C);
    for (var y = top - 1; y <= top + count; y++) {
      for (var x = left - 1; x <= left + count; x++) {
        if (!_isLand(x, y)) continue;
        final wood =
            math.sin(x * 0.7 + 1.3 * math.sin(y * 0.5)) +
            math.sin(y * 0.8 + x * 0.3);
        final trees = wood > 0.7 ? (2 + 4 * _random(x, y, 61)).floor() : 0;
        for (var i = 0; i < trees; i++) {
          final c = Offset(
            x + 0.2 + 0.6 * _random(x, y, 70 + i),
            y + 0.2 + 0.6 * _random(x, y, 80 + i),
          );
          final r = 0.07 + 0.05 * _random(x, y, 90 + i);
          canvas
            ..drawCircle(c + Offset(r * 0.5, r * 0.6), r, shade)
            ..drawCircle(c, r, dark)
            ..drawCircle(c - Offset(r * 0.25, r * 0.3), r * 0.62, light);
        }
        if (trees == 0 && _random(x, y, 62) < 0.45) {
          final c = Offset(
            x + 0.25 + 0.5 * _random(x, y, 63),
            y + 0.3 + 0.5 * _random(x, y, 64),
          );
          for (final d in const [-0.05, 0.0, 0.05]) {
            canvas.drawLine(
              c + Offset(d * 0.8, 0),
              c + Offset(d * 1.5, -0.1 + d.abs()),
              blade,
            );
          }
        }
      }
    }
  }
}

/// Woods, hills, rivers and the like. Every kind has a shape of its own, so
/// that nobody has to tell them apart by colour.
class _GroundArt {
  _GroundArt(this.base);
  final _Ground base;

  static double _random(int x, int y, int salt) => _Ground._random(x, y, salt);

  void paint(Canvas canvas) {
    _rivers(canvas);
    // From back to front, as high things reach into the field behind.
    for (var y = base.top - 1; y <= base.top + base.count; y++) {
      for (var x = base.left - 1; x <= base.left + base.count; x++) {
        // Cities are drawn above and need room.
        if (base.view.knownCities.containsKey(
          _inside(x, y) ? base.view.grid.at(x, y) : -1,
        )) {
          continue;
        }
        switch (base._groundAt(x, y)) {
          case Ground.forest:
            _forest(canvas, x, y);
          case Ground.hills:
            _hills(canvas, x, y);
          case Ground.swamp:
            _swamp(canvas, x, y);
          case Ground.desert:
            _desert(canvas, x, y);
          case Ground.mountain:
            _mountain(canvas, x, y, snow: false);
          case Ground.peak:
            _mountain(canvas, x, y, snow: true);
          case Ground.clear:
            _grass(canvas, x, y);
          case Ground.waste:
            _waste(canvas, x, y);
          case null when TerrainArt._isWaste(base.view, x, y):
            _waste(canvas, x, y);
          case Ground.river || Ground.deep || null:
        }
      }
    }
  }

  bool _inside(int x, int y) =>
      x >= 0 && y >= 0 && x < base.view.grid.width && y < base.view.grid.height;

  /// Scorched for good: a crater with a glowing rim of ash and cracks. At sea
  /// the debris reaches up to the surface.
  void _waste(Canvas canvas, int x, int y) {
    final c = Offset(x + 0.5, y + 0.52);
    final sea = base._groundAt(x, y) == null;
    canvas.drawCircle(
      c,
      0.62,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          0.62,
          [
            Color(sea ? 0xF02A2B2C : 0xF0332C29),
            Color(sea ? 0xD033383A : 0xC0463D38),
            const Color(0x00463D38),
          ],
          const [0, 0.65, 1],
        ),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xCC15110F);
    for (var i = 0; i < 7; i++) {
      final way = i * math.pi * 2 / 7 + _random(x, y, 141 + i);
      final bend = way + 0.5 * (_random(x, y, 151 + i) - 0.5);
      final a = c + Offset.fromDirection(way, 0.2);
      final b = c + Offset.fromDirection(bend, 0.33);
      final d = c + Offset.fromDirection(way, 0.4 + 0.08 * _random(x, y, 161));
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(d.dx, d.dy),
        line,
      );
    }
    final rim = Rect.fromCenter(center: c, width: 0.5, height: 0.38);
    canvas
      ..drawOval(rim.inflate(0.035), Paint()..color = const Color(0xFF857468))
      ..drawOval(rim, Paint()..color = const Color(0xFF1B1614))
      ..drawOval(
        rim.deflate(0.07).translate(0, 0.03),
        Paint()..color = const Color(0xFF6B7A2C),
      )
      ..drawOval(
        rim.deflate(0.12).translate(0, 0.035),
        Paint()..color = const Color(0xFFA9B847),
      );
    for (var i = 0; i < 5; i++) {
      final stone =
          c +
          Offset.fromDirection(
            _random(x, y, 171 + i) * 2 * math.pi,
            0.36 + 0.09 * _random(x, y, 181 + i),
          );
      canvas.drawCircle(
        stone,
        0.02 + 0.02 * _random(x, y, 191 + i),
        Paint()..color = const Color(0xFF9A8A7D),
      );
    }
  }

  /// One continuous stream through all neighbouring fields, down to the sea.
  void _rivers(Canvas canvas) {
    bool river(int x, int y) => base._groundAt(x, y) == Ground.river;
    Offset middle(int x, int y) => Offset(
      x + 0.5 + 0.16 * (_random(x, y, 101) - 0.5),
      y + 0.5 + 0.16 * (_random(x, y, 102) - 0.5),
    );
    final course = Path();
    for (var y = base.top - 2; y <= base.top + base.count + 1; y++) {
      for (var x = base.left - 2; x <= base.left + base.count + 1; x++) {
        if (!river(x, y)) continue;
        final from = middle(x, y);
        var mouth = false;
        for (final (dx, dy) in const [
          (1, 0), (0, 1), (-1, 0), (0, -1), //
          (1, 1), (-1, 1), (1, -1), (-1, -1),
        ]) {
          final nx = x + dx, ny = y + dy;
          // Diagonals only where there is no way around the corner.
          final straight = dx == 0 || dy == 0;
          if (river(nx, ny)) {
            if (!straight && (river(x + dx, y) || river(x, y + dy))) continue;
            // Every stretch only once, not also on the way back.
            if (dy < 0 || dy == 0 && dx < 0) continue;
            final to = middle(nx, ny);
            final bend =
                Offset(to.dy - from.dy, from.dx - to.dx) *
                (0.7 * (_random(x + nx, y + ny, 103) - 0.5));
            final half = Offset.lerp(from, to, 0.5)! + bend;
            course
              ..moveTo(from.dx, from.dy)
              ..quadraticBezierTo(half.dx, half.dy, to.dx, to.dy);
          } else if (base._isSea(nx, ny) && !mouth) {
            mouth = true;
            course
              ..moveTo(from.dx, from.dy)
              ..lineTo(nx + 0.5 - dx * 0.35, ny + 0.5 - dy * 0.35);
          }
        }
        course.addOval(Rect.fromCircle(center: from, radius: 0.01));
      }
    }
    Paint line(double width, Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..drawPath(course, line(0.36, const Color(0xFFA9B06A)))
      ..drawPath(course, line(0.27, const Color(0xFF3E8CB0)))
      ..drawPath(course, line(0.13, const Color(0xFF62ABC4)));
  }

  void _forest(Canvas canvas, int x, int y) {
    final shade = Paint()..color = const Color(0x40182810);
    final trunk = Paint()..color = const Color(0xFF5A4630);
    for (var i = 0; i < 6; i++) {
      final c = Offset(
        x + 0.18 + (i % 3) * 0.32 + 0.12 * (_random(x, y, 110 + i) - 0.5),
        y + 0.36 + (i ~/ 3) * 0.42 + 0.14 * (_random(x, y, 120 + i) - 0.5),
      );
      final h = 0.34 + 0.1 * _random(x, y, 130 + i);
      final w = h * 0.62;
      final tone = Color.lerp(
        const Color(0xFF2F5C2C),
        const Color(0xFF47793A),
        _random(x, y, 140 + i),
      )!;
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: c + Offset(w * 0.2, h * 0.32),
            width: w * 1.2,
            height: h * 0.32,
          ),
          shade,
        )
        ..drawRect(
          Rect.fromLTWH(c.dx - 0.018, c.dy + h * 0.2, 0.036, h * 0.16),
          trunk,
        );
      for (final (up, wide) in const [(0.0, 1.0), (0.26, 0.76)]) {
        final foot = c.dy + h * (0.24 - up);
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, foot - h * 0.56)
            ..lineTo(c.dx + w * 0.5 * wide, foot)
            ..lineTo(c.dx - w * 0.5 * wide, foot)
            ..close(),
          Paint()..color = up == 0 ? tone : Color.lerp(tone, paperLight, 0.12)!,
        );
      }
    }
  }

  static const paperLight = Color(0xFFF7F0DC);

  void _hills(Canvas canvas, int x, int y) {
    for (final (dx, dy, w) in const [
      (0.32, 0.42, 0.5),
      (0.7, 0.54, 0.52),
      (0.42, 0.82, 0.62),
    ]) {
      final c = Offset(
        x + dx + 0.08 * (_random(x, y, 150 + (dx * 10).round()) - 0.5),
        y + dy,
      );
      final h = w * 0.42;
      Path arch(double from, double to) => Path()
        ..moveTo(c.dx + from * w, c.dy)
        ..quadraticBezierTo(
          c.dx + (from + to) / 2 * w,
          c.dy - h * 2,
          c.dx + to * w,
          c.dy,
        )
        ..close();
      canvas
        ..drawPath(arch(-0.5, 0.5), Paint()..color = const Color(0xFF7F8B45))
        ..drawPath(arch(-0.5, 0.22), Paint()..color = const Color(0xFFB0B86C));
    }
  }

  void _mountain(Canvas canvas, int x, int y, {required bool snow}) {
    final shapes = snow
        ? const [(0.5, 0.94, 0.98, 1.0)]
        : const [(0.3, 0.72, 0.62, 0.56), (0.62, 0.93, 0.76, 0.66)];
    for (final (dx, dy, w, h) in shapes) {
      final foot = Offset(
        x + dx + 0.06 * (_random(x, y, 160 + (dx * 10).round()) - 0.5),
        y + dy,
      );
      final top = foot - Offset(w * 0.06, h);
      final ridge = Offset(foot.dx + w * 0.1, foot.dy - h * 0.42);
      Path face(List<Offset> points) => Path()..addPolygon(points, true);
      final l = foot - Offset(w / 2, 0), r = foot + Offset(w / 2, 0);
      final low = foot + Offset(w * 0.04, 0);
      canvas
        ..drawPath(
          face([top, l, low, ridge]),
          Paint()
            ..color = snow ? const Color(0xFFA5A6A8) : const Color(0xFFA39B87),
        )
        ..drawPath(
          face([top, ridge, low, r]),
          Paint()
            ..color = snow ? const Color(0xFF6C7078) : const Color(0xFF756E60),
        );
      if (!snow) continue;
      Offset on(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;
      canvas
        ..drawPath(
          face([
            top,
            on(top, l, 0.46),
            on(top, low, 0.34) - Offset(w * 0.1, 0),
            on(top, low, 0.5) - Offset(w * 0.03, 0),
            on(top, ridge, 0.7),
          ]),
          Paint()..color = const Color(0xFFFFFFFF),
        )
        ..drawPath(
          face([
            top,
            on(top, ridge, 0.7),
            on(top, r, 0.32) - Offset(0, h * 0.02),
            on(top, r, 0.44),
          ]),
          Paint()..color = const Color(0xFFD3DEEA),
        );
    }
  }

  void _swamp(Canvas canvas, int x, int y) {
    for (final (dx, dy, w) in const [
      (0.3, 0.34, 0.42),
      (0.7, 0.62, 0.46),
      (0.3, 0.82, 0.32),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + dx, y + dy),
          width: w,
          height: w * 0.42,
        ),
        Paint()..color = const Color(0xFF4E7F86),
      );
    }
    final reed = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.03
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF3F5A30);
    final head = Paint()..color = const Color(0xFF6B4A2B);
    for (var i = 0; i < 4; i++) {
      final c = Offset(
        x + 0.2 + 0.21 * i,
        y + 0.45 + 0.4 * _random(x, y, 170 + i),
      );
      canvas
        ..drawLine(c, c - const Offset(0.02, 0.25), reed)
        ..drawLine(c, c + const Offset(0.07, -0.16), reed)
        ..drawOval(
          Rect.fromCenter(
            center: c - const Offset(0.02, 0.25),
            width: 0.045,
            height: 0.11,
          ),
          head,
        );
    }
  }

  void _desert(Canvas canvas, int x, int y) {
    final dune = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.03
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFB99B58);
    for (var i = 0; i < 3; i++) {
      final a = Offset(
        x + 0.12 + 0.3 * _random(x, y, 180 + i),
        y + 0.26 + 0.27 * i,
      );
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(a.dx + 0.14, a.dy - 0.1, a.dx + 0.26, a.dy)
          ..quadraticBezierTo(a.dx + 0.36, a.dy + 0.06, a.dx + 0.46, a.dy),
        dune,
      );
    }
    if (_random(x, y, 185) < 0.4) {
      final c = Offset(x + 0.72, y + 0.76);
      final cactus = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.055
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF56803F);
      canvas
        ..drawLine(c, c - const Offset(0, 0.3), cactus)
        ..drawPath(
          Path()
            ..moveTo(c.dx, c.dy - 0.1)
            ..lineTo(c.dx + 0.1, c.dy - 0.1)
            ..lineTo(c.dx + 0.1, c.dy - 0.2),
          cactus,
        );
    }
  }

  void _grass(Canvas canvas, int x, int y) {
    if (!base.detailed || _random(x, y, 62) > 0.4) return;
    final blade = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.022
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x5046682C);
    final c = Offset(
      x + 0.25 + 0.5 * _random(x, y, 63),
      y + 0.3 + 0.5 * _random(x, y, 64),
    );
    for (final d in const [-0.05, 0.0, 0.05]) {
      canvas.drawLine(
        c + Offset(d * 0.8, 0),
        c + Offset(d * 1.5, -0.1 + d.abs()),
        blade,
      );
    }
  }
}
