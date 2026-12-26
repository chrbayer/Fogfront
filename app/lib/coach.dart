import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

import 'game_controller.dart';
import 'session/game_session.dart';
import 'session/guide.dart';

/// Picks the hint that helps right now in a guided game.
///
/// What the player already does without help is never explained.
class Coach extends ChangeNotifier {
  Coach(this._controller, this._session, this._guide) {
    _controller.addListener(_update);
    _events = _session.events.listen(_learnFrom);
    _update();
  }

  final GameController _controller;
  final LocalSession _session;
  final Guide _guide;
  late final StreamSubscription<List<GameEvent>> _events;

  /// The hint to show, if any.
  Lesson? lesson;

  /// What the hint is about, for showing it on the map.
  int? place;

  /// The turn in which [lesson] appeared.
  int _since = 0;
  bool _failed = false;

  bool get on => _guide.on;

  /// The player has read the hint.
  void dismiss() {
    if (lesson case final l?) _guide.done.add(l);
    _session.guideChanged();
  }

  void toggle() {
    _guide.on = !_guide.on;
    _session.guideChanged();
  }

  void _learnFrom(List<GameEvent> events) {
    final view = _session.view;
    for (final e in events) {
      switch (e) {
        case UnitMoved(:final owner, :final type, :final from?)
            when owner == view.player:
          _guide.done.add(Lesson.move);
          if (type == UnitType.army && view.terrain[from] == Terrain.sea) {
            _guide.done.add(Lesson.land);
          }
        case CityAttacked(:final attackerOwner, :final city)
            when attackerOwner == view.player:
          _failed = !view.ownCities.containsKey(city);
        default:
      }
    }
    _update();
  }

  void _update() {
    Lesson? found;
    int? at;
    if (!_session.locked && _session.view.isMyTurn && !_session.isOver) {
      final turn = _session.view.turn;
      if (lesson case Lesson.endTurn || Lesson.fastForward
          when turn != _since) {
        _guide.done.add(lesson!);
      }
      _guide.done.addAll(
        Lesson.values.where((l) => !_guide.done.contains(l) && _known(l)),
      );
      if (_guide.on && _controller.mode == TapMode.normal) {
        for (final l in Lesson.values) {
          if (_guide.done.contains(l)) continue;
          final (applies, pos) = _moment(l);
          if (!applies) continue;
          found = l;
          at = pos;
          break;
        }
      }
    }
    if (found == lesson && at == place) return;
    if (found != lesson) _since = _session.view.turn;
    lesson = found;
    place = at;
    notifyListeners();
  }

  /// Whether the player has done by now what [l] is about.
  bool _known(Lesson l) {
    final view = _session.view;
    final cities = view.ownCities.values;
    final units = view.units.values;
    return switch (l) {
      Lesson.production => cities.any((c) => c.production != null),
      Lesson.endTurn => view.turn > 1,
      Lesson.journey => units.any((u) => u.order is GoTo || u.order is Explore),
      Lesson.capture => cities.length > 1,
      Lesson.captured =>
        cities.length > 1 && cities.every((c) => c.production != null),
      Lesson.ship =>
        units.any((u) => u.type == UnitType.transport) ||
            cities.any((c) => c.production == UnitType.transport),
      Lesson.sail => units.any(
        (u) =>
            u.type == UnitType.army &&
            u.host != null &&
            !view.ownCities.containsKey(u.pos),
      ),
      _ => false,
    };
  }

  /// Whether [l] helps right now, and the place it is about.
  (bool, int?) _moment(Lesson l) {
    final view = _session.view;
    final units = view.units.values;
    final selected = _controller.selected;
    int? unit(bool Function(Unit u) test) => units.where(test).firstOrNull?.pos;
    (bool, int?) at(int? pos) => (pos != null, pos);
    switch (l) {
      case Lesson.production:
        // In the middle of the map anyway.
        return (view.ownCities.isNotEmpty, null);
      case Lesson.endTurn:
        return (_controller.openIssues == 0, null);
      case Lesson.failed:
        return (_failed, null);
      case Lesson.land:
        return (
          selected != null && _controller.landable(selected).isNotEmpty,
          null,
        );
      case Lesson.fighter:
        return at(unit((u) => u.type == UnitType.fighter));
      case Lesson.enemy:
        return at(
          view.contacts.firstOrNull ??
              view.knownCities.entries
                  .where((c) => c.value != null && c.value != view.player)
                  .firstOrNull
                  ?.key,
        );
      case Lesson.damaged:
        return at(
          unit(
            (u) =>
                view.rules[u.type].domain == Domain.sea &&
                u.hp < view.rules[u.type].hp &&
                !view.ownCities.containsKey(u.pos),
          ),
        );
      case Lesson.captured:
        return at(
          view.ownCities.length < 2
              ? null
              : view.ownCities.values
                    .where((c) => c.production == null)
                    .firstOrNull
                    ?.pos,
        );
      case Lesson.capture:
        final army = units.where((u) => u.type == UnitType.army).firstOrNull;
        if (army == null) return (false, null);
        final free = [
          for (final c in view.knownCities.entries)
            if (c.value == null) c.key,
        ];
        if (free.isEmpty) return (false, null);
        int far(int pos) => view.grid.distance(army.pos, pos);
        return at(free.reduce((a, b) => far(b) < far(a) ? b : a));
      case Lesson.sail:
        return at(unit((u) => u.type == UnitType.transport));
      case Lesson.ship:
        // By then the own island has little left to offer.
        return at(
          view.ownCities.length < 3
              ? null
              : view.ownCities.keys.where(view.isCoastal).firstOrNull,
        );
      case Lesson.move:
        return (selected != null && selected.movesLeft > 0, null);
      case Lesson.journey:
        return (
          selected != null && selected.movesLeft > 0 && selected.order == null,
          null,
        );
      case Lesson.next:
        return (_controller.waiting.length > 1, null);
      case Lesson.fastForward:
        return (
          _controller.openIssues == 0 && units.any((u) => u.order != null),
          null,
        );
      case Lesson.units:
        return (units.length > 5, null);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_update);
    _events.cancel();
    super.dispose();
  }
}
