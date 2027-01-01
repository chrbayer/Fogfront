import 'package:empire_app/frame.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/online/online_game_screen.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  const channel = MethodChannel('turn_frame/alerts');
  final server = Uri.parse('http://127.0.0.1:1/');
  final ticket = OnlineTicket(server, 'a' * 32, names: const ['Anna', 'Ben']);
  final calls = <MethodCall>[];
  var enabled = false, decided = false, permitted = true;
  String? service;

  Map<String, Object?> state() => {
    'decided': decided,
    'enabled': enabled,
    'permitted': permitted,
    'service': service,
  };

  /// Stands for the Android part.
  void answer(WidgetTester tester) {
    calls.clear();
    enabled = decided = false;
    permitted = true;
    service = null;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      switch (call.method) {
        case 'enable' || 'disable':
          decided = true;
          enabled = call.method == 'enable' && permitted;
          return state();
        case 'state':
          return state();
      }
      return null;
    });
  }

  testWidgets('permission is asked for with the first game only', (
    tester,
  ) async {
    answer(tester);
    final store = OnlineStore(
      MemoryStorage(),
      alerts: TurnAlerts(version: protocolVersion, scheme: appScheme),
    );
    await tester.pumpAndSettle();
    expect(calls.map((c) => c.method), isNot(contains('enable')));
    await store.add(ticket);
    await tester.pumpAndSettle();
    expect(calls.where((c) => c.method == 'enable'), hasLength(1));
    final games = calls.lastWhere((c) => c.method == 'games').arguments as Map;
    expect(games['games'], [
      {
        'server': '$server',
        'ticket': ticket.ticket,
        'link': '${GameLink.ticket(server, ticket.ticket).appUri(appScheme)}',
      },
    ]);
    await store.alerts!.disable();
    await store.add(OnlineTicket(server, 'b' * 32));
    await tester.pumpAndSettle();
    expect(calls.where((c) => c.method == 'enable'), hasLength(1));
  });

  testWidgets('the start page shows and changes the setting', (tester) async {
    answer(tester);
    tester.view
      ..physicalSize = const Size(360, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = OnlineStore(
      MemoryStorage(),
      alerts: TurnAlerts(version: protocolVersion, scheme: appScheme),
    );
    await store.add(ticket);
    await tester.pumpWidget(
      EmpireApp(
        store: SaveStore(MemoryStorage()),
        online: store,
        locale: const Locale('de'),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('etwa alle 15 Minuten'), findsOneWidget);
    service = 'ntfy';
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall('changed', state())),
      (_) {},
    );
    await tester.pump();
    expect(find.textContaining('Sofort über ntfy'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump(const Duration(seconds: 1));
    expect(enabled, isFalse);
    expect(find.textContaining('Sofort über'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a notification opens its game without asking', (tester) async {
    answer(tester);
    final store = OnlineStore(
      MemoryStorage(),
      alerts: TurnAlerts(version: protocolVersion, scheme: appScheme),
    );
    await store.add(ticket);
    await tester.pumpWidget(
      EmpireApp(store: SaveStore(MemoryStorage()), online: store),
    );
    await tester.pump();
    await tester.binding.handlePushRoute(
      'fogfront://open/ticket/${ticket.ticket}?server=http%3A%2F%2F127.0.0.1%3A1%2F',
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(OnlineGameScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
  });
}
