import 'package:empire_app/game_controller.dart';
import 'package:empire_app/l10n/app_localizations.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/texts.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// A plain map, on which the own city is in the west.
GameState _plain({int seed = 1}) {
  final base = newGame(
    const GameConfig(seed: 1, width: 20, height: 20, rules: RuleSet.fullExpert),
  );
  final grid = Grid(20, 20);
  final sea = {for (var y = 0; y < 20; y++) grid.at(8, y)};
  final s = GameState(
    rules: RuleSet.fullExpert,
    grid: grid,
    terrain: [
      for (var i = 0; i < 400; i++)
        sea.contains(i) ? Terrain.sea : Terrain.land,
    ],
    ground: List.filled(400, Ground.clear),
    cities: {
      for (final (pos, owner) in [(grid.at(2, 5), 0), (grid.at(17, 5), 1)])
        pos: City(pos: pos, owner: owner, production: UnitType.army),
    },
    units: {},
    players: [
      for (final p in base.players)
        p.clone()
          ..explored.fillRange(0, 400, 1)
          ..knownCities.clear()
          ..sightings.clear(),
    ],
    rng: Rng(seed),
  );
  return s;
}

Unit _add(GameState s, int id, UnitType type, int x, int y, {int owner = 0}) =>
    s.units[id] = Unit(
      id: id,
      owner: owner,
      type: type,
      pos: s.grid.at(x, y),
      hp: s.rules[type].hp,
      movesLeft: s.rules[type].speed,
      fuel: s.rules[type].fuel,
    );

