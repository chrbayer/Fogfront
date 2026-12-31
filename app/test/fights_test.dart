import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/game_controller.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/fight_replay.dart';
import 'package:empire_app/screens/manual_screen.dart';
import 'package:empire_app/screens/unit_details.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/texts.dart' show positionOf;
import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Land in the west with a city of Anna, sea in the east with ships.
(GameState, Unit Function(int, UnitType, int, int)) _war() {
  const grid = Grid(20, 16);
  final game = GameState(
    rules: RuleSet.standard,
    grid: grid,
    terrain: [
      for (var p = 0; p < grid.size; p++)
        grid.x(p) < 6 ? Terrain.land : Terrain.sea,
    ],
    cities: {
      for (final (pos, owner) in [(2 * 20 + 5, 0), (12 * 20 + 5, 1)])
        pos: City(pos: pos, owner: owner, production: UnitType.army),
    },
    units: {},
    players: [
      for (var i = 0; i < 2; i++) PlayerState(explored: Uint8List(grid.size)),
    ],
    rng: Rng(1),
  );
  Unit add(int owner, UnitType type, int x, int y) {
    final id = game.players[owner].nextUnit++ * GameState.maxPlayers + owner;
    return game.units[id] = Unit(
      id: id,
      owner: owner,
      type: type,
      pos: grid.at(x, y),
      hp: game.rules[type].hp,
      movesLeft: game.rules[type].speed,
      fuel: game.rules[type].fuel,
    );
  }

  return (game, add);
}

Combat _attack(int pos) => Combat(
  pos: pos,
  attackerOwner: 1,
  attacker: UnitType.cruiser,
  defenderOwner: 0,
  defender: UnitType.destroyer,
  attackerWon: true,
  survivorHp: 6,
  survivorDamage: 2,
);

