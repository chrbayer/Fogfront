import 'dart:math' as math;
import 'dart:typed_data';

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/camera.dart';
import '../map/glyphs.dart';
import '../map/overview.dart';
import '../map/terrain_art.dart';
import '../session/campaign.dart';
import '../session/workshop.dart';
import '../texts.dart';
import '../theme.dart';

/// What the map looks like to somebody who knows all of it.
PlayerView viewOf(Draft d) {
  final size = d.width * d.height;
  final state = GameState(
    rules: d.rules,
    grid: Grid(d.width, d.height),
    terrain: [
      for (final c in d.cells) c == Draft.sea ? Terrain.sea : Terrain.land,
    ],
    ground: d.rules.usesGround
        ? [for (var pos = 0; pos < size; pos++) d.groundAt(d.at(pos))]
        : const [],
    cities: {
      for (final f in d.cities)
        d.posOf(f): City(pos: d.posOf(f), owner: d.ownerOf(f)),
    },
    units: {},
    roads: d.roads.map(d.posOf).toSet(),
    resources: d.resources.map(d.posOf).toSet(),
    players: [
      PlayerState(
        explored: Uint8List(size)..fillRange(0, size, 1),
        roads: d.roads.map(d.posOf).toSet(),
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

/// The whole map, small.
class DraftOverview extends StatelessWidget {
  const DraftOverview(this.draft, {super.key});
  final Draft draft;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: draft.width / draft.height,
      child: RepaintBoundary(child: CustomPaint(painter: _SmallMap(draft))),
    ),
  );
}

class _SmallMap extends CustomPainter {
  const _SmallMap(this.draft);
  final Draft draft;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Grid(draft.width, draft.height);
    canvas.save();
    paintLand(
      canvas,
      size,
      grid,
      (pos) => draft.cells[pos] == Draft.sea ? Terrain.sea : Terrain.land,
      draft.rules.usesGround ? (pos) => draft.groundAt(draft.at(pos)) : null,
    );
    canvas.restore();
    final pen = OverviewPen(canvas, grid, size.width);
    for (final u in draft.units) {
      if (draft.isCity(u.field)) continue;
      pen.unit(draft.posOf(u.field), colorOf(u.owner));
    }
    for (final f in draft.cities) {
      pen.city(draft.posOf(f), colorOf(draft.ownerOf(f)));
    }
  }

  @override
  bool shouldRepaint(_SmallMap old) => true;
}

/// Shown when a game on an own map is set up.
class OwnMapCard extends StatelessWidget {
  const OwnMapCard(this.draft, {super.key});
  final Draft draft;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: TerrainArt.fog,
            child: SizedBox(
              height: 160,
              child: Center(child: DraftOverview(draft)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  draft.name.isEmpty ? l.unnamed : draft.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(l.rulesTitle(draft.rules)),
                Text(
                  '${l.playersN(draft.players)} · '
                  '${l.mapFields(draft.width, draft.height)}',
                ),
                Text('${l.sight}: ${l.sightName(draft.sight)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The map as large as it is played on, with everybody on it.
class DraftPainter extends CustomPainter {
  DraftPainter(
    this.draft,
    this.view,
    this.art,
    this.camera, {
    required this.pixelRatio,
    required this.isMission,
    this.selected,
  }) : super(repaint: camera);

  final Draft draft;

  /// Another one after every change.
  final PlayerView view;
  final TerrainArt art;
  final MapCamera camera;
  final double pixelRatio;
  final bool isMission;
  final Field? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final t = camera.tile;
    final origin = camera.toScreen(0, 0);
    final seen = camera.visible;
    final x0 = math.max(0, seen.left.floor());
    final y0 = math.max(0, seen.top.floor());
    final x1 = math.min(draft.width - 1, seen.right.ceil());
    final y1 = math.min(draft.height - 1, seen.bottom.ceil());
    if (x1 < x0 || y1 < y0) return;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = TerrainArt.fog);
    // The ground is drawn in blocks that may reach beyond the map.
    canvas
      ..save()
      ..clipRect(origin & Size(draft.width * t, draft.height * t));
    art.paint(canvas, view, origin, t, pixelRatio, (x0, y0, x1, y1));
    canvas.restore();

    if (t > 14) {
      final line = Paint()..color = const Color(0x24000000);
      for (var x = x0; x <= x1 + 1; x++) {
        canvas.drawLine(
          origin + Offset(x * t, y0 * t),
          origin + Offset(x * t, (y1 + 1) * t),
          line,
        );
      }
      for (var y = y0; y <= y1 + 1; y++) {
        canvas.drawLine(
          origin + Offset(x0 * t, y * t),
          origin + Offset((x1 + 1) * t, y * t),
          line,
        );
      }
    }
    // Where the map ends.
    canvas.drawRect(
      origin & Size(draft.width * t, draft.height * t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0x88FFFFFF),
    );

    Rect rectOf(Field f) =>
        Rect.fromLTWH(origin.dx + f.$1 * t, origin.dy + f.$2 * t, t, t);
    bool onScreen(Field f) =>
        f.$1 >= x0 && f.$1 <= x1 && f.$2 >= y0 && f.$2 <= y1;

    for (final f in draft.resources) {
      if (onScreen(f)) paintResource(canvas, rectOf(f));
    }
    final goals = isMission ? goalFields(draft) : const <Field>{};
    final inside = <Field, List<Setup>>{};
    for (final u in draft.units) {
      (inside[u.field] ??= []).add(u);
    }
    final names = <VoidCallback>[];
    for (final f in draft.cities) {
      if (!onScreen(f)) continue;
      final owner = draft.ownerOf(f), area = rectOf(f);
      paintCity(
        canvas,
        colorOf(owner),
        area,
        player: owner,
        size: CitySize.of(draft.quality[f] ?? RuleSet.fullCity),
      );
      if (draft.rules.hasCapitals && draft.capitals.contains(f)) {
        paintCapital(canvas, area);
      }
      if (t >= 36) names.add(() => _text(canvas, area, draft.nameOf(f)));
    }
    for (final f in goals) {
      if (!onScreen(f)) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rectOf(f).inflate(t * 0.03),
          Radius.circular(t * 0.22),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, t * 0.08)
          ..color = const Color(0xFFFFD166),
      );
    }
    for (final MapEntry(key: f, value: units) in inside.entries) {
      if (!onScreen(f)) continue;
      final area = rectOf(f);
      final isCity = draft.isCity(f);
      if (!isCity) {
        final u = units.first;
        paintUnitBadge(
          canvas,
          u.type,
          colorOf(u.owner),
          area.deflate(t * 0.12),
          player: u.owner,
        );
        if (u.count > 0) {
          _badge(canvas, area.bottomRight, '${u.count}', isLow: true);
        }
      } else {
        final all = units.fold(0, (n, u) => n + 1 + u.count);
        _badge(canvas, area.topRight, '$all');
      }
      if (!isMission) continue;
      final tags = {
        for (final u in units) ...[?u.tag, ?u.cargoTag],
      };
      for (final (i, tag) in tags.indexed) {
        paintTag(
          canvas,
          tag,
          Rect.fromLTWH(area.left + i * t * 0.34, area.top, t * 0.36, t * 0.36),
        );
      }
    }
    for (final name in names) {
      name();
    }
    if (selected case final f? when draft.contains(f)) {
      canvas.drawRect(
        rectOf(f),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white,
      );
    }
  }

  void _badge(Canvas canvas, Offset corner, String text, {bool isLow = false}) {
    final t = camera.tile;
    if (t < 20) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: t * 0.26,
          height: 1.1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = math.max(painter.width + t * 0.12, t * 0.34);
    final box = Rect.fromLTWH(
      corner.dx - width,
      isLow ? corner.dy - t * 0.34 : corner.dy,
      width,
      t * 0.34,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(t * 0.17)),
      Paint()..color = Colors.black87,
    );
    painter
      ..paint(
        canvas,
        box.center - Offset(painter.width / 2, painter.height / 2),
      )
      ..dispose();
  }

  void _text(Canvas canvas, Rect area, String text) {
    final t = camera.tile;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: (t * 0.24).clamp(10, 16),
          shadows: const [
            Shadow(blurRadius: 3),
            Shadow(blurRadius: 3),
            Shadow(blurRadius: 3),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: t * 2.4);
    painter
      ..paint(
        canvas,
        Offset(area.center.dx - painter.width / 2, area.bottom - t * 0.12),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(DraftPainter old) =>
      old.view != view ||
      old.selected != selected ||
      old.isMission != isMission ||
      old.pixelRatio != pixelRatio;
}

/// The cities the goal is about.
Set<Field> goalFields(Draft d) => {
  ...switch (d.goal) {
    Conquer(:final cities) => cities,
    Defend(:final city) || Ashore(:final city) || Raze(:final city) => [city],
    Sink() || Have() || Own() => const <Field>[],
  }.where((f) => d.contains(f) && d.isCity(f)),
};

IconData tagIcon(Tag tag) => switch (tag) {
  Tag.target => Icons.gps_fixed,
  Tag.keep => Icons.shield,
  Tag.hunt => Icons.star,
};

Color tagColor(Tag tag) => switch (tag) {
  Tag.target => const Color(0xFFC62828),
  Tag.keep => const Color(0xFF1565C0),
  Tag.hunt => const Color(0xFFB07A00),
};

/// A small sign that a unit matters.
void paintTag(Canvas canvas, Tag tag, Rect area) {
  if (area.width < 7) return;
  final icon = tagIcon(tag);
  canvas
    ..drawCircle(area.center, area.width / 2, Paint()..color = Colors.white)
    ..drawCircle(
      area.center,
      area.width / 2 - 1,
      Paint()..color = tagColor(tag),
    );
  final painter = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: area.width * 0.7,
        color: Colors.white,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter
    ..paint(canvas, area.center - Offset(painter.width / 2, painter.height / 2))
    ..dispose();
}
