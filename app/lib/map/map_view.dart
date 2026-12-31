import 'dart:async';
import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../settings.dart';
import 'camera.dart';
import 'map_painter.dart';
import 'terrain_art.dart';
import 'traces.dart';
import 'water.dart';

/// What a finger is doing to the rally area that is being marked, or that it
/// draws a frame around units.
enum _Pull { size, place, frame }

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
  late final _march = AnimationController(vsync: this, value: 1);
  final Map<int, List<int>> _moves = {};
  final _terrain = TerrainArt();
  Offset _from = Offset.zero, _to = Offset.zero;
  final Set<int> _flashes = {};
  final Set<int> _nukes = {};
  late final StreamSubscription<List<GameEvent>> _events;
  double _lastScale = 1;

  /// Drives the water, in seconds.
  final _time = ValueNotifier(0.0);
  Timer? _waves;
  bool _saving = false;
  final _untouched = Stopwatch()..start();

  /// Slow movement does not need more pictures than this.
  static const _wave = Duration(milliseconds: 125);

  /// Nobody looks at the map any more, so the battery is spared.
  static const _calmAfter = Duration(minutes: 1);

  /// Where the finger came down, before it is clear what it wants.
  Offset _down = Offset.zero;
  _Pull? _pull;

  /// From the finger to the middle of the area, in fields.
  Offset _grip = Offset.zero;
  int _focusRequest = 0;
  GameEvent? _struck;

  MapCamera get _camera => widget.camera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    settings.addListener(_moveWater);
    unawaited(_askPower());
    widget.controller
      ..onFocus = _focus
      ..onStrike = _strike
      ..onMarch = _startMarch;
    _events = widget.controller.session.events.listen((events) {
      _showMoves(events);
      _showFights(events);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _moveWater();
  }

  Future<void> _askPower() async {
    final saving = await isSavingPower();
    if (!mounted) return;
    _saving = saving;
    _moveWater();
  }

  /// Starts or stops the water, whatever is right now.
  void _moveWater() {
    final state = WidgetsBinding.instance.lifecycleState;
    final moves =
        settings[Setting.liveMap] &&
        !_saving &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (state == null || state == AppLifecycleState.resumed);
    if (!moves) {
      _waves?.cancel();
      _waves = null;
      return;
    }
    _waves ??= Timer.periodic(_wave, (_) {
      if (_untouched.elapsed > _calmAfter) {
        _waves?.cancel();
        _waves = null;
      } else if (_camera.tile >= WaterPainter.minTile) {
        _time.value += _wave.inMilliseconds / 1000;
      }
    });
  }

  @override
  void dispose() {
    settings.removeListener(_moveWater);
    _waves?.cancel();
    _time.dispose();
    widget.controller
      ..onFocus = null
      ..onStrike = null
      ..onMarch = null;
    _events.cancel();
    _flash.dispose();
    _travel.dispose();
    _move.dispose();
    _march.dispose();
    _terrain.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The system may drop images on the graphics card in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(_terrain.dispose);
      unawaited(_askPower());
    }
    _moveWater();
  }

  void _startMarch(Duration time) => _march
    ..duration = time
    ..forward(from: 0);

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
    // Several units that were sent off together also move together.
    if (_move.value > 0) _moves.clear();
    _moves.addAll(paths);
    final steps = _moves.values.map((p) => p.length - 1).reduce(math.max);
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

  /// Which part of the rally area being marked is at [screen]: its border
  /// changes the size, everything inside moves it.
  _Pull? _pullAt(Offset screen) {
    final area = widget.controller.areaDraft;
    if (area == null) return null;
    final off = _camera.toMap(screen) - _camera.centerOf(area.center);
    final far = math.max(off.dx.abs(), off.dy.abs()) * _camera.tile;
    final border = (area.radius + 0.5) * _camera.tile;
    // A finger is about this wide, but the middle must stay free.
    if (far > border + 28) return null;
    return far > border - math.min(18, border * 0.35)
        ? _Pull.size
        : _Pull.place;
  }

  /// The field at [screen], or the closest one if the finger left the map.
  int _fieldAt(Offset screen) {
    final grid = _camera.grid, at = _camera.toMap(screen);
    return grid.at(
      at.dx.floor().clamp(0, grid.width - 1),
      at.dy.floor().clamp(0, grid.height - 1),
    );
  }

  void _frameTo(Offset screen) =>
      widget.controller.drawFrame(_fieldAt(_down), _fieldAt(screen));

  /// Lets the border of the area follow the finger.
  void _resizeTo(Offset screen) {
    final area = widget.controller.areaDraft;
    if (area == null) return;
    final off = _camera.toMap(screen) - _camera.centerOf(area.center);
    final far = math.max(off.dx.abs(), off.dy.abs());
    widget.controller.adjustArea(radius: (far - 0.5).round());
  }

  void _placeAt(Offset screen) {
    final grid = _camera.grid;
    final to = _camera.toMap(screen) + _grip;
    widget.controller.adjustArea(
      center: grid.at(
        to.dx.floor().clamp(0, grid.width - 1),
        to.dy.floor().clamp(0, grid.height - 1),
      ),
    );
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
          if (!mounted) return;
          _camera.resized();
          // While something is planned, a second tap has to hit the same field.
          if (widget.controller.preview == null && !_travel.isAnimating) {
            _camera.settle();
          }
        });
      }
      return Listener(
        onPointerDown: (e) {
          _down = e.localPosition;
          _untouched.reset();
          _moveWater();
        },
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
          onScaleStart: (d) {
            _travel.stop();
            _lastScale = 1;
            _pull = d.pointerCount != 1
                ? null
                : widget.controller.mode == TapMode.pick
                ? _Pull.frame
                : _pullAt(_down);
            if (widget.controller.areaDraft case final area?) {
              _grip = _camera.centerOf(area.center) - _camera.toMap(_down);
            }
          },
          onScaleUpdate: (d) {
            if (d.pointerCount > 1) {
              // Two fingers move the map also while units are chosen.
              widget.controller.closeFrame(take: false);
              _pull = null;
            }
            switch (_pull) {
              case _Pull.size:
                return _resizeTo(d.localFocalPoint);
              case _Pull.place:
                return _placeAt(d.localFocalPoint);
              case _Pull.frame:
                return _frameTo(d.localFocalPoint);
              case null:
            }
            _camera.pan(d.focalPointDelta);
            if (d.scale != _lastScale) {
              _camera.zoom(d.scale / _lastScale, d.localFocalPoint);
              _lastScale = d.scale;
            }
          },
          onScaleEnd: (_) => widget.controller.closeFrame(),
          onSecondaryTapUp: (d) =>
              widget.controller.command(_camera.posAt(d.localPosition)),
          onTapUp: (d) {
            final pos = _camera.posAt(d.localPosition);
            if (pos == null) return;
            // On small fields, a finger easily hits the wrong one.
            final precise =
                d.kind == PointerDeviceKind.mouse || _camera.tile >= 32;
            widget.controller.tap(pos, precise: precise);
          },
          onLongPressStart: (d) {
            final area = widget.controller.areaDraft;
            _pull = _pullAt(d.localPosition);
            if (area != null && _pull != null) {
              _grip =
                  _camera.centerOf(area.center) -
                  _camera.toMap(d.localPosition);
              return;
            }
            final pos = _camera.posAt(d.localPosition);
            if (pos == null) return;
            // From a unit, a frame can be drawn around others.
            final frames =
                widget.controller.mode == TapMode.normal &&
                widget.controller.canPickAt(pos);
            widget.controller.hold(pos);
            _down = d.localPosition;
            _pull = frames ? _Pull.frame : _Pull.size;
          },
          // Without letting go, the size can be pulled right away.
          onLongPressMoveUpdate: (d) {
            switch (_pull) {
              case _Pull.place:
                _placeAt(d.localPosition);
              case _Pull.frame:
                final from = _fieldAt(_down);
                if (widget.controller.mode != TapMode.pick) {
                  if (_fieldAt(d.localPosition) == from) return;
                  widget.controller.pickUnits();
                }
                _frameTo(d.localPosition);
              case _:
                _resizeTo(d.localPosition);
            }
          },
          onLongPressEnd: (_) {
            widget.controller.closeFrame();
            // The panel may have come up over it.
            if (widget.controller.areaDraft case final area?) {
              _focus(area.center);
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Each on its own, so that water and smoke do not have all the rest
              // drawn again.
              RepaintBoundary(
                child: CustomPaint(
                  painter: GroundPainter(
                    controller: widget.controller,
                    camera: _camera,
                    terrain: _terrain,
                    pixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: WaterPainter(
                    controller: widget.controller,
                    camera: _camera,
                    time: _time,
                  ),
                ),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: TracesPainter(
                    controller: widget.controller,
                    camera: _camera,
                    time: _time,
                    cities: false,
                  ),
                ),
              ),
              RepaintBoundary(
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
                    march: _march,
                  ),
                ),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: TracesPainter(
                    controller: widget.controller,
                    camera: _camera,
                    time: _time,
                    cities: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
