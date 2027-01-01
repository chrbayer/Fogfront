import 'package:empire_app/main.dart';
import 'package:empire_app/map/overview.dart';
import 'package:empire_app/online/create_screen.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/rules_form.dart';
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
        id: 'advanced',
        names: ['Anna', 'Computer'],
        computers: const [null, ComputerLevel.easy],
        state: learningGame((seed: 1, rules: RuleSet.advanced)),
        guide: Guide(),
      ),
    );
    await store.save(newSession());
    await open(t);
    expect(find.textContaining(RegExp('^Erweitert · Zug 1')), findsOne);
    expect(find.textContaining(RegExp('^Original · Zug 1')), findsOne);
    // From before the rules were noted.
    storage.values.updateAll(
      (key, value) => value.replaceAll('"rules":"advanced-1",', ''),
    );
    expect((await store.list()).where((i) => i.rules == null), hasLength(1));
  });

  testWidgets('the settings with volumes and licenses', (t) async {
    final before = settings;
    addTearDown(() => settings = before);
    settings = AppSettings(storage);
    await settings.ready;
    await open(t);
    await t.ensureVisible(find.text('Einstellungen'));
    await t.pumpAndSettle();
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
    expect(settings.level(Volume.music), lessThan(0.4));
    final again = AppSettings(storage);
    await again.ready;
    expect(again.level(Volume.music), settings.level(Volume.music));
    expect(again.level(Volume.ambience), 1);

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

  testWidgets('what was chosen last is read again', (t) async {
    addTearDown(() => settings.lastGame = null);
    Future<void> form(String? last) async {
      settings.lastGame = last;
      await t.pumpWidget(const SizedBox());
      await open(t, size: const Size(412, 2400));
      await t.tap(find.text('Neues Spiel'));
      await t.pumpAndSettle();
    }

    RuleSet rules() => t.widget<RulesChoice>(find.byType(RulesChoice)).value;
    await form(null);
    expect(rules(), RuleSet.standard);
    await t.enterText(find.byType(TextField).first, 'Cleo');
    await t.tap(find.text('Basis'));
    await t.pumpAndSettle();
    await t.tap(find.text('3'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Spiel starten'));
    await t.pumpAndSettle();
    await t.tap(find.text('Spiel starten'));
    // The map is rolled aside.
    for (var i = 0; i < 100 && settings.lastGame == null; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    final text = settings.lastGame!;
    await form(text);
    expect(rules(), RuleSet.basic);
    expect(find.text('Cleo'), findsOne);
    expect(find.byType(TextField), findsNWidgets(3));
    // Nonsense changes nothing.
    for (final bad in ['{', '{}', text.replaceAll('basic', 'other')]) {
      await form(bad);
      expect(rules(), RuleSet.standard);
      expect(find.byType(TextField), findsNWidgets(2));
    }
  });

  testWidgets('the overview fits after the device was turned', (t) async {
    await SaveStore(storage)
        .save(newSession(computers: [null, ComputerLevel.easy]));
    await open(t);
    await t.tap(find.text('Weiterspielen'));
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
