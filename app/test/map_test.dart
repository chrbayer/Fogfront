import 'package:empire_app/main.dart';
import 'package:empire_app/map/camera.dart';
import 'package:empire_app/map/glyphs.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/map/overview.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/settings.dart';
import 'package:empire_app/theme.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  tearDown(() {
    for (final s in Setting.values) {
      if (settings[s] != s.initially) settings.toggle(s);
    }
  });

  Future<MapView> open(WidgetTester tester, {bool army = false}) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final session = newSession();
    if (army) await playUntilArmy(session);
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
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    return tester.widget<MapView>(find.byType(MapView));
  }

  testWidgets('the overview moves the map and can be switched off', (
    tester,
  ) async {
    final map = await open(tester);
    final overview = find.descendant(
      of: find.byType(Overview),
      matching: find.byType(GestureDetector),
    );
    final area = tester.getRect(overview);
    expect(area.width / area.height, closeTo(30 / 24, 0.01));
    // A tap must not reach the big map below.
    final before = map.controller.selected;
    await tester.tapAt(area.topLeft + area.size.center(Offset.zero) / 2);
    await tester.pump();
    expect(map.camera.center.dx, closeTo(7.5, 0.2));
    // Closer to the edge there would be nothing to see.
    final inside = map.camera.within(const Offset(7.5, 6));
    expect(map.camera.center.dy, closeTo(inside.dy, 0.2));
    expect(map.controller.selected, before);
    await tester.dragFrom(
      area.topLeft + const Offset(4, 4),
      Offset(area.width * 0.7, area.height * 0.7),
    );
    await tester.pumpAndSettle();
    expect(map.camera.center.dx, greaterThan(18));

    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übersichtskarte'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(overview, findsNothing);
  });

  test('the fields stay where they are while the panel grows', () {
    final camera = MapCamera(const Grid(60, 40))
      ..resize(const Size(400, 600))
      ..moveTo(const Offset(30, 20));
    const finger = Offset(100, 200);
    final pos = camera.posAt(finger);
    camera.resize(const Size(400, 470));
    expect(camera.posAt(finger), pos);
    camera.resize(const Size(400, 600));
    expect(camera.center, const Offset(30, 20));
  });

  test('fields below the overview do not count as visible', () {
    final camera = MapCamera(const Grid(60, 40))
      ..resize(const Size(400, 600))
      ..moveTo(const Offset(30, 20));
    final pos = camera.posAt(const Offset(300, 510))!;
    expect(camera.shows(pos), isTrue);
    camera.coveredCorner = () => overviewSize(camera);
    expect(camera.shows(pos), isFalse);
    expect(camera.shows(camera.posAt(const Offset(200, 300))!), isTrue);
    // Nothing to gain if the big map shows everything.
    final small = MapCamera(const Grid(8, 8))
      ..resize(const Size(400, 600))
      ..moveTo(const Offset(4, 4));
    expect(overviewSize(small), Size.zero);
  });

  testWidgets('the reach is known while a unit waits for its move', (
    tester,
  ) async {
    final map = await open(tester, army: true);
    final unit = map.controller.selected!;
    final reach = map.controller.reach!;
    expect(reach.now, isNotEmpty);
    expect(
      reach.now.every(
        (p) => map.controller.view.grid.distance(p, unit.pos) == 1,
      ),
      isTrue,
    );
    map.controller.choosePatrol();
    expect(map.controller.reach!.now, reach.now);
    map.controller.chooseRoad();
    expect(map.controller.reach, isNull);
    map.controller.cancelMode();
    map.controller.select(null);
    expect(map.controller.reach, isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('signs replace the flags and change the colours', (tester) async {
    final before = colorOf(1);
    await open(tester);
    expect(find.byIcon(Icons.flag), findsOneWidget);
    settings.toggle(Setting.signs);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.flag), findsNothing);
    expect(find.byType(PlayerFlag), findsOneWidget);
    expect(colorOf(1), isNot(before));
    expect(onPlayer(colorOf(2)), navy);
    expect(onPlayer(colorOf(3)), paper);
  });

  test('settings are kept', () async {
    final storage = MemoryStorage();
    final first = AppSettings(storage);
    await first.ready;
    first
      ..toggle(Setting.signs)
      ..toggle(Setting.reach);
    await Future<void>.delayed(Duration.zero);
    final second = AppSettings(storage);
    await second.ready;
    expect(second[Setting.signs], isTrue);
    expect(second[Setting.reach], isFalse);
    expect(second[Setting.odds], isTrue);
  });
}
