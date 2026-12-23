import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:flutter/widgets.dart';

/// Which part of the map is on screen. The centre is measured in fields.
class MapCamera extends ChangeNotifier {
  MapCamera(this.grid) : _center = Offset(grid.width / 2, grid.height / 2);

  static const maxTile = 96.0;

  final Grid grid;
  Offset _center;
  double _tile = 44;
  Size _size = Size.zero;

  Offset get center => _center;
  double get tile => _tile;

  /// Small enough to see the whole map, but never tiny.
  double get _minTile => _size.isEmpty
      ? 8
      : math
            .min(_size.width / grid.width, _size.height / grid.height)
            .clamp(8, 44)
            .toDouble();

  /// Called during layout, so it must not notify.
  void resize(Size size) {
    _size = size;
    _tile = _tile.clamp(_minTile, maxTile);
  }

  Offset toScreen(double x, double y) =>
      Offset(x - _center.dx, y - _center.dy) * _tile +
      _size.center(Offset.zero);

  Offset _toMap(Offset screen) =>
      (screen - _size.center(Offset.zero)) / _tile + _center;

  /// The field at a screen position, or null outside of the map.
  int? posAt(Offset screen) {
    final p = _toMap(screen);
    final x = p.dx.floor(), y = p.dy.floor();
    if (x < 0 || y < 0 || x >= grid.width || y >= grid.height) return null;
    return grid.at(x, y);
  }

  Offset centerOf(int pos) => Offset(grid.x(pos) + 0.5, grid.y(pos) + 0.5);

  void moveTo(Offset center) {
    _center = Offset(
      center.dx.clamp(0, grid.width.toDouble()),
      center.dy.clamp(0, grid.height.toDouble()),
    );
    notifyListeners();
  }

  void pan(Offset delta) => moveTo(_center - delta / _tile);

  /// Zooms so that the field under [focal] stays there.
  void zoom(double factor, Offset focal) {
    final before = _toMap(focal);
    _tile = (_tile * factor).clamp(_minTile, maxTile);
    moveTo(_center + before - _toMap(focal));
  }

  /// Whether a field is comfortably visible without moving the map.
  bool shows(int pos) {
    final p = centerOf(pos);
    final s = toScreen(p.dx, p.dy);
    final margin = math.min(_tile * 1.5, _size.shortestSide / 4);
    return (Offset.zero & _size).deflate(margin).contains(s);
  }
}
