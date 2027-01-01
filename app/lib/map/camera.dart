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

  /// Height of what lies over the upper edge of the map; set by the screen.
  double Function()? coveredTop;

  /// Room taken in the lower right corner of the map; set by the screen.
  Size Function()? coveredCorner;

  /// Whether the corner is taken on the left instead, as the map ends on the
  /// right: nothing could bring the last fields out from under it.
  bool cornerIsLeft([Offset? center]) {
    if (center == null && _heldCorner != null) return _heldCorner!;
    final half = Offset(_size.width, _size.height) / 2 / _tile;
    final c = center ?? _center;
    return c.dx - half.dx > 0.01 &&
        c.dx + half.dx > grid.width - 0.01 - _size.width * 0.4 / _tile &&
        c.dy + half.dy > grid.height - 0.01 - _size.height * 0.35 / _tile;
  }

  /// Keeps the side while a finger is on what takes the corner.
  void holdCorner(bool on) {
    _heldCorner = on ? cornerIsLeft() : null;
    notifyListeners();
  }

  bool? _heldCorner;

  Size get size => _size;

  /// The part of the map on screen in fields, possibly beyond its edges.
  Rect get visible => Rect.fromCenter(
    center: _center,
    width: _size.width / _tile,
    height: _size.height / _tile,
  );

  /// How much of the map on screen is of which kind, together 1.
  Map<T, double> shares<T>(T Function(int pos) kindOf) {
    final v = visible;
    final counts = <T, int>{};
    var all = 0;
    for (
      var y = math.max(0, v.top.floor());
      y < math.min(grid.height, v.bottom.ceil());
      y++
    ) {
      for (
        var x = math.max(0, v.left.floor());
        x < math.min(grid.width, v.right.ceil());
        x++
      ) {
        counts.update(kindOf(grid.at(x, y)), (n) => n + 1, ifAbsent: () => 1);
        all++;
      }
    }
    return {for (final e in counts.entries) e.key: e.value / all};
  }

  bool get showsAll {
    final v = visible;
    return v.left <= 0 &&
        v.top <= 0 &&
        v.right >= grid.width &&
        v.bottom >= grid.height;
  }

  Offset get center => _center;
  double get tile => _tile;

  /// Where to look so that [pos] is in the middle of what is not covered.
  Offset focusOf(int pos) {
    final top = coveredTop?.call() ?? 0;
    // As long as the middle is free, it stays the middle.
    final hidden = top + _tile > _size.height / 2;
    return within(centerOf(pos) - Offset(0, hidden ? top / 2 / _tile : 0));
  }

  /// The closest centre to [center] with which the map fills the screen. What
  /// is smaller than the screen stands in the middle of it.
  Offset within(Offset center) => _within(center, coveredTop?.call() ?? 0);

  Offset _within(Offset center, double covered) {
    double along(double c, double fields, double screen, double covered) {
      final spare = (screen - fields * _tile) / 2;
      final (low, high) = spare >= 0
          ? (fields / 2, fields / 2)
          : (screen / 2 / _tile, fields - screen / 2 / _tile);
      // What lies over the upper edge must not hide the first rows for good.
      final above = math.max(0.0, covered - math.max(0.0, spare)) / _tile;
      return c.clamp(low - above, high);
    }

    return Offset(
      along(center.dx, grid.width.toDouble(), _size.width, 0),
      along(center.dy, grid.height.toDouble(), _size.height, covered),
    );
  }

  /// Fills the screen again after its size has changed.
  void settle() {
    if (within(_center) != _center) moveTo(_center);
  }

  /// Small enough to see the whole map, but never tiny.
  double get _minTile => _size.isEmpty
      ? 8
      : math
            .min(_size.width / grid.width, _size.height / grid.height)
            .clamp(8, 44)
            .toDouble();

  /// Called during layout, so it must not notify. Returns whether [resized]
  /// has to follow.
  bool resize(Size size) {
    if (size == _size) return false;
    // The panel below grows and shrinks. The fields must stay where they are,
    // or a second tap would miss.
    if (!_size.isEmpty && size.width == _size.width) {
      _center += Offset(0, (size.height - _size.height) / 2 / _tile);
    }
    final first = _size.isEmpty;
    _size = size;
    _tile = _tile.clamp(_minTile, maxTile);
    // Nothing can lie over it yet.
    if (first) _center = _within(_center, 0);
    return true;
  }

  void resized() => notifyListeners();

  Offset toScreen(double x, double y) =>
      Offset(x - _center.dx, y - _center.dy) * _tile +
      _size.center(Offset.zero);

  /// The reverse of [toScreen].
  Offset toMap(Offset screen) =>
      (screen - _size.center(Offset.zero)) / _tile + _center;

  /// The field at a screen position, or null outside of the map.
  int? posAt(Offset screen) {
    final p = toMap(screen);
    final x = p.dx.floor(), y = p.dy.floor();
    if (x < 0 || y < 0 || x >= grid.width || y >= grid.height) return null;
    return grid.at(x, y);
  }

  Offset centerOf(int pos) => Offset(grid.x(pos) + 0.5, grid.y(pos) + 0.5);

  void moveTo(Offset center) {
    _center = within(center);
    notifyListeners();
  }

  void pan(Offset delta) => moveTo(_center - delta / _tile);

  /// Zooms so that the field under [focal] stays there.
  void zoom(double factor, Offset focal) {
    final before = toMap(focal);
    _tile = (_tile * factor).clamp(_minTile, maxTile);
    moveTo(_center + before - toMap(focal));
  }

  /// As small as possible without any emptiness beside the map, unless the
  /// fields would become larger than usual.
  void fill() {
    _tile = math
        .max(_size.width / grid.width, _size.height / grid.height)
        .clamp(_minTile, 44);
    moveTo(_center);
  }

  /// Whether a field is comfortably visible without moving the map, or would
  /// be with the map at [center].
  bool shows(int pos, {Offset? center}) {
    final s =
        (centerOf(pos) - (center ?? _center)) * _tile +
        _size.center(Offset.zero);
    final margin = math.min(_tile * 1.5, _size.shortestSide / 4);
    final covered = coveredTop?.call() ?? 0;
    // Where the map ends, there is nothing more to see beyond the field.
    final half = Offset(_size.width, _size.height) / 2 / _tile;
    final c = center ?? _center;
    double edge(bool ends) => ends ? _tile * 0.4 : margin;
    final top = math.max(edge(c.dy - half.dy <= 0.01), covered + _tile * 0.4);
    final corner = coveredCorner?.call() ?? Size.zero;
    if (!corner.isEmpty &&
        (cornerIsLeft(center)
            ? s.dx < corner.width + _tile / 2
            : s.dx > _size.width - corner.width - _tile / 2) &&
        s.dy > _size.height - corner.height - _tile / 2) {
      return false;
    }
    return Rect.fromLTRB(
      edge(c.dx - half.dx <= 0.01),
      top,
      _size.width - edge(c.dx + half.dx >= grid.width - 0.01),
      _size.height - edge(c.dy + half.dy >= grid.height - 0.01),
    ).contains(s);
  }
}