Future<GameController> _open(WidgetTester tester, LocalSession s) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = SaveStore(MemoryStorage());
  await store.save(s);
  await tester.pumpWidget(
    EmpireApp(
      store: store,
      online: OnlineStore(MemoryStorage()),
      locale: const Locale('de'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.textContaining('Anna').last);
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Anna').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Zug beginnen'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
  return tester.widget<MapView>(find.byType(MapView)).controller;
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}

/// A saved game in which [events] have yet to be told to Anna.
LocalSession _with(GameState game, List<GameEvent> events) {
  updateKnowledge(game);
  final j = LocalSession.start(
    id: 'test',
    names: ['Anna', 'Ben'],
    state: game,
  ).toJson();
  j['pending'] = [
    [for (final e in events) e.toJson()],
    <dynamic>[],
  ];
  return LocalSession.fromJson(j);
}

void main() {
  test('only attacks by others are shown again', () {
    const own = Combat(
      pos: 1,
      attackerOwner: 0,
      attacker: UnitType.army,
      defenderOwner: 1,
      defender: UnitType.army,
      attackerWon: true,
      survivorHp: 1,
    );
    final theirs = _attack(5);
    const city = CityAttacked(
      7,
      1,
      UnitType.army,
      0,
      CityAttackResult.captured,
    );
    const foreign = CityAttacked(
      8,
      1,
      UnitType.army,
      null,
      CityAttackResult.captured,
    );
    expect(attacksOn(0, [own, theirs, city, foreign]), [theirs, city]);
  });

  testWidgets('fights are shown one by one, then the report', (tester) async {
    final (game, add) = _war();
    add(0, UnitType.army, 1, 8);
    final c = await _open(tester, _with(game, [_attack(70), _attack(170)]));
    expect(find.textContaining('1/2'), findsOneWidget);
    expect(find.textContaining('Kreuzer'), findsWidgets);
    expect(find.text('Bericht'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('2/2'), findsOneWidget);
    expect(positionOf(c.replayed!), 170);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(c.replayed, isNull);
    expect(find.text('Bericht'), findsOneWidget);
    // Once more from there.
    await tester.tap(find.text('Kämpfe ansehen'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('1/2'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a city changes hands only with the last fight', (tester) async {
    final (game, add) = _war();
    add(0, UnitType.army, 1, 8);
    const city = 4 * 20 + 3;
    // Ben has it by now, Anna has lost it after two attacks.
    game.cities[city] = City(pos: city, owner: 1, production: UnitType.army);
    CityAttacked attack(CityAttackResult result) =>
        CityAttacked(city, 1, UnitType.army, 0, result);
    final session = _with(game, [
      attack(CityAttackResult.repelled),
      _attack(70),
      attack(CityAttackResult.captured),
    ]);
    final known = GameState.fromJson(
      session.toJson()['state'] as Map<String, dynamic>,
    );
    known.players[0].knownCities[city] = 1;
    final j = session.toJson()..['state'] = known.toJson();
    final c = await _open(tester, LocalSession.fromJson(j));
    expect(c.view.knownCities[city], 1);
    for (var fight = 1; fight <= 3; fight++) {
      expect(find.textContaining('$fight/3'), findsOneWidget);
      if (fight < 3) {
        expect(c.ownerOf(city), 0, reason: 'fight $fight');
        // The first one has already been running for a moment.
        await tester.pump(Duration(milliseconds: fight == 1 ? 1500 : 1950));
        await tester.pump(const Duration(milliseconds: 1));
      }
    }
    expect(c.ownerOf(city), 0, reason: 'the last fight has just begun');
    await tester.pump(const Duration(milliseconds: 500));
    expect(c.ownerOf(city, struck: false), 0);
    expect(c.ownerOf(city), 1);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(c.replayed, isNull);
    expect(c.ownerOf(city), 1);
    await _close(tester);
  });

  testWidgets('one tap ends all fights and does nothing else', (tester) async {
    final (game, add) = _war();
    final army = add(0, UnitType.army, 1, 8);
    final c = await _open(
      tester,
      _with(game, [for (var i = 0; i < 30; i++) _attack(70)]),
    );
    expect(find.textContaining('1/30'), findsOneWidget);
    await tester.tapAt(const Offset(200, 500));
    await tester.pumpAndSettle();
    expect(find.textContaining('/30'), findsNothing);
    expect(find.text('Bericht'), findsOneWidget);
    expect(c.replayed, isNull);
    expect(c.view.units[army.id]!.pos, army.pos);
    await _close(tester);
  });

  testWidgets('a key ends the fights as well', (tester) async {
    final (game, add) = _war();
    add(0, UnitType.army, 1, 8);
    final c = await _open(tester, _with(game, [_attack(70), _attack(70)]));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(c.replayed, isNull);
    expect(find.text('Bericht'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a surrender can be accepted', (tester) async {
    final (game, _) = _war();
    final offer = offerSurrender(game, 1);
    await _open(tester, _with(offer.state, offer.eventsFor(0)));
    expect(find.text('Kapitulation'), findsOneWidget);
    await tester.tap(find.text('Annehmen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Anna gewinnt'), findsOneWidget);
    await _close(tester);
  });

  test('a beaten computer offers it after its turn', () async {
    final (game, _) = _war();
    for (var x = 0; x < 5; x++) {
      final pos = 6 * 20 + x;
      game.cities[pos] = City(pos: pos, owner: 0, production: UnitType.army);
    }
    updateKnowledge(game);
    final s = LocalSession.start(
      id: 'test',
      names: ['Anna', 'Computer 2'],
      computers: [null, ComputerLevel.normal],
      state: game,
    );
    await s.unlock();
    expect(s.view.surrenderOffers, isEmpty);
    await s.send(const EndTurn());
    expect(s.view.surrenderOffers, {1});
    expect(s.report.whereType<SurrenderOffered>(), hasLength(1));
    s.dispose();
  });

  testWidgets('or refused', (tester) async {
    final (game, add) = _war();
    add(0, UnitType.army, 1, 8);
    final offer = offerSurrender(game, 1);
    final c = await _open(tester, _with(offer.state, offer.eventsFor(0)));
    await tester.tap(find.text('Weiterkämpfen'));
    await tester.pumpAndSettle();
    expect(find.text('Bericht'), findsOneWidget);
    expect(c.view.winner, isNull);
    expect(c.view.surrenderOffers, isEmpty);
    await _close(tester);
  });

  testWidgets('escorts are chosen on the map', (tester) async {
    final (game, add) = _war();
    final guard = add(0, UnitType.destroyer, 9, 5);
    final near = add(0, UnitType.transport, 10, 5);
    final a = add(0, UnitType.transport, 5, 2);
    final b = add(0, UnitType.cruiser, 5, 2);
    updateKnowledge(game);
    final s = _with(game, const []);
    final c = await _open(tester, s);
    await tester.pumpAndSettle();
    c.select(guard.id);
    expect(c.canEscort, isTrue);
    c.chooseEscorted();
    await tester.pumpAndSettle();
    expect(find.textContaining('begleitet werden soll'), findsOneWidget);
    await c.tap(8);
    expect(c.mode, TapMode.escort, reason: 'no ship there');
    await c.tap(near.pos);
    expect((c.view.units[guard.id]!.order! as Escort).ship, near.id);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Two ships in one city: the player is asked which one.
    c
      ..select(guard.id)
      ..chooseEscorted();
    final chosen = c.tap(a.pos);
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsOneWidget);
    await tester.tap(find.text('Kreuzer'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await chosen;
    expect((c.view.units[guard.id]!.order! as Escort).ship, b.id);
    c.select(guard.id);
    expect(c.planned!.target, b.pos);
    await _close(tester);
  });

  testWidgets('the manual tells who can attack armies', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 1400)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      EmpireApp(
        store: SaveStore(MemoryStorage()),
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    final (game, _) = _war();
    updateKnowledge(game);
    final context = tester.element(find.text('Neues Spiel'));
    ManualScreen.open(context, view: viewFor(game, 0), unit: UnitType.cruiser);
    await tester.pumpAndSettle();
    // Unfolded right there, without looking for it.
    expect(find.text('36 Züge').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    Table table() => tester.widget<Table>(find.byType(Table));
    String cell(int row, int column) =>
        ((table().children[row].children[column] as Padding).child! as Text)
            .data!;
    expect(cell(1, 1), '99 %');
    Future<void> tap(String unit) async {
      final tile = find.widgetWithText(UnitDetails, unit).first;
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getTopLeft(tile) + const Offset(100, 24));
      await tester.pumpAndSettle();
    }

    await tap('Kreuzer');
    expect(find.byType(Table), findsNothing);
    await tap('Zerstörer');
    expect(cell(1, 1), '–');
    expect(find.text('24 Züge'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });
}
