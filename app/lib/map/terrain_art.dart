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
        code.write(switch (_terrain(view, x, y)) {
          null => '?',
          Terrain.land => '#',
          Terrain.sea => '.',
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
    canvas.restore();
    if (detailed) _plants(canvas);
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
