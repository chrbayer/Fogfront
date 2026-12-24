import 'dart:async';
import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import 'camera.dart';
import 'map_painter.dart';

/// The map: drag to move, pinch or scroll to zoom, tap to act.
class MapView extends StatefulWidget {
  const MapView({super.key, required this.controller, required this.camera});

  final GameController controller;
  final MapCamera camera;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> with TickerProviderStateMixin {
  late final _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late final _travel = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..addListener(_travelStep);
  Offset _from = Offset.zero, _to = Offset.zero;
  final Set<int> _flashes = {};
  late final StreamSubscription<List<GameEvent>> _events;
  double _lastScale = 1;
  int _focusRequest = 0;

  MapCamera get _camera => widget.camera;

  @override
  void initState() {
    super.initState();
    widget.controller.onFocus = _focus;
    _events = widget.controller.session.events.listen(_showFights);
  }

  @override
  void dispose() {
    widget.controller.onFocus = null;
    _events.cancel();
    _flash.dispose();
    _travel.dispose();
    super.dispose();
  }

  void _showFights(List<GameEvent> events) {
    final fields = {
      for (final e in events)
        if (e case Combat(:final pos) || CityAttacked(city: final pos)) pos,
    };
    if (fields.isEmpty) return;
    _flashes
      ..clear()
      ..addAll(fields);
    _flash.forward(from: 0);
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
    _to = _camera.centerOf(pos);
    _travel.forward(from: 0);
  }

  void _travelStep() => _camera.moveTo(
    Offset.lerp(_from, _to, Curves.easeOut.transform(_travel.value))!,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _camera.resize(constraints.biggest);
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
            if (pos != null) widget.controller.tap(pos);
          },
          onLongPressStart: (d) {
            final pos = _camera.posAt(d.localPosition);
            if (pos != null) widget.controller.open(pos);
          },
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: MapPainter(
                controller: widget.controller,
                camera: _camera,
                flashes: _flashes,
                flash: _flash,
              ),
            ),
          ),
        ),
      );
    },
  );
}
