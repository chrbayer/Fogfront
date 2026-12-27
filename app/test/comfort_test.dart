import 'package:empire_app/main.dart';
import 'package:empire_app/map/overview.dart';
import 'package:empire_app/online/create_screen.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/guide.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/settings.dart';
import 'package:empire_app/sound/sounds.dart';
import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late MemoryStorage storage;
  setUp(() => storage = MemoryStorage());

  Future<void> open(WidgetTester t, {Size size = const Size(412, 892)}) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      EmpireApp(
        store: SaveStore(storage),
        online: OnlineStore(storage),
        locale: const Locale('de'),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('saved games tell their rules', (t) async {
    final store = SaveStore(storage);
    await store.save(
      LocalSession.start(
        id: 'guided',
        names: ['Anna', 'Computer'],
        computers: const [null, ComputerLevel.easy],
        state: guidedGame((seed: 1, rules: RuleSet.advanced)),
        guide: Guide(),
      ),
    );
    await store.save(newSession());
    await open(t);
    expect(find.textContaining('Geführt: Erweitert · Zug 1'), findsOne);
    expect(find.textContaining(RegExp('^Original · Zug 1')), findsOne);
    // From before the rules were noted.
    storage.values.updateAll(
      (key, value) => value.replaceAll('"rules":"advanced-1",', ''),
    );
    expect((await store.list()).where((i) => i.rules == null), hasLength(1));
  });

  testWidgets('the settings with volumes and licenses', (t) async {
    addTearDown(() => settings.setVolume(Volume.music, 1));
    await settings.start(storage);
    await open(t);
    await t.ensureVisible(find.text('Einstellungen'));
    await t.tap(find.text('Einstellungen'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Wellen und Wind'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    final slider = find.byType(Slider).at(1);
    await t.pumpAndSettle();
    await t.tapAt(t.getRect(slider).centerLeft + const Offset(30, 0));
    await t.pumpAndSettle();
    expect(settings.volume(Volume.music), lessThan(0.4));
    final again = Settings();
    await again.start(storage);
    expect(again.volume(Volume.music), settings.volume(Volume.music));
    expect(again.volume(Volume.ambience), 1);

    await t.scrollUntilVisible(
      find.text('Lizenzen'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Lizenzen'));
    await t.pumpAndSettle();
    expect(find.byType(LicensePage), findsOne);
  });

  testWidgets('the overview fits after the device was turned', (t) async {
    await SaveStore(storage)
        .save(newSession(computers: [null, ComputerLevel.easy]));
    await open(t);
    await t.tap(find.textContaining('Zug 1'));
    await t.pumpAndSettle();
    final before = t.getSize(find.byType(Overview));
    expect(before.width, lessThan(160));
    t.view.physicalSize = const Size(1000, 850);
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(Overview)).width, greaterThan(200));
    t.view.physicalSize = const Size(412, 892);
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(Overview)), before);
  });

  testWidgets('a missing name is asked for where it belongs', (t) async {
    t.view
      ..physicalSize = const Size(412, 892)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await open(t);
    Navigator.of(t.element(find.byType(Scaffold))).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateScreen(store: OnlineStore(storage)),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'http://localhost:1/');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Partie erstellen'));
    await t.pumpAndSettle();
    await t.tap(find.text('Partie erstellen'));
    await t.pumpAndSettle();
    final hint = find.text('Bitte einen Namen eingeben.');
    expect(hint.hitTestable(), findsOne);
  });

  test('the turn begins with what matters most', () {
    const supplied = SupplyUsed(relief: 0, hurried: 1);
    expect(turnSound(const [], 0), Sound.turn);
    expect(turnSound(const [supplied], 0), Sound.supply);
    expect(turnSound(const [supplied, SuppliesLost(3, 2)], 0), Sound.shortage);
    const lost = CityAttacked(
      2,
      1,
      UnitType.army,
      0,
      CityAttackResult.captured,
    );
    expect(
      turnSound(const [supplied, SuppliesLost(3, 2), lost], 0),
      Sound.alarm,
    );
  });
}
