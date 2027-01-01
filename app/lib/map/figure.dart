import 'dart:math' as math;
import 'dart:typed_data';

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'glyphs.dart';
import 'terrain_art.dart';

/// Something in a [MapFigure], at a field.
sealed class Mark {
  const Mark(this.x, this.y);
  final double x;
  final double y;
}

class UnitMark extends Mark {
  const UnitMark(
    super.x,
    super.y,
    this.type, {
    this.player = 0,
    this.faint = false,
    this.dugIn = false,
    this.flight,
  });
  final UnitType type;
  final int player;
  final bool faint;
  final bool dugIn;

  /// Null for everybody who is not in space.
  final Flight? flight;
}

/// From the field to another one; [dashed] for ways that take longer.
class ArrowMark extends Mark {
  const ArrowMark(super.x, super.y, this.toX, this.toY, {this.dashed = false});
  final double toX;
  final double toY;
  final bool dashed;
}

/// A short text in a small box, such as a chance.
class LabelMark extends Mark {
  const LabelMark(super.x, super.y, this.text);
  final String text;
}

/// A piece of map for the manual, drawn like the real one. In [map], `.` is
/// sea, `#` clear land, `?` unknown, `*` a free city and `0` to `3` one of
/// that player; `f`, `h`, `r`, `s`, `d`, `m` and `^` are woods, hills, river,
/// swamp, desert, mountains and peaks, `x` and `o` wasteland on land and at
/// sea.
class MapFigure extends StatefulWidget {
  const MapFigure(
    this.map, {
    super.key,
    this.marks = const [],
    this.label,
    this.roads = const [],
    this.mines = const [],
    this.capitals = const [],
    this.open = const [],
    this.blocked = const [],
    this.resources = const [],
    this.usesGround = false,
  });

  final List<String> map;
  final List<Mark> marks;

  /// Fields with roads and mines, as column and row.
  final List<(int, int)> roads;
  final List<(int, int)> mines;
  final List<(int, int)> capitals;

  /// Around a besieged capital.
  final List<(int, int)> open;
  final List<(int, int)> blocked;

  /// Where oil fields can be built.
  final List<(int, int)> resources;

  /// For those who cannot see it.
  final String? label;

  /// Whether clear land is to be told from other ground, also if there is none.
  final bool usesGround;

  static const _grounds = {
    'f': Ground.forest,
    'h': Ground.hills,
    'r': Ground.river,
    's': Ground.swamp,
    'd': Ground.desert,
    'm': Ground.mountain,
    '^': Ground.peak,
    '~': Ground.deep,
    'x': Ground.waste,
    'o': Ground.waste,
  };

  @override
  State<MapFigure> createState() => _MapFigureState();
}

class _MapFigureState extends State<MapFigure> {
  final _art = TerrainArt();
  late final PlayerView _view = _build();

  PlayerView _build() {
    final cells = widget.map.join().split('');
    final hasGround =
        widget.usesGround || cells.any(MapFigure._grounds.containsKey);
    final state = GameState(
      rules: hasGround ? RuleSet.advanced : RuleSet.standard,
      grid: Grid(widget.map.first.length, widget.map.length),
      terrain: [
        for (final c in cells) '.~o'.contains(c) ? Terrain.sea : Terrain.land,
      ],
      ground: [
        if (hasGround)
          for (final c in cells) MapFigure._grounds[c] ?? Ground.clear,
      ],
      cities: {
        for (final (i, c) in cells.indexed)
          if (c == '*' || int.tryParse(c) != null)
            i: City(pos: i, owner: int.tryParse(c)),
      },
      units: {},
      resources: {
        for (final (x, y) in widget.resources) y * widget.map.first.length + x,
      },
      players: [
        PlayerState(
          explored: Uint8List.fromList([
            for (final c in cells) c == '?' ? 0 : 1,
          ]),
          roads: {
            for (final (x, y) in widget.roads) y * widget.map.first.length + x,
          },
          mines: {
            for (final (x, y) in widget.mines) y * widget.map.first.length + x,
          },
        ),
      ],
      rng: Rng(1),
      sight: Sight.all,
    );
    state.players.first.knownCities.addAll({
      for (final c in state.cities.values) c.pos: c.owner,
    });
    return viewFor(state, 0);
  }

