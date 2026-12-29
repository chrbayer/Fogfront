import 'dart:async';
import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../map/overview.dart';
import '../theme.dart';
import 'manual_screen.dart';
import 'stats_screen.dart';

/// What the curves show.
enum Metric {
  cities,
  units,
  losses;

  int of(Tally t) => switch (this) {
    cities => t.cities,
    units => t.units,
    losses => t.losses,
  };
}

/// Looks back at a finished game: the whole map in time lapse and how the
/// players did.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.review,
    required this.names,
    this.player = 0,
    this.gaveUp,
    this.autoplay = false,
  });

  final Review review;
  final List<String> names;

  /// Whose numbers the statistics show first.
  final int player;

  /// Who gave up and in which turn, if computers went on from there.
  final ({int turn, int player})? gaveUp;

  /// Whether it plays at once, from where the player gave up.
  final bool autoplay;

  static Future<void> open(
    BuildContext context,
    Review review,
    List<String> names, {
    int player = 0,
    ({int turn, int player})? gaveUp,
    bool autoplay = false,
  }) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ReviewScreen(
        review: review,
        names: names,
        player: player,
        gaveUp: gaveUp,
        autoplay: autoplay,
      ),
    ),
  );

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late int _at = _last;
  Metric _metric = Metric.cities;
  Timer? _timer;

  List<Frame> get _frames => widget.review.frames;
  int get _last => _frames.length - 1;

  /// The frame in which the player gave up.
  late final int? _handover = switch (widget.gaveUp) {
    null => null,
    (:final turn, player: _) => math.max(
      0,
      _frames.indexWhere((f) => f.turn >= turn),
    ),
  };

  @override
  void initState() {
    super.initState();
    if (!widget.autoplay || _last == 0) return;
    _at = _handover ?? 0;
    // Once the screen has arrived.
    _timer = Timer(const Duration(milliseconds: 900), () {
      _timer = null;
      _play();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _go(int to) => setState(() => _at = to.clamp(0, _last));

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _play() {
    setState(() {
      if (_timer != null) return _stop();
      if (_at == _last) _at = 0;
      // Long games run faster, none takes much longer than 30 seconds.
      final pace = (24000 ~/ (_last - _at)).clamp(50, 400);
      _timer = Timer.periodic(Duration(milliseconds: pace), (_) {
        if (_at + 1 >= _last) _stop();
        _go(_at + 1);
      });
    });
  }

  void _choose(int at) {
    _stop();
    _go(at);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final review = widget.review;
    final frame = _frames[_at];
    final map = ColoredBox(
      color: navy,
      child: InteractiveViewer(
        maxScale: 6,
        child: Center(
          child: AspectRatio(
            aspectRatio: review.grid.width / review.grid.height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: CustomPaint(painter: _Land(review))),
                CustomPaint(
                  painter: _Pieces(
                    review,
                    frame,
                    _at == 0 ? frame : _frames[_at - 1],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_last > 0)
          Row(
            children: [
              IconButton(
                icon: Icon(_timer == null ? Icons.play_arrow : Icons.pause),
                tooltip: _timer == null ? l.play : l.pause,
                onPressed: _play,
              ),
              Expanded(
                child: Slider(
                  value: _at.toDouble(),
                  max: _last.toDouble(),
                  semanticFormatterCallback: (v) =>
                      l.turnN(_frames[v.round()].turn),
                  onChanged: (v) => _choose(v.round()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(l.turnN(frame.turn)),
              ),
            ],
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 8,
            children: [
              for (final m in Metric.values)
                ChoiceChip(
                  label: Text(switch (m) {
                    Metric.cities => l.cities,
                    Metric.units => l.units,
                    Metric.losses => l.losses,
                  }),
                  selected: _metric == m,
                  onSelected: (_) => setState(() => _metric = m),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Wrap(
            spacing: 20,
            runSpacing: 4,
            children: [
              for (final (p, name) in widget.names.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    CustomPaint(
                      size: const Size.square(12),
                      painter: _Sign(p, colorOf(p)),
                    ),
                    Flexible(child: Text(name)),
                    Text(
                      '${_metric.of(frame.tallies[p])}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (_last > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: LayoutBuilder(
              builder: (context, box) {
                final scaler = MediaQuery.textScalerOf(context);
                void go(Offset at) => _choose(
                  ReviewCurves.at(at.dx, box.maxWidth, _frames.length, scaler),
                );
                return GestureDetector(
                  onTapDown: (d) => go(d.localPosition),
                  onHorizontalDragUpdate: (d) => go(d.localPosition),
                  child: CustomPaint(
                    size: Size(box.maxWidth, 130 + scaler.scale(20)),
                    painter: ReviewCurves(
                      _frames,
                      _metric,
                      _at,
                      scaler,
                      DefaultTextStyle.of(context).style,
                      mark: _handover,
                    ),
                  ),
                );
              },
            ),
          ),
        if (widget.gaveUp case (:final turn, :final player))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l.playedOutSince(turn, widget.names[player]),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        if (_frames.first.turn > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l.reviewSince(_frames.first.turn),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        title: Text(l.review),
        actions: [
          if (review.records.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.bar_chart),
              tooltip: l.stats,
              onPressed: () {
                setState(_stop);
                StatsScreen.open(
                  context,
                  records: review.records.asMap(),
                  names: widget.names,
                  player: widget.player,
                  gaveUp: widget.gaveUp,
                );
              },
            ),
          const ManualButton(),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => box.maxWidth > box.maxHeight
              ? Row(
                  children: [
                    Expanded(child: map),
                    SizedBox(
                      width: math.min(360, box.maxWidth / 2),
                      child: SingleChildScrollView(child: controls),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Expanded(child: map),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: box.maxHeight * 0.6,
                      ),
                      child: SingleChildScrollView(child: controls),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Sign extends CustomPainter {
  const _Sign(this.player, this.color);
  final int player;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final area = (Offset.zero & size).deflate(1);
    // The rim keeps dark and light colours apart from any background.
    paintPlayerSign(canvas, player, area.inflate(1), paper);
    paintPlayerSign(canvas, player, area, color);
  }

  @override
  bool shouldRepaint(_Sign old) => old.color != color;
}

class _Land extends CustomPainter {
  const _Land(this.review);
  final Review review;

  @override
  void paint(Canvas canvas, Size size) =>
      paintLand(canvas, size, review.grid, (pos) => review.terrain[pos]);

  @override
  bool shouldRepaint(_Land old) => old.review != review;
}

/// Units as dots and cities as squares. Rings mark cities that have just
/// changed hands.
class _Pieces extends CustomPainter {
  const _Pieces(this.review, this.frame, this.before);
  final Review review;
  final Frame frame;
  final Frame before;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = OverviewPen(canvas, review.grid, size.width, largest: 6);
    for (final u in frame.units) {
      pen.unit(u.pos, colorOf(u.owner));
    }
    for (final (i, pos) in review.cities.indexed) {
      if (frame.owners[i] != Frame.gone) {
        pen.city(pos, colorOf(frame.owners[i]));
      }
      if (frame.owners[i] != before.owners[i]) {
        canvas.drawCircle(
          pen.at(pos),
          pen.small + 5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = brass,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Pieces old) => old.frame != frame;
}

/// One curve per player. Always drawn on light paper, on which the colours of
/// all players are legible; their signs tell similar ones apart.
class ReviewCurves extends CustomPainter {
  const ReviewCurves(
    this.frames,
    this.metric,
    this.current,
    this.scaler,
    this.style, {
    this.mark,
  });

  final List<Frame> frames;
  final Metric metric;
  final int current;
  final TextScaler scaler;
  final TextStyle style;

  /// A frame after which something was different.
  final int? mark;

  static const _right = 14.0;

  /// Room for the numbers of the scale.
  static double _left(TextScaler scaler) => 12 + scaler.scale(22);

  /// The frame at the horizontal position [x].
  static int at(double x, double width, int count, TextScaler scaler) {
    final left = _left(scaler);
    final share = (x - left) / (width - left - _right);
    return (share * (count - 1)).round().clamp(0, count - 1);
  }

  /// Whole numbers that divide the scale into at most four steps.
  static int step(int highest) {
    for (var unit = 1; ; unit *= 10) {
      for (final s in [unit, unit * 2, unit * 5]) {
        if (s * 4 >= highest) return s;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      Paint()..color = paper,
    );
    TextPainter label(String text) => TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(color: navy, fontSize: 11),
      ),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
    )..layout();

    var highest = 1;
    for (final f in frames) {
      for (final t in f.tallies) {
        highest = math.max(highest, metric.of(t));
      }
    }
    final by = step(highest);
    final top = (highest / by).ceil() * by;
    final first = label('${frames.first.turn}');
    final last = label('${frames.last.turn}');
    final area = Rect.fromLTRB(
      _left(scaler),
      12,
      size.width - _right,
      size.height - first.height - 8,
    );
    double x(int i) => area.left + area.width * i / (frames.length - 1);
    double y(int value) => area.bottom - area.height * value / top;

    for (var v = 0; v <= top; v += by) {
      canvas.drawLine(
        Offset(area.left, y(v)),
        Offset(area.right, y(v)),
        Paint()..color = navy.withValues(alpha: v == 0 ? 0.5 : 0.14),
      );
      final text = label('$v');
      text.paint(
        canvas,
        Offset(area.left - 6 - text.width, y(v) - text.height / 2),
      );
    }
    if (mark case final mark?) {
      canvas.drawRect(
        Rect.fromLTRB(x(mark), area.top - 6, area.right, area.bottom),
        Paint()..color = brass.withValues(alpha: 0.22),
      );
    }
    first.paint(canvas, Offset(area.left, area.bottom + 4));
    last.paint(canvas, Offset(area.right - last.width, area.bottom + 4));
    canvas.drawLine(
      Offset(x(current), area.top - 6),
      Offset(x(current), area.bottom),
      Paint()
        ..strokeWidth = 1.5
        ..color = navy.withValues(alpha: 0.6),
    );

    final players = frames.first.tallies.length;
    void sign(int p, int i, double radius) {
      final center = Offset(x(i), y(metric.of(frames[i].tallies[p])));
      final area = Rect.fromCircle(center: center, radius: radius);
      paintPlayerSign(canvas, p, area.inflate(2), paper);
      paintPlayerSign(canvas, p, area, colorOf(p));
    }

    for (var p = 0; p < players; p++) {
      final line = Path();
      for (var i = 0; i < frames.length; i++) {
        final at = Offset(x(i), y(metric.of(frames[i].tallies[p])));
        i == 0 ? line.moveTo(at.dx, at.dy) : line.lineTo(at.dx, at.dy);
      }
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = colorOf(p),
      );
    }
    for (var p = 0; p < players; p++) {
      // Shifted, so that the signs of equal curves do not hide each other.
      for (var k = 0; k < 3; k++) {
        final i = (frames.length - 1) * (k * players + p + 1) ~/ (3 * players);
        if (i != current && i > 0) sign(p, i, 3.5);
      }
      sign(p, current, 5);
    }
  }

  @override
  bool shouldRepaint(ReviewCurves old) =>
      old.current != current ||
      old.metric != metric ||
      old.frames != frames ||
      old.scaler != scaler;
}
