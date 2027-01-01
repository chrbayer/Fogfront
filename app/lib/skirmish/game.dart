import 'dart:async';
import 'dart:convert';

import 'package:empire_skirmish/empire_skirmish.dart';
import 'package:flutter/widgets.dart';

import '../session/save_store.dart';
import '../sound/sounds.dart';

enum SkirmishFoe { easy, hard, human }

/// A short word over a field, such as the strength that was lost.
typedef Flash = ({int pos, String text});

/// A skirmish on screen: what is chosen, and what is just happening.
class SkirmishGame extends ChangeNotifier {
  SkirmishGame(this.battle, this.foe, this._store, {this.quick = false}) {
    viewer = battle.player;
    if (foe != SkirmishFoe.human) viewer = 0;
    _sync();
  }

  static SkirmishGame? fromText(String text, SaveStore store) {
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      return SkirmishGame(
        Battle.fromJson(j['battle'] as Map<String, dynamic>),
        SkirmishFoe.values.byName(j['foe'] as String),
        store,
      );
    } on Object {
      return null;
    }
  }

  final Battle battle;
  final SkirmishFoe foe;
  final SaveStore _store;

  /// Without pauses, for tests.
  final bool quick;

  /// Whose eyes the map is seen with.
  late int viewer;

  /// Whether the device is being handed over.
  bool isCovered = false;
  bool isBusy = false;
  bool _gone = false;

  /// As they are drawn, which is a little behind while something happens.
  List<Troop> shown = const [];
  Set<int> visible = const {};
  final Map<int, Offset> places = {};
  Flash? flash;

  Troop? selected;
  Map<int, int> reach = const {};
  int? to, target, barracks;
  bool isUnloading = false;

  /// Somebody of the other side that is looked at.
  Troop? watched;

  bool get isMyTurn =>
      battle.winner == null && !isBusy && !isCovered && battle.player == viewer;

  Iterable<Troop> get ready =>
      battle.of(viewer).where((t) => !t.done && t.host == null);

  /// Where the chosen troop is, or would be.
  int? get place => to ?? selected?.pos;

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }

  void _sync() {
    visible = battle.visibleTo(viewer);
    shown = [
      for (final t in battle.troops.values)
        if (t.host == null && battle.notices(viewer, t, visible)) t.copy(),
    ];
  }

  void _tell() {
    if (!_gone) notifyListeners();
  }

  // -------------------------------------------------------------- Choosing

  void clear() {
    selected = watched = null;
    to = target = barracks = null;
    reach = const {};
    isUnloading = false;
    _tell();
  }

  void select(Troop t) {
    clear();
    selected = t;
    reach = battle.reachOf(t);
    _tell();
  }

  void selectNext() {
    final all = ready.toList();
    if (all.isEmpty) return;
    final i = all.indexWhere((t) => t.id == selected?.id);
    select(all[(i + 1) % all.length]);
  }

  /// Whom the chosen troop could attack from anywhere it can get to.
  late final Map<int, int> _none = const {};
  Map<int, int> get targets {
    final t = selected;
    if (t == null || isUnloading) return _none;
    if (to != null) {
      return {for (final f in battle.targetsOf(t, to!)) f.pos: to!};
    }
    final best = <int, int>{};
    for (final pos in reach.keys) {
      if (pos != t.pos && !battle.canStopAt(t, pos)) continue;
      for (final f in battle.targetsOf(t, pos)) {
        final known = best[f.pos];
        // From where it is best covered, without walking for nothing.
        if (known == null ||
            battle.fields[pos].cover > battle.fields[known].cover) {
          best[f.pos] = pos;
        }
      }
    }
    return best;
  }

  void tap(int pos) {
    if (!isMyTurn) return;
    final t = selected;
    if (t != null) {
      if (isUnloading) {
        if (battle.canUnload(t, place!, pos)) {
          unawaited(send(Move(t.id, place!, Unload(pos))));
        } else {
          isUnloading = false;
          _tell();
        }
        return;
      }
      if (targets[pos] case final from?) {
        to = from;
        target = pos;
        return _tell();
      }
      if (pos != place &&
          reach.containsKey(pos) &&
          (battle.canStopAt(t, pos) || battle.canJoinAt(t, pos))) {
        to = pos;
        target = null;
        return _tell();
      }
    }
    clear();
    final there = shown.where((s) => s.pos == pos).firstOrNull;
    if (there != null) {
      final real = battle.troops[there.id]!;
      if (real.owner == viewer && !real.done) {
        sounds.play(Sound.tap);
        return select(real);
      }
      watched = real;
      if (real.owner != viewer) reach = battle.reachOf(real);
    } else if (battle.fields[pos] == Field.barracks &&
        battle.owners[pos] == viewer) {
      barracks = pos;
    }
    _tell();
  }

  void letOff() {
    isUnloading = true;
    target = null;
    _tell();
  }

  void act(Deed deed) => unawaited(send(Move(selected!.id, place!, deed)));

  // ------------------------------------------------------------- Happening

  /// Set by the screen, to follow what happens out of sight.
  void Function(int pos)? onFocus;
  void Function()? onAmbush;

  Future<void> _wait(int ms) =>
      quick ? Future.value() : Future<void>.delayed(Duration(milliseconds: ms));

  Future<void> send(Command command) async {
    final mover = command is Move ? battle.troops[command.troop]?.copy() : null;
    final foeThere = switch (command) {
      Move(deed: Attack(:final target)) => battle.at(target)?.copy(),
      _ => null,
    };
    final before = battle.visibleTo(viewer);
    final report = battle.apply(command);
    if (report == null) return;
    clear();
    isBusy = true;
    _tell();
    if (mover != null) await _show(mover, foeThere, before, report);
    if (_gone) return;
    places.clear();
    flash = null;
    _sync();
    isBusy = false;
    if (command is EndTurn) _startTurn();
    if (command is Buy) sounds.play(Sound.built);
    _tell();
    await _keep();
    if (battle.winner case final w?) {
      sounds.play(
        foe == SkirmishFoe.human || w == viewer ? Sound.victory : Sound.defeat,
      );
    } else if (command is EndTurn && foe != SkirmishFoe.human) {
      await playFoe();
    }
  }

  Future<void> _keep() => _store.keepSkirmish(
    battle.winner != null
        ? null
        : jsonEncode({'battle': battle.toJson(), 'foe': foe.name}),
  );

  void _startTurn() {
    if (foe == SkirmishFoe.human) {
      isCovered = true;
      viewer = battle.player;
      _sync();
    } else if (battle.player == viewer) {
      sounds.play(Sound.turn);
    }
  }

  void uncover() {
    isCovered = false;
    _tell();
  }

  /// Lets the computer play until its turn is over.
  Future<void> playFoe() async {
    final captain = Captain(
      battle,
      isStrong: foe == SkirmishFoe.hard,
      seed: battle.turn * 31 + battle.nextId,
    );
    while (!_gone && battle.winner == null && battle.player != viewer) {
      // Lets the screen draw in between.
      await _wait(20);
      if (_gone) return;
      await send(captain.next());
    }
  }

  bool get isFoesTurn =>
      foe != SkirmishFoe.human &&
      battle.winner == null &&
      battle.player != viewer;

  Future<void> _show(
    Troop mover,
    Troop? foeThere,
    Set<int> before,
    Report report,
  ) async {
    final seen = before.union(battle.visibleTo(viewer));
    final mine = mover.owner == viewer;
    bool isSeen(int pos) => mine || seen.contains(pos);
    final way = report.way;
    if (way.any(isSeen) || (foeThere != null && foeThere.owner == viewer)) {
      if (!shown.any((t) => t.id == mover.id)) shown = [...shown, mover];
      onFocus?.call(way.last);
      if (way.length > 1) {
        sounds.play(mover.type.isOnFoot ? Sound.march : Sound.drive);
      }
      for (var i = 1; i < way.length && !quick; i++) {
        final a = _at(way[i - 1]), b = _at(way[i]);
        for (var s = 1; s <= 5; s++) {
          places[mover.id] = Offset.lerp(a, b, s / 5)!;
          _tell();
          await _wait(18);
          if (_gone) return;
        }
      }
      places[mover.id] = _at(way.last);
    }
    if (report.isAmbush && mine) onAmbush?.call();
    final target = report.target;
    if (target != null &&
        foeThere != null &&
        (isSeen(target) || mine || foeThere.owner == viewer)) {
      sounds.play(mover.type.isOnFoot ? Sound.guns : Sound.cannon);
      await _hit(foeThere, report.dealt, report.targetLost);
      if (report.suffered > 0) {
        await _hit(mover..pos = way.last, report.suffered, report.attackerLost);
      }
    }
    if (report.taken case final pos? when seen.contains(pos)) {
      sounds.play(Sound.capture);
    }
  }

  Offset _at(int pos) =>
      Offset(battle.grid.x(pos).toDouble(), battle.grid.y(pos).toDouble());

  Future<void> _hit(Troop t, int damage, bool isLost) async {
    final was = t.strength;
    t.health -= damage;
    flash = (pos: t.pos, text: '-${isLost ? was : was - t.strength}');
    shown = [
      for (final s in shown)
        if (s.id != t.id) s else if (!isLost) t,
    ];
    if (isLost) sounds.play(Sound.explosion);
    _tell();
    await _wait(480);
    flash = null;
  }
}