  @override
  void dispose() {
    _art.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: widget.label,
    child: ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(
          aspectRatio: _view.grid.width / _view.grid.height,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _FigurePainter(
                _view,
                _art,
                widget.marks,
                widget.capitals,
                widget.open,
                widget.blocked,
                MediaQuery.devicePixelRatioOf(context),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _FigurePainter extends CustomPainter {
  _FigurePainter(
    this.view,
    this.art,
    this.marks,
    this.capitals,
    this.open,
    this.blocked,
    this.pixelRatio,
  );

  final PlayerView view;
  final TerrainArt art;
  final List<Mark> marks;
  final List<(int, int)> capitals;
  final List<(int, int)> open;
  final List<(int, int)> blocked;
  final double pixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = view.grid;
    final t = size.width / grid.width;
    canvas.clipRect(Offset.zero & size);
    art
      ..paint(canvas, view, Offset.zero, t, pixelRatio, (
        0,
        0,
        grid.width - 1,
        grid.height - 1,
      ))
      ..paintFog(canvas, Offset.zero & size);
    Rect field(double x, double y) => Rect.fromLTWH(x * t, y * t, t, t);
    for (final MapEntry(key: pos, value: owner) in view.knownCities.entries) {
      paintCity(
        canvas,
        colorOf(owner),
        field(grid.x(pos).toDouble(), grid.y(pos).toDouble()),
        player: owner,
      );
    }
    for (final (x, y) in capitals) {
      paintCapital(canvas, field(x.toDouble(), y.toDouble()));
    }
    for (final pos in view.resources) {
      paintResource(
        canvas,
        field(grid.x(pos).toDouble(), grid.y(pos).toDouble()),
      );
    }
    for (final pos in view.mines) {
      paintMine(canvas, field(grid.x(pos).toDouble(), grid.y(pos).toDouble()));
    }
    for (final m in marks.whereType<UnitMark>()) {
      if (m.flight case final flight?) {
        paintInSky(
          canvas,
          m.type,
          colorOf(m.player),
          field(m.x, m.y),
          player: m.player,
          reentry: flight == Flight.reentry,
        );
        continue;
      }
      paintUnitBadge(
        canvas,
        m.type,
        colorOf(m.player),
        field(m.x, m.y).deflate(t * 0.12),
        opacity: m.faint ? 0.45 : 1,
        player: m.player,
      );
      if (m.dugIn) paintTrench(canvas, field(m.x, m.y).deflate(t * 0.12));
    }
    for (final (fields, isOpen) in [(open, true), (blocked, false)]) {
      for (final (x, y) in fields) {
        paintRingField(
          canvas,
          field(x.toDouble(), y.toDouble()),
          isOpen: isOpen,
        );
      }
    }
    for (final m in marks) {
      switch (m) {
        case ArrowMark():
          _arrow(
            canvas,
            field(m.x, m.y).center,
            field(m.toX, m.toY).center,
            t,
            dashed: m.dashed,
          );
        case LabelMark():
          _label(canvas, field(m.x, m.y), m.text, t);
        case UnitMark():
      }
    }
  }

  void _arrow(
    Canvas canvas,
    Offset from,
    Offset to,
    double t, {
    required bool dashed,
  }) {
    final way = to - from, unit = way / way.distance;
    // Not across the unit it begins at, nor over the one it leads to.
    final a = from + unit * t * 0.46, b = to - unit * t * 0.4;
    final side = Offset(-unit.dy, unit.dx) * t * 0.15;
    final back = b - unit * t * 0.26;
    final line = Path();
    final length = (back - a).distance;
    final step = dashed ? t * 0.26 : length;
    for (var d = 0.0; d < length - 0.1; d += step) {
      final p = a + unit * d;
      final q = a + unit * math.min(length, d + (dashed ? step * 0.6 : step));
      line
        ..moveTo(p.dx, p.dy)
        ..lineTo(q.dx, q.dy);
    }
    final head = Path()..addPolygon([b, back + side, back - side], true);
    for (final (color, more) in [(navy, t * 0.07), (brass, 0.0)]) {
      canvas
        ..drawPath(
          line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = t * 0.09 + more
            ..strokeCap = StrokeCap.round
            ..color = color,
        )
        ..drawPath(
          head,
          Paint()
            ..style = more > 0 ? PaintingStyle.stroke : PaintingStyle.fill
            ..strokeWidth = more
            ..strokeJoin = StrokeJoin.round
            ..color = color,
        );
    }
  }

  void _label(Canvas canvas, Rect field, String text, double t) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: math.max(11, t * 0.27),
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromCenter(
      center: field.bottomCenter - Offset(0, t * 0.12),
      width: painter.width + 8,
      height: painter.height + 3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(5)),
      Paint()..color = const Color(0xDD12293B),
    );
    painter
      ..paint(canvas, box.topLeft + const Offset(4, 1.5))
      ..dispose();
  }

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.view != view || old.marks != marks;
}
