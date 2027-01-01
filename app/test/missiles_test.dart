import 'package:empire_app/game_controller.dart';
import 'package:empire_app/l10n/app_localizations_de.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/session/guide.dart';
import 'package:empire_app/sound/landscape.dart';
import 'package:empire_app/sound/music.dart';
import 'package:empire_app/sound/sounds.dart';
import 'package:empire_app/coach.dart';
import 'package:empire_app/map/camera.dart';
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
    testWidgets('a missile from launch to strike at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final heard = <Sound>[];
      sounds.output = heard.add;
      addTearDown(() => sounds.output = null);
      final s = _plain();
      _add(s, 1000, UnitType.shortNuke, 2, 5);
      _add(s, 1004, UnitType.scoutSatellite, 2, 5);
      _add(s, 1008, UnitType.army, 3, 5);
      _add(s, 1001, UnitType.army, 6, 5, owner: 1);
      final c = await _start(tester, s);
      final at = s.grid.at;
      expect(c.waiting.map((u) => u.id), containsAll([1000, 1004, 1008]));

      // On the ground it goes nowhere.
      c.select(1000);
      await tester.pumpAndSettle();
      expect(find.text('Patrouille'), findsNothing);
      expect(find.textContaining('Umlaufbahn'), findsNothing);
      await c.tap(at(3, 4));
      await tester.pumpAndSettle();
      expect(find.textContaining('muss erst gestartet'), findsOneWidget);
      await _press(tester, 'Starten');
      expect(heard, contains(Sound.launch));
      c.select(1000);
      await tester.pumpAndSettle();
      expect(find.textContaining('in der Umlaufbahn'), findsOneWidget);
      expect(find.text('Erkunden'), findsNothing);

      // The army below neither stops it nor is selected instead.
      await c.tap(at(3, 5));
      await tester.pumpAndSettle();
      expect(c.view.units[1000]!.pos, at(3, 5));
      c.select(1000);
      await c.tap(at(3, 5));
      expect(c.selected!.id, 1008);
      await c.tap(at(3, 5));
      expect(c.selected!.id, 1000);
      await tester.pumpAndSettle();

      expect(c.warnings.fighters, 0);
      await _press(tester, 'Wiedereintritt');
      expect(c.view.units[1000]!.flight, Flight.reentry);
      await c.endTurn();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zug beginnen'));
      await tester.pumpAndSettle();
      await c.endTurn();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zug beginnen'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.warnings.fighters, 1);
      c.select(1000);
      await tester.pumpAndSettle();
      await _press(tester, 'Einschlagen');
      expect(find.textContaining('Ziel antippen'), findsOneWidget);
      // Too far away.
      await c.tap(at(9, 5));
      expect(c.view.units[1000], isNotNull);
      heard.clear();
      await c.tap(at(6, 5));
      await tester.pumpAndSettle();
      expect(c.view.units[1000], isNotNull);
      await _press(tester, 'Los');
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.units[1000], isNull);
      expect(heard, isNotEmpty);
      expect(find.textContaining('Atomrakete von Anna'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  test('events about missiles can be told', () {
    final l = AppLocalizationsDe();
    const names = ['Anna', 'Ben'];
    String? tell(GameEvent e) => l.describe(e, 1, names, RuleSet.fullExpert);
    NuclearStrike strike({
      bool worked = true,
      bool hadCity = false,
      int units = 0,
    }) => NuclearStrike(
      pos: 3,
      owner: 0,
      worked: worked,
      hadCity: hadCity,
      cityOwner: hadCity ? 1 : null,
      units: units,
    );
    expect(tell(strike(worked: false)), contains('versagt'));
    expect(
      tell(strike(hadCity: true, units: 1)),
      'Atomrakete von Anna: eine Stadt und 1 Einheit ausgelöscht',
    );
    expect(tell(strike(hadCity: true)), contains('eine Stadt ausgelöscht'));
    expect(tell(strike(units: 2)), contains('2 Einheiten vernichtet'));
    expect(tell(strike()), contains('Ödland'));
    expect(
      tell(
        const CityAttacked(
          3,
          0,
          UnitType.longMissile,
          1,
          CityAttackResult.productionReset,
        ),
      ),
      contains('${RuleSet.missileDamage}'),
    );
    expect(soundsOf([strike()], 1).$1, Sound.nuke);
  });

  test('the way of a missile is explained step by step', () async {
    final s = _plain();
    _add(s, 1000, UnitType.shortMissile, 2, 5);
    updateKnowledge(s);
    final session = LocalSession.start(
      id: 'x',
      names: const ['Anna', 'Ben'],
      state: s,
      guide: Guide(
        known: Lesson.values.where(
          (l) => !{Lesson.launch, Lesson.comeDown, Lesson.strike}.contains(l),
        ),
      ),
    );
    final c = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(c, session, session.guide!);
    await c.startTurn();
    expect(coach.lesson, Lesson.launch);
    c.select(1000);
    await c.launch();
    expect(coach.lesson, Lesson.comeDown);
    c.select(1000);
    await c.reenter();
    expect(coach.lesson, isNull);
    await c.endTurn();
    await session.unlock();
    await c.endTurn();
    await session.unlock();
    expect(coach.lesson, Lesson.strike);
    c.select(1000);
    await c.strikeAt(s.grid.at(3, 5));
    expect(coach.lesson, isNull);
    coach.dispose();
    c.dispose();
  });

  test('satellites and wasteland are heard', () {
    final s = _plain();
    final camera = MapCamera(s.grid)..resize(const Size(400, 300));
    camera
      ..zoom(0.01, Offset.zero)
      ..moveTo(const Offset(10, 10));
    updateKnowledge(s);
    final before = landscape(camera, viewFor(s, 0));
    expect(before.keys, isNot(contains(Tracks.orbit)));
    _add(s, 1000, UnitType.scoutSatellite, 3, 5).flight = Flight.orbit;
    s.ground = [...s.ground]..[s.grid.at(4, 4)] = Ground.waste;
    updateKnowledge(s);
    final after = landscape(camera, viewFor(s, 0));
    expect(after.keys, containsAll([Tracks.orbit, Tracks.waste, Tracks.land]));
    expect(after.values.fold(0.0, (a, b) => a + b), closeTo(1, 1e-9));
    expect(after[Tracks.land], greaterThan(after[Tracks.waste]!));
  });
}