Future<GameController> _start(WidgetTester tester, GameState state) async {
  updateKnowledge(state);
  final store = SaveStore(MemoryStorage());
  await store.save(
    LocalSession.start(id: 'x', names: const ['Anna', 'Ben'], state: state),
  );
  await tester.pumpWidget(
    EmpireApp(
      store: store,
      online: OnlineStore(MemoryStorage()),
      locale: const Locale('de'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Anna, Ben'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Anna, Ben'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Anna, Ben'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Zug beginnen'));
  await tester.pumpAndSettle();
  return tester.widget<MapView>(find.byType(MapView)).controller;
}

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

void main() {
  for (final (size, scale) in [
    (const Size(400, 860), 1.0),
    (const Size(320, 568), 1.3),
    (const Size(740, 360), 1.0),
  ]) {
    testWidgets('firing and digging in at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final s = _plain();
      _add(s, 1000, UnitType.lightArtillery, 4, 5);
      _add(s, 1004, UnitType.army, 5, 4);
      _add(s, 1008, UnitType.heavyArtillery, 2, 5);
      _add(s, 1012, UnitType.cruiser, 8, 8);
      _add(s, 1001, UnitType.army, 6, 5, owner: 1);
      final c = await _start(tester, s);
      final foe = s.grid.at(6, 5);
      expect(c.waiting.map((u) => u.id), contains(1008));

      // The army digs in and stays there, also without being asked again.
      c.select(1004);
      await tester.pumpAndSettle();
      expect(find.textContaining('bereit · unerfahren'), findsOneWidget);
      expect(find.text('Feuern'), findsNothing);
      await _press(tester, 'Eingraben');
      expect(c.view.units[1004]!.isDugIn, isTrue);
      c.select(1004);
      await tester.pumpAndSettle();
      expect(find.textContaining('Eingegraben'), findsOneWidget);
      expect(find.text('Graben verlassen'), findsOneWidget);
      expect(find.text('Eingraben'), findsNothing);
      await c.tap(s.grid.at(5, 3));
      await tester.pumpAndSettle();
      expect(find.textContaining('Graben zuerst verlassen'), findsOneWidget);
      expect(c.view.units[1004]!.isDugIn, isTrue);

      // Fields out of range are ignored, those in range end the turn.
      c.select(1000);
      await tester.pumpAndSettle();
      await _press(tester, 'Feuern');
      expect(c.mode, TapMode.fire);
      expect(find.textContaining('markiertes Feld'), findsOneWidget);
      await c.tap(s.grid.at(12, 5));
      expect(c.mode, TapMode.fire);
      // Nobody is known to be there, so it has to be confirmed.
      await c.tap(s.grid.at(4, 7));
      await tester.pumpAndSettle();
      expect(find.textContaining('kein Ziel bekannt'), findsOneWidget);
      expect(c.view.units[1000]!.fired, isFalse);
      await _press(tester, 'Los');
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.mode, TapMode.normal);
      expect(c.view.units[1000]!.fired, isTrue);
      expect(c.view.contacts, contains(foe));

      // The heavy gun is pulled out of the city, and no further.
      c.select(1008);
      await c.tap(s.grid.at(10, 5));
      await tester.pumpAndSettle();
      expect(find.textContaining('Dorthin kann'), findsOneWidget);
      await c.tap(s.grid.at(3, 5));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.units[1008]!.pos, s.grid.at(3, 5));
      expect(c.view.canFire(c.view.units[1008]!), isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }

  testWidgets('a tap on an enemy in range fires a gun at once', (tester) async {
    final s = _plain();
    _add(s, 1000, UnitType.lightArtillery, 4, 5);
    _add(s, 1004, UnitType.army, 5, 5);
    _add(s, 1001, UnitType.army, 6, 5, owner: 1);
    final c = await _start(tester, s);
    c.select(1000);
    await c.tap(s.grid.at(6, 5));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(c.view.units[1000]!.fired, isTrue);
    expect(c.view.units[1000]!.pos, s.grid.at(4, 5));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  for (final size in [const Size(400, 860), const Size(320, 568)]) {
    testWidgets('trucks, air bases and submarines at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final s = _plain();
      _add(s, 1000, UnitType.truck, 4, 5);
      _add(s, 1004, UnitType.heavyArtillery, 4, 5).host = 1000;
      _add(s, 1008, UnitType.airbase, 4, 9);
      _add(s, 1012, UnitType.airTransport, 4, 9).host = 1008;
      _add(s, 1016, UnitType.army, 4, 9).host = 1008;
      _add(s, 1020, UnitType.surfacedSub, 8, 8);
      _add(s, 1024, UnitType.helicopter, 5, 12).fuel = 1;
      _add(s, 1028, UnitType.fighter, 5, 14).fuel = 1;
      _add(s, 1032, UnitType.truck, 2, 5);
      _add(s, 1036, UnitType.army, 2, 5);
      _add(s, 1040, UnitType.tank, 2, 5);
      final c = await _start(tester, s);
      Unit unit(int id) => c.view.units[id]!;

      // The gun gets off onto the field that is tapped.
      c.select(1000);
      await tester.pumpAndSettle();
      expect(find.textContaining('Ladung 2/2'), findsOneWidget);
      await _press(tester, 'Ausladen');
      c.select(1004);
      await c.tap(s.grid.at(5, 5));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(unit(1004).host, isNull);
      expect(unit(1004).pos, s.grid.at(5, 5));

      // Within an air base, everybody can get on and off.
      c.select(1012);
      await tester.pumpAndSettle();
      await _press(tester, 'Beladen');
      expect(unit(1016).host, 1012);
      c.select(1012);
      await tester.pumpAndSettle();
      await _press(tester, 'Ausladen');
      expect(unit(1016).host, 1008);
      c.select(1016);
      await tester.pumpAndSettle();
      await _press(tester, 'An Bord');
      expect(unit(1016).host, 1012);

      // Diving takes the whole turn, and the sea is not deep here.
      c.select(1020);
      await tester.pumpAndSettle();
      expect(find.text('Auftauchen'), findsNothing);
      await _press(tester, 'Tauchen');
      expect(unit(1020).type, UnitType.submarine);
      c.select(1020);
      await tester.pumpAndSettle();
      expect(find.text('Auftauchen'), findsNothing);
      expect(find.text('Tief tauchen'), findsNothing);

      // A helicopter on open ground does not crash, the fighter does.
      expect(c.warnings.fighters, 1);

      // Only one of them fits, and that is what the panel announces.
      c.select(1032);
      expect(c.boardingOnDeparture(unit(1032)), 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }

  test('the report tells who was hit, and no more than is known', () {
    final l = lookupAppLocalizations(const Locale('de'));
    String? tell(int viewer, {UnitType? target, int damage = 0, int hp = 1}) =>
        l.describe(
          Shelled(
            pos: 3,
            shooterOwner: 0,
            shooter: UnitType.cruiser,
            targetOwner: target == null ? null : 1,
            target: target,
            damage: damage,
            hpLeft: hp,
          ),
          viewer,
          const ['Anna', 'Ben', 'Cleo'],
          RuleSet.fullExpert,
        );
    expect(tell(0), 'Kreuzer: niemand getroffen');
    expect(tell(2), 'Anna feuert aus der Ferne');
    expect(
      tell(0, target: UnitType.army, damage: 1, hp: 0),
      'Beschossen: Kreuzer zerstört Armee (Ben)',
    );
    expect(
      tell(1, target: UnitType.battleship, damage: 1, hp: 11),
      'Beschuss durch Kreuzer (Anna): Schlachtschiff hat noch 11 von 12 '
      'Trefferpunkten',
    );
    expect(
      tell(1, target: UnitType.army, damage: 1, hp: 0),
      'Einheit verloren: Armee durch Kreuzer (Anna)',
    );
  });

  for (final (size, scale) in [
    (const Size(400, 860), 1.0),
    (const Size(320, 568), 1.3),
    (const Size(740, 360), 1.0),
  ]) {
    testWidgets('building at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final s = _plain();
      _add(s, 1000, UnitType.engineer, 4, 5);
      _add(s, 1004, UnitType.engineer, 5, 8);
      _add(s, 1008, UnitType.tank, 6, 11);
      _add(s, 1012, UnitType.army, 7, 14);
      s.roads.add(s.grid.at(7, 14));
      final c = await _start(tester, s);

      c.select(1000);
      await tester.pumpAndSettle();
      await _press(tester, 'Bauen');
      expect(find.text('Mine räumen'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Fort'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await _press(tester, 'Fort');
      expect(
        c.view.units[1000]!.order,
        isA<Construct>().having((o) => o.work, 'work', Work.fort),
      );
      c.select(1000);
      await tester.pumpAndSettle();
      expect(find.textContaining('Baut: Fort · noch 12 Züge'), findsOneWidget);

      c.select(1004);
      await tester.pumpAndSettle();
      await _press(tester, 'Bauen');
      await tester.scrollUntilVisible(
        find.text('Straße bis …'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await _press(tester, 'Straße bis …');
      expect(c.mode, TapMode.road);
      expect(find.textContaining('Tippe auf das Feld'), findsOneWidget);
      await c.tap(s.grid.at(5, 10));
      await tester.pumpAndSettle();
      expect(find.text('Straße über 2 Felder'), findsOneWidget);
      await _press(tester, 'Los');
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.units[1004]!.order, isA<RoadTo>());
      expect(c.planOf(c.view.units[1004]!)!.path, hasLength(2));

      c.select(1008);
      await tester.pumpAndSettle();
      expect(find.text('Straße zerstören'), findsNothing);
      await _press(tester, 'Zu Fuß weiter');
      await tester.tap(find.widgetWithText(FilledButton, 'Zu Fuß weiter'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.units[1008]!.type, UnitType.army);

      c.select(1012);
      await tester.pumpAndSettle();
      expect(find.text('Bauen'), findsNothing);
      await _press(tester, 'Straße zerstören');
      await tester.tap(find.widgetWithText(FilledButton, 'Straße zerstören'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.roads, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  test('mines and finished work in the report', () {
    final l = lookupAppLocalizations(const Locale('de'));
    const names = ['Anna', 'Ben'];
    String? tell(GameEvent e, int by) =>
        l.describe(e, by, names, RuleSet.fullExpert);
    const mine = MineStruck(pos: 4, owner: 0, type: UnitType.tank, hpLeft: 0);
    expect(tell(mine, 0), 'Panzer auf eine Mine gelaufen und zerstört');
    expect(tell(mine, 1), 'Panzer von Anna auf eine Mine gelaufen');
    expect(tell(const WorkDone(1, Work.road, 3), 0), 'Straße fertig');
    for (final work in Work.values) {
      expect(l.orderName(Construct(work)), isNotEmpty);
    }
  });
}
