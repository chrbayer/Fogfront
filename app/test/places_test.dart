import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/city_names.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/camera.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/new_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const _config = GameConfig(
  seed: 7,
  width: 30,
  height: 24,
  rules: RuleSet.advanced,
  sight: Sight.map,
  skipIdle: false,
  efficiencies: [Efficiency(production: 90), Efficiency()],
);

Future<void> _open(WidgetTester tester, SaveStore store, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    EmpireApp(
      store: store,
      online: OnlineStore(MemoryStorage()),
      locale: const Locale('de'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('every field of the largest map has its own name', () {
    final names = {for (var pos = 0; pos < 80 * 60; pos++) cityName(pos)};
    expect(names, hasLength(80 * 60));
    for (final name in names) {
      expect(name, matches(RegExp(r'^[A-Z][a-zü]{3,11}$')));
      expect(name, isNot(matches(RegExp(r'(.)\1\1'))), reason: name);
    }
  });

  test('the map always fills the screen', () {
    final camera = MapCamera(const Grid(60, 40))..resize(const Size(400, 600));
    void full() {
      final v = camera.visible;
      expect(v.left, greaterThanOrEqualTo(-1e-6));
      expect(v.top, greaterThanOrEqualTo(-1e-6));
      expect(v.right, lessThanOrEqualTo(60 + 1e-6));
      expect(v.bottom, lessThanOrEqualTo(40 + 1e-6));
    }

    for (final to in const [Offset.zero, Offset(60, 40), Offset(0, 40)]) {
      camera.moveTo(to);
      full();
    }
    camera
      ..moveTo(const Offset(60, 40))
      ..resize(const Size(400, 800))
      ..settle();
    full();
    // Far away, the map stands in the middle.
    camera.zoom(0.01, Offset.zero);
    expect(camera.center.dy, 20);
    camera.pan(const Offset(0, 300));
    expect(camera.center.dy, 20);
  });

  test('messages over the map do not hide the first row for good', () {
    final camera = MapCamera(const Grid(60, 40))
      ..coveredTop = (() => 100)
      ..resize(const Size(400, 600))
      ..moveTo(Offset.zero);
    expect(camera.toScreen(0, 0).dy, closeTo(100, 1e-6));
  });

  test('every field can be seen beside the overview', () {
    final camera = MapCamera(const Grid(60, 40))
      ..coveredCorner = (() => const Size(152, 105))
      ..resize(const Size(400, 600));
    for (var pos = 0; pos < camera.grid.size; pos++) {
      camera.moveTo(camera.focusOf(pos));
      expect(camera.shows(pos), isTrue, reason: '$pos');
    }
  });

  test('a game knows how it was set up', () async {
    final first = (await startGame(
      _config,
      names: ['Anna', 'KI'],
      computers: [null, ComputerLevel.easy],
      sameMap: true,
    ))!;
    final saved = LocalSession.fromJson(first.toJson());
    final again = (await startGame(
      saved.config!,
      names: saved.names,
      computers: saved.computers,
      sameMap: true,
    ))!;
    expect(again.toJson()['state'], first.toJson()['state']);
    expect(again.id, isNot(first.id));
    final other = (await startGame(
      saved.config!,
      names: saved.names,
      computers: saved.computers,
    ))!;
    expect(other.config!.seed, isNot(_config.seed));
    expect(
      configToJson(other.config!)..remove('seed'),
      configToJson(_config)..remove('seed'),
    );
    // Older games are still played, only not started once more.
    final old = first.toJson()..remove('config');
    expect(LocalSession.fromJson(old).config, isNull);
  });

  testWidgets('continue, then once more after the end', (tester) async {
    final store = SaveStore(MemoryStorage());
    final game = await tester.runAsync(
      () => startGame(
        _config,
        names: ['Anna', 'KI'],
        computers: [null, ComputerLevel.easy],
        sameMap: true,
      ),
    );
    await store.save(game!);
    await _open(tester, store, const Size(400, 860));
    await tester.tap(find.text('Weiterspielen'));
    await tester.pumpAndSettle();
    final first = tester.widget<MapView>(find.byType(MapView)).controller;
    final terrain = first.view.terrain;
    // Computers think in the background.
    await tester.runAsync(() => first.send(const Resign()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Noch einmal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dieselbe Karte'));
    for (var i = 0; i < 100 && find.byType(MapView).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    final next = tester.widget<MapView>(find.byType(MapView)).controller;
    expect(next, isNot(same(first)));
    expect(next.view.turn, 1);
    expect(next.view.terrain, terrain);
    // Finished games are not continued, but this one is.
    expect((await store.list()).map((s) => s.isOver).toSet(), {true, false});
  });

  for (final size in const [Size(740, 360), Size(1280, 800)]) {
    testWidgets('next to the map nothing moves on $size', (tester) async {
      final store = SaveStore(MemoryStorage());
      await store.save(newSession(computers: [null, ComputerLevel.easy]));
      await _open(tester, store, size);
      await tester.tap(find.text('Weiterspielen'));
      await tester.pumpAndSettle();
      final c = tester.widget<MapView>(find.byType(MapView)).controller;
      final end = find.text('Zug beenden');
      final place = tester.getCenter(end);
      expect(place.dy, greaterThan(size.height - 50));
      for (final u in c.view.units.values.toList()) {
        c.select(u.id);
        await tester.pumpAndSettle();
        expect(tester.getCenter(end), place);
      }
      c.select(null);
      await tester.pumpAndSettle();
      expect(tester.getCenter(end), place);

      // Lists take the place of the panel, the map stays in sight.
      final map = tester.getRect(find.byType(MapView));
      await tester.tap(find.byTooltip('Städte'));
      await tester.pumpAndSettle();
      final city = c.view.ownCities.keys.first;
      final title = find.text(cityName(city));
      expect(tester.getRect(title).left, greaterThanOrEqualTo(map.right));
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(title, findsNothing);
    });
  }
}
