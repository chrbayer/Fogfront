import 'dart:convert';

import 'package:empire_app/frame.dart';
import 'package:empire_app/game_controller.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/report_sheet.dart';
import 'package:empire_app/session/backup.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/settings.dart';
import 'package:empire_app/sound/vibration.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Anna owns four cities, of which at least one is by the sea and one is not.
GameState _realm() {
  final game = GameState.fromJson(
    newSession().toJson()['state'] as Map<String, dynamic>,
  );
  final cities = game.cities.values.where((c) => c.owner != 1).toList();
  final coastal = cities.where((c) => game.isCoastal(c.pos)).take(2);
  final inland = cities.where((c) => !game.isCoastal(c.pos)).take(2);
  for (final c in cities) {
    if (c.owner == 0) c.owner = null;
  }
  for (final c in [...coastal, ...inland]) {
    c
      ..owner = 0
      ..production = UnitType.fighter;
  }
  for (final p in game.players) {
    p.explored.fillRange(0, p.explored.length, 1);
  }
  return game;
}

void main() {
  Future<GameController> open(
    WidgetTester tester,
    LocalSession session, {
    double textScale = 1,
    Size size = const Size(360, 760),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final store = SaveStore(MemoryStorage());
    await store.save(session);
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
    await tester.ensureVisible(find.text('Zug beginnen'));
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    return tester.widget<MapView>(find.byType(MapView)).controller;
  }

  for (final (scale, size) in [
    (1.0, const Size(360, 760)),
    (1.6, const Size(360, 760)),
    (1.6, const Size(740, 360)),
  ]) {
    testWidgets('several cities change production, x$scale on $size', (
      tester,
    ) async {
      final c = await open(
        tester,
        LocalSession.start(id: 'x', names: ['Anna', 'Ben'], state: _realm()),
        textScale: scale,
        size: size,
      );
      await tester.tap(find.byTooltip('Städte'));
      await tester.pumpAndSettle();
      final count = c.view.ownCities.length;
      expect(count, greaterThan(2));
      await tester.tap(find.text('Mehrere'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('$count Städte umstellen'));
      await tester.pumpAndSettle();
      // Not all of them can build ships.
      expect(find.text('Zerstörer'), findsNothing);
      expect(find.textContaining('am Meer liegen'), findsOneWidget);
      await tester.tap(find.text('Armee'));
      await tester.pumpAndSettle();
      expect(c.view.ownCities.values.map((c) => c.production).toSet(), {
        UnitType.army,
      });

      // Only those by the sea.
      await tester.tap(find.text('Mehrere'));
      await tester.pumpAndSettle();
      final list = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last;
      final ships = c.view.ownCities.keys.where(c.view.isCoastal).length;
      expect(ships, inInclusiveRange(1, count - 1));
      final rows = find.byWidgetPredicate(
        (w) =>
            w is CheckboxListTile &&
            w.value == false &&
            switch (w.subtitle) {
              Text(:final data?) => data.endsWith('am Meer'),
              _ => false,
            },
      );
      for (var i = 0; i < ships; i++) {
        for (var n = 0; n < 120 && rows.evaluate().isEmpty; n++) {
          await tester.drag(list, const Offset(0, -60));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(rows.first);
        await tester.pumpAndSettle();
        await tester.tap(rows.first);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.textContaining('umstellen'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Zerstörer'));
      await tester.tap(find.text('Zerstörer'));
      await tester.pumpAndSettle();
      final built = c.view.ownCities.values.where(
        (c) => c.production == UnitType.destroyer,
      );
      expect(built, hasLength(ships));
      // Afterwards a tap opens a city again.
      await tester.tap(find.textContaining('Zerstörer · ').first);
      await tester.pumpAndSettle();
      expect(find.text('Produktion'), findsOneWidget);
    });
  }

  testWidgets('the report puts the important first and sums up the rest', (
    tester,
  ) async {
    final game = _realm();
    final cities = game.cities.values.where((c) => c.owner == 0).toList();
    final j = LocalSession.start(
      id: 'x',
      names: ['Anna', 'Ben'],
      state: game,
    ).toJson();
    j['pending'] = [
      [
        for (final c in cities.take(3))
          UnitBuilt(99, UnitType.army, c.pos).toJson(),
        UnitBuilt(98, UnitType.fighter, cities.first.pos).toJson(),
        EnemySighted(1, UnitType.army, cities.first.pos).toJson(),
        UnitLost(
          97,
          UnitType.fighter,
          cities.last.pos,
          LossReason.outOfFuel,
        ).toJson(),
      ],
      <dynamic>[],
    ];
    await open(tester, LocalSession.fromJson(j));
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Wichtig'), lessThan(y('Gesehen')));
    expect(y('Gesehen'), lessThan(y('Gebaut')));
    expect(find.textContaining('hat gebaut: Armee'), findsNothing);
    expect(find.textContaining('hat gebaut: Jäger'), findsOneWidget);
    await tester.tap(find.text('Gebaut: 3 × Armee'));
    await tester.pumpAndSettle();
    expect(find.textContaining('hat gebaut: Armee'), findsNWidgets(3));
    await tester.tap(find.text('Wichtig 1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('hat gebaut: Jäger'), findsNothing);
    expect(find.textContaining('abgestürzt'), findsOneWidget);
  });

  test('only what concerns the player is important', () {
    const captured = CityAttacked(
      1,
      1,
      UnitType.army,
      0,
      CityAttackResult.captured,
    );
    expect(groupOf(captured, 0), ReportGroup.important);
    expect(groupOf(captured, 2), ReportGroup.seen);
    expect(vibrationFor([captured], 0), Vibration.loss);
    expect(vibrationFor([captured], 1), Vibration.fight);
    expect(vibrationFor([captured], 2), isNull);
    const gone = UnitLost(1, UnitType.army, 1, LossReason.disbanded);
    expect(vibrationFor([gone], 0), isNull);
  });

  testWidgets('phones vibrate unless switched off', (tester) async {
    final felt = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') felt.add(call.arguments);
        return null;
      },
    );
    vibrate(Vibration.loss);
    vibrate(null);
    settings.toggle(Setting.vibration);
    vibrate(Vibration.loss);
    settings.toggle(Setting.vibration);
    expect(felt, ['HapticFeedbackType.heavyImpact']);
  });

  group('backup', () {
    final ticket = OnlineTicket(
      Uri.parse('https://play.example.org/'),
      't' * 32,
      names: const ['Anna', 'Ben'],
    );

    test('moves everything to a new device', () async {
      final saves = SaveStore(MemoryStorage());
      final online = OnlineStore(MemoryStorage());
      await saves.save(newSession());
      await online.add(ticket);
      await online.remember(ticket.server, 'Anna');
      final text = await backupOf(saves, online).write();

      final newSaves = SaveStore(MemoryStorage());
      final newOnline = OnlineStore(MemoryStorage());
      expect(await backupOf(newSaves, newOnline).read(text), 2);
      final copy = await newSaves.load('test');
      expect(
        jsonEncode(copy!.toJson()),
        jsonEncode((await saves.load('test'))!.toJson()),
      );
      expect((await newOnline.tickets()).single.toJson(), ticket.toJson());
      expect(await newOnline.lastName(), 'Anna');
      // A second time nothing is left to do.
      expect(await backupOf(newSaves, newOnline).read(text), 0);
    });

    test('never replaces a newer state', () async {
      final saves = SaveStore(MemoryStorage());
      final online = OnlineStore(MemoryStorage());
      final session = newSession();
      await saves.save(session);
      final old = await backupOf(saves, online).write();
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await playUntilArmy(session);
      await saves.save(session);
      final turn = session.turn;
      expect(turn, greaterThan(1));
      expect(await backupOf(saves, online).read(old), 0);
      expect((await saves.load('test'))!.turn, turn);
    });

    test('refuses other files and skips what is damaged', () async {
      final saves = SaveStore(MemoryStorage());
      final online = OnlineStore(MemoryStorage());
      for (final text in ['', 'abc', '[]', '{}', '{"fogfront": 2}']) {
        await expectLater(
          backupOf(saves, online).read(text),
          throwsA(isA<FormatException>()),
          reason: text,
        );
      }
      final text = jsonEncode({
        'fogfront': 1,
        'games': [
          1,
          {'info': <String, dynamic>{}, 'game': <String, dynamic>{}},
        ],
        'tickets': [
          {'server': 'file:///etc', 'ticket': 'x', 'names': <String>[]},
          {'server': 5},
        ],
      });
      expect(await backupOf(saves, online).read(text), 0);
      expect(await online.tickets(), isEmpty);
    });

    testWidgets('is made and read on the home screen', (tester) async {
      String? file;
      final save = saveTextFile, open = openTextFile;
      addTearDown(() {
        saveTextFile = save;
        openTextFile = open;
      });
      saveTextFile = (name, text) async {
        expect(name, matches(r'^fogfront-\d{4}-\d\d-\d\d\.json$'));
        file = text;
        return true;
      };
      openTextFile = () async => file;
      Future<void> start(SaveStore store, OnlineStore online) async {
        await tester.pumpWidget(
          EmpireApp(
            key: UniqueKey(),
            store: store,
            online: online,
            locale: const Locale('de'),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tap(String text) async {
        // A message from before lies over the buttons.
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(text),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }

      final saves = SaveStore(MemoryStorage());
      await saves.save(newSession());
      await start(saves, OnlineStore(MemoryStorage()));
      await tap('Partien sichern');
      expect(file, isNotNull);
      expect(find.text('Gesichert'), findsOneWidget);
      await start(SaveStore(MemoryStorage()), OnlineStore(MemoryStorage()));
      expect(find.text('Anna, Ben'), findsNothing);
      await tap('Sicherung einlesen');
      expect(find.text('1 Spiel übernommen.'), findsOneWidget);
      expect(find.text('Anna, Ben'), findsOneWidget);
      file = 'nonsense';
      await tap('Sicherung einlesen');
      expect(find.text('Das ist keine lesbare Sicherung.'), findsOneWidget);
    });
  });
}
