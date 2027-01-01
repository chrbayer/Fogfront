import 'dart:math' as math;
import 'dart:typed_data';

import 'package:empire_core/empire_core.dart';
import 'package:empire_skirmish/empire_skirmish.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../map/camera.dart';
import '../map/glyphs.dart';
import '../map/terrain_art.dart';
import '../theme.dart';
import 'game.dart';

/// The map of a skirmish, drawn like all others.
class BattleView extends StatefulWidget {
  const BattleView(this.game, {super.key});
  final SkirmishGame game;

  @override
  State<BattleView> createState() => _BattleViewState();
}

class _BattleViewState extends State<BattleView> {
  final _art = TerrainArt();
  late final _camera = MapCamera(widget.game.battle.grid);
  late final PlayerView _ground = groundOf(widget.game.battle);
  double _lastScale = 1;
  bool _isNew = true;

  @override
  void initState() {
    super.initState();
    widget.game.onFocus = (pos) {
      if (!_camera.shows(pos)) _camera.moveTo(_camera.centerOf(pos));
    };
  }

  @override
  void dispose() {
    widget.game.onFocus = null;
    _art.dispose();
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (_camera.resize(box.biggest) && _isNew) {
        _isNew = false;
        // The whole height if possible, with fields large enough to tap.
        final grid = widget.game.battle.grid;
        final tile = (box.maxHeight / grid.height).clamp(40.0, 56.0);
        _camera.zoom(tile / _camera.tile, box.biggest.center(Offset.zero));
        final home = widget.game.battle.owners.entries.firstWhere(
          (e) =>
              e.value == widget.game.viewer &&
              widget.game.battle.fields[e.key] == Field.headquarters,
          orElse: () => widget.game.battle.owners.entries.first,
        );
        _camera.moveTo(_camera.centerOf(home.key));
      }
      return Listener(
        onPointerSignal: (signal) {
          if (signal is PointerScrollEvent) {
            _camera.zoom(
              math.exp(-signal.scrollDelta.dy / 400),
              signal.localPosition,
            );
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (_) => _lastScale = 1,
          onScaleUpdate: (d) {
            _camera
              ..pan(d.focalPointDelta)
              ..zoom(d.scale / _lastScale, d.localFocalPoint);
            _lastScale = d.scale;
          },
          onTapUp: (d) {
            if (_camera.posAt(d.localPosition) case final pos?) {
              widget.game.tap(pos);
            }
          },
          child: ClipRect(
            child: CustomPaint(
              size: Size.infinite,
              painter: _BattlePainter(
                widget.game,
                _camera,
                _art,
                _ground,
                MediaQuery.devicePixelRatioOf(context),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The land below, in the words of the other games, whose artist draws it.
PlayerView groundOf(Battle battle) => viewFor(
  GameState(
    rules: RuleSet.advanced,
    grid: battle.grid,
    terrain: [
      for (final f in battle.fields)
        f == Field.sea ? Terrain.sea : Terrain.land,
    ],
    ground: [
      for (final f in battle.fields)
        switch (f) {
          Field.forest => Ground.forest,
          Field.hills => Ground.hills,
          Field.mountain => Ground.mountain,
          Field.river => Ground.river,
          _ => Ground.clear,
        },
    ],
    cities: {for (final pos in battle.owners.keys) pos: City(pos: pos)},
    units: {},
    players: [
      PlayerState(
        explored: Uint8List.fromList(List.filled(battle.grid.size, 1)),
        roads: {
          for (final (pos, f) in battle.fields.indexed)
            if (f == Field.road || f.canBeTaken) pos,
        },
      ),
    ],
    rng: Rng(1),
    sight: Sight.all,
  ),
  0,
);

class _BattlePainter extends CustomPainter {
  _BattlePainter(this.game, this.camera, this.art, this.ground, this.pixelRatio)
    : super(repaint: Listenable.merge([game, camera]));

  final SkirmishGame game;
  final MapCamera camera;
  final TerrainArt art;
  final PlayerView ground;
  final double pixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final battle = game.battle, grid = battle.grid, t = camera.tile;
    final origin = camera.toScreen(0, 0);
    canvas.drawRect(Offset.zero & size, Paint()..color = TerrainArt.fog);
    final seen = camera.visible;
    int inX(double x) => x.floor().clamp(0, grid.width - 1);
    int inY(double y) => y.floor().clamp(0, grid.height - 1);
    art.paint(canvas, ground, origin, t, pixelRatio, (
      inX(seen.left),
      inY(seen.top),
      inX(seen.right),
      inY(seen.bottom),
    ));
    if (game.isCovered) return;
    Rect at(Offset p) => (origin + p * t) & Size.square(t);
    Rect field(int pos) =>
        at(Offset(grid.x(pos).toDouble(), grid.y(pos).toDouble()));

    for (final MapEntry(key: pos, value: owner) in battle.owners.entries) {
      final color = colorOf(owner), box = field(pos);
      if (battle.fields[pos] == Field.barracks) {
        paintBarracks(canvas, color, box, player: owner);
      } else {
        paintCity(canvas, color, box, player: owner);
        if (battle.fields[pos] == Field.headquarters) paintCapital(canvas, box);
      }
    }
    final fog = Paint()..color = TerrainArt.fog.withValues(alpha: 0.5);
    for (var pos = 0; pos < grid.size; pos++) {
      if (!game.visible.contains(pos)) {
        canvas.drawRect(field(pos).inflate(0.3), fog);
      }
    }

    void tint(int pos, Color color, {bool frame = false}) {
      final box = field(pos).deflate(t * 0.03);
      canvas.drawRect(box, Paint()..color = color.withValues(alpha: 0.38));
      if (!frame) return;
      canvas.drawRect(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, t * 0.06)
          ..color = color,
      );
    }

    final chosen = game.selected;
    if (chosen != null && !game.isUnloading) {
      for (final pos in game.reach.keys) {
        if (pos == chosen.pos ||
            battle.canStopAt(chosen, pos) ||
            battle.canJoinAt(chosen, pos)) {
          tint(pos, Colors.white);
        }
      }
    }
    if (chosen != null && game.isUnloading) {
      for (final pos in battle.around(game.place!)) {
        if (battle.canUnload(chosen, game.place!, pos)) {
          tint(pos, brass, frame: true);
        }
      }
    }
    if (game.watched case final foe? when foe.owner != game.viewer) {
      for (final pos in game.reach.keys) {
        tint(pos, const Color(0xFFD9341E));
      }
    }
    if (game.barracks case final pos?) tint(pos, brass, frame: true);

    for (final troop in game.shown) {
      final moved = chosen?.id == troop.id && game.to != null;
      final place = game.places[troop.id];
      if (place == null &&
          troop.owner != game.viewer &&
          !game.visible.contains(troop.pos) &&
          game.flash?.pos != troop.pos) {
        continue;
      }
      final box = place == null ? field(troop.pos) : at(place);
      _troop(canvas, troop, box, t, opacity: moved ? 0.35 : 1);
    }
    for (final pos in game.targets.keys) {
      tint(pos, const Color(0xFFE02B1D), frame: true);
      if (pos == game.target) _aim(canvas, field(pos));
    }
    if (chosen != null && game.to != null) {
      _arrow(canvas, [
        for (final p in Battle.wayTo(game.to!, game.reach)) field(p).center,
      ], t);
      final box = field(game.to!);
      _troop(
        canvas,
        chosen,
        battle.canJoinAt(chosen, game.to!)
            ? box.shift(Offset(t * 0.16, -t * 0.16))
            : box,
        t,
      );
    }
    if (chosen != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          field(game.place!).deflate(t * 0.04),
          Radius.circular(t * 0.2),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, t * 0.07)
          ..color = Colors.white,
      );
    }
    if (game.flash case final flash?) {
      final box = field(flash.pos);
      canvas.drawCircle(
        box.center,
        t * 0.5,
        Paint()..color = const Color(0xB3E02B1D),
      );
      _text(canvas, flash.text, box.center, t * 0.5);
    }
  }

  void _troop(
    Canvas canvas,
    Troop troop,
    Rect box,
    double t, {
    double opacity = 1,
  }) {
    final area = box.deflate(t * 0.12);
    final color = colorOf(troop.owner);
    final isTired = troop.done && troop.owner == game.battle.player;
    paintTroopBadge(
      canvas,
      troop.type,
      isTired ? Color.lerp(color, const Color(0xFF3A4046), 0.6)! : color,
      area,
      opacity: opacity,
      player: troop.owner,
    );
    if (opacity < 1) return;
    if (troop.strength < 10) {
      final center = area.bottomRight - Offset(t * 0.1, t * 0.1);
      canvas
        ..drawCircle(center, t * 0.19, Paint()..color = navy)
        ..drawCircle(
          center,
          t * 0.19,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = paper,
        );
      _text(canvas, '${troop.strength}', center, t * 0.28);
    }
    if (game.battle.passengerOf(troop) != null) {
      canvas.drawCircle(
        area.topRight + Offset(-t * 0.08, t * 0.08),
        t * 0.1,
        Paint()..color = brass,
      );
    }
    if (troop.taken > 0) {
      final bar = Rect.fromLTWH(box.left + t * 0.1, box.top, t * 0.8, t * 0.1);
      canvas
        ..drawRect(bar.inflate(1), Paint()..color = navy)
        ..drawRect(
          Rect.fromLTWH(
            bar.left,
            bar.top,
            bar.width * troop.taken / Battle.toTake,
            bar.height,
          ),
          Paint()..color = brass,
        );
    }
  }

  void _aim(Canvas canvas, Rect box) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, box.width * 0.06)
      ..color = Colors.white;
    final c = box.center, r = box.width * 0.3;
    canvas.drawCircle(c, r, paint);
    for (final d in const [
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
      Offset(0, -1),
    ]) {
      canvas.drawLine(c + d * r * 0.5, c + d * r * 1.5, paint);
    }
  }

  void _arrow(Canvas canvas, List<Offset> points, double t) {
    if (points.length < 2) return;
    final line = Path()..addPolygon(points, false);
    for (final (color, width) in [(navy, t * 0.2), (brass, t * 0.12)]) {
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width
          ..color = color,
      );
    }
  }

  void _text(Canvas canvas, String text, Offset center, double size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: size,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, center - Offset(painter.width, painter.height) / 2)
      ..dispose();
  }

  @override
  bool shouldRepaint(_BattlePainter old) => true;
}

/// Somebody in a list.
class TroopBadge extends StatelessWidget {
  const TroopBadge(this.type, this.player, {super.key, this.size = 44});
  final TroopType type;
  final int player;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _TroopPainter(type, player, colorOf(player)),
  );
}

class _TroopPainter extends CustomPainter {
  const _TroopPainter(this.type, this.player, this.color);
  final TroopType type;
  final int player;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      paintTroopBadge(canvas, type, color, Offset.zero & size, player: player);

  @override
  bool shouldRepaint(_TroopPainter old) =>
      old.type != type || old.color != color;
}
