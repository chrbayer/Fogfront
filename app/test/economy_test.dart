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
    resources: {grid.at(4, 7)},
    cities: {
      for (final (pos, owner) in [
        (grid.at(2, 5), 0),
        (grid.at(5, 3), 0),
        (grid.at(17, 5), 1),
      ])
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

void main() {
  testWidgets('an oil field shows what it does and where it sends', (
    tester,
  ) async {
    final s = _plain();
    final city = s.grid.at(2, 5), other = s.grid.at(5, 3);
    _add(s, 1000, UnitType.oilfield, 4, 7).pumped = 5;
    final c = await _start(tester, s);
    c.select(1000);
    await tester.pumpAndSettle();
    expect(find.textContaining('Nachschub in 7 Zügen'), findsOneWidget);
    expect(find.text('Zur nächsten Stadt'), findsNothing);
    expect(c.supplyRoutes.single, (s.grid.at(4, 7), city));
    await tester.tap(find.text('Nachschub schicken'));
    await tester.pumpAndSettle();
    expect(c.mode, TapMode.supply);
    await c.tap(s.grid.at(9, 9));
    expect(c.mode, TapMode.supply);
    await c.tap(other);
    await tester.pumpAndSettle();
    expect(c.mode, TapMode.normal);
    expect(c.supplyRoutes.single, (s.grid.at(4, 7), other));
    c.select(1000);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Zur nächsten Stadt'));
    await tester.tap(find.text('Zur nächsten Stadt'));
    await tester.pumpAndSettle();
    expect(c.supplyRoutes.single.$2, city);
  });

  testWidgets('the city window says what supplies are used for', (
    tester,
  ) async {
    final s = _plain();
    final city = s.grid.at(2, 5), other = s.grid.at(5, 3);
    s.cities[city]!
      ..supply = 3
      ..scrap = 2;
    s.players[0].deliveries = [
      Delivery(from: other, to: city, amount: 2, turn: s.turn + 2),
    ];
    final c = await _start(tester, s);
    c.open(city);
    await tester.pumpAndSettle();
    final status = find.text(
      '3 auf Lager · 2 unterwegs, nächster in 2 Zügen · Schrott 2 von 6',
    );
    await tester.scrollUntilVisible(
      status,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(status, findsOneWidget);
    await tester.ensureVisible(find.text('Aufheben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aufheben'));
    await tester.pumpAndSettle();
    expect(c.view.ownCities[city]!.saves, isTrue);
    await tester.ensureVisible(find.text('Weiterschicken'));
    await tester.tap(find.text('Weiterschicken'));
    await tester.pumpAndSettle();
    await c.tap(other);
    await tester.pumpAndSettle();
    expect(c.view.ownCities[city]!.saves, isFalse);
    expect(c.view.ownCities[city]!.supplyRoute, other);
  });

  test('events about supplies can be told', () {
    final l = AppLocalizationsDe();
    String? tell(GameEvent e) =>
        l.describe(e, 0, const ['Anna', 'Ben'], RuleSet.fullExpert);
    expect(
      tell(const SupplyUsed(relief: 1, hurried: 3)),
      'Zu viele Einheiten: 1 Nachschub verbraucht · '
      'Nachschub spart 3 Züge beim Bauen',
    );
    expect(
      tell(const SupplyUsed(relief: 0, hurried: 1)),
      'Nachschub spart 1 Zug beim Bauen',
    );
    expect(tell(const SuppliesLost(3, 2)), contains('2 Nachschub verloren'));
  });

  test('disbanding tells how much scrap is left', () async {
    final s = _plain();
    _add(s, 1000, UnitType.transport, 2, 5);
    _add(s, 1004, UnitType.army, 2, 5).host = 1000;
    _add(s, 1008, UnitType.army, 3, 5);
    updateKnowledge(s);
    final c = GameController(
      LocalSession.start(id: 'x', names: const ['Anna', 'Ben'], state: s),
    );
    await c.startTurn();
    c.select(1000);
    expect(c.scrap, 6);
    await c.disband();
    expect(c.view.ownCities[s.grid.at(2, 5)]!.scrap, 6);
    c.select(1008);
    expect(c.scrap, 0);
    c.dispose();
  });

  test('oil and supplies are explained', () async {
    final s = _plain();
    updateKnowledge(s);
    final session = LocalSession.start(
      id: 'x',
      names: const ['Anna', 'Ben'],
      state: s,
      guide: Guide(
        known: Lesson.values.where(
          (l) => !{Lesson.oil, Lesson.supply}.contains(l),
        ),
      ),
    );
    final c = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(c, session, session.guide!);
    await c.startTurn();
    expect(coach.lesson, Lesson.oil);
    expect(coach.place, s.grid.at(4, 7));
    coach.dismiss();
    expect(coach.lesson, isNull);
    coach.dispose();
    c.dispose();
  });

  test('oil fields are heard', () {
    final s = _plain();
    final camera = MapCamera(s.grid)..resize(const Size(400, 300));
    camera
      ..zoom(0.01, Offset.zero)
      ..moveTo(const Offset(10, 10));
    updateKnowledge(s);
    expect(landscape(camera, viewFor(s, 0)).keys, isNot(contains(Tracks.oil)));
    _add(s, 1000, UnitType.oilfield, 4, 7);
    updateKnowledge(s);
    final heard = landscape(camera, viewFor(s, 0));
    expect(heard[Tracks.oil], greaterThan(0));
    expect(heard.values.fold(0.0, (a, b) => a + b), closeTo(1, 1e-9));
  });
}
