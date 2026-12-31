import 'dart:async';
import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import 'camera.dart';
import 'map_painter.dart';
import 'terrain_art.dart';

/// The map: drag to move, pinch or scroll to zoom, tap to act.
class MapView extends StatefulWidget {
  const MapView({super.key, required this.controller, required this.camera});

  final GameController controller;
  final MapCamera camera;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late final _travel = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..addListener(_travelStep);
  late final _move = AnimationController(vsync: this, value: 1);
  final Map<int, List<int>> _moves = {};
  final _terrain = TerrainArt();
  Offset _from = Offset.zero, _to = Offset.zero;
  final Set<int> _flashes = {};
  final Set<int> _nukes = {};
  late final StreamSubscription<List<GameEvent>> _events;
  double _lastScale = 1;
  int _focusRequest = 0;
  GameEvent? _struck;

  MapCamera get _camera => widget.camera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller
      ..onFocus = _focus
      ..onStrike = _strike;
    _events = widget.controller.session.events.listen((events) {
      _showMoves(events);
      _showFights(events);
    });
  }

  @override
  void dispose() {
    widget.controller
      ..onFocus = null
      ..onStrike = null;
    _events.cancel();
    _flash.dispose();
    _travel.dispose();
    _move.dispose();
    _terrain.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The system may drop images on the graphics card in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(_terrain.dispose);
  }

  void _showMoves(List<GameEvent> events) {
    final own = widget.controller.view.player;
    final paths = <int, List<int>>{};
    for (final e in events) {
      if (e
          case UnitMoved(
            :final owner,
            unit: final unit?,
            from: final from?,
            to: final to?,
          )
          when owner == own) {
        (paths[unit] ??= [from]).add(to);
      }
    }
    if (paths.isEmpty) return;
    _moves
      ..clear()
      ..addAll(paths);
    final steps = paths.values.map((p) => p.length - 1).reduce(math.max);
    _move
      ..duration = Duration(milliseconds: math.min(110 + 60 * steps, 500))
      ..forward(from: 0);
  }

  void _showFights(List<GameEvent> events) {
    final fields = {
      for (final e in events)
        if (e
            case Combat(:final pos) ||
                Shelled(:final pos) ||
                MineStruck(:final pos) ||
                NuclearStrike(:final pos) ||
                CityAttacked(city: final pos))
          pos,
    };
    if (fields.isEmpty) return;
    _flashes
      ..clear()
      ..addAll(fields);
    _nukes
      ..clear()
      ..addAll([
        for (final e in events)
          if (e case NuclearStrike(:final pos, worked: true)) pos,
      ]);
    _flash.forward(from: 0);
  }

  void _strike(GameEvent fight) {
    if (!mounted) return;
    setState(() => _struck = fight);
    _showFights([fight]);
  }

  /// Waits for the next frame: the panel below may be about to grow and hide
  /// what can still be seen now.
  void _focus(int pos, {bool center = false}) {
    final request = ++_focusRequest;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && request == _focusRequest) _moveTo(pos, center);
      })
      ..scheduleFrame();
  }

  void _moveTo(int pos, bool center) {
    // On the way somewhere else, only the place it leads to counts.
    final end = _travel.isAnimating ? _to : _camera.center;
    if (!center && _camera.shows(pos, center: end)) return;
    _from = _camera.center;
    _to = _camera.focusOf(pos);
    _travel.forward(from: 0);
  }

  void _travelStep() => _camera.moveTo(
    Offset.lerp(_from, _to, Curves.easeOut.transform(_travel.value))!,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (_camera.resize(constraints.biggest)) {
        // The overview was built before the new size was known.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _camera.resized();
        });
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
          onScaleStart: (_) {
            _travel.stop();
            _lastScale = 1;
          },
          onScaleUpdate: (d) {
            _camera.pan(d.focalPointDelta);
            if (d.scale != _lastScale) {
              _camera.zoom(d.scale / _lastScale, d.localFocalPoint);
              _lastScale = d.scale;
            }
          },
          onTapUp: (d) {
            final pos = _camera.posAt(d.localPosition);
            if (pos == null) return;
            // On small fields, a finger easily hits the wrong one.
            final precise =
                d.kind == PointerDeviceKind.mouse || _camera.tile >= 32;
            widget.controller.tap(pos, precise: precise);
          },
          onLongPressStart: (d) {
            final pos = _camera.posAt(d.localPosition);
            if (pos != null) widget.controller.hold(pos);
          },
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: MapPainter(
                controller: widget.controller,
                camera: _camera,
                flashes: _flashes,
                nukes: _nukes,
                flash: _flash,
                struck: _struck,
                moves: _moves,
                move: _move,
                terrain: _terrain,
                pixelRatio: MediaQuery.devicePixelRatioOf(context),
              ),
            ),
          ),
        ),
      );
    },
  );
}
