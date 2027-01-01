import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/client.dart';
import 'package:empire_server/empire_server.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';
import 'package:turn_frame_server/turn_frame_server.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('empire'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<ServerApi> start({
    bool localPush = true,
    void Function(EmpireServer server)? onStart,
  }) async {
    final server = await EmpireServer.start(
      ServerConfig(
        port: 0,
        database: '${folder.path}/fogfront.db',
        localPush: localPush,
      ),
    );
    onStart?.call(server);
    addTearDown(server.stop);
    final api = ServerApi(Uri.parse('http://127.0.0.1:${server.port}/'));
    addTearDown(api.close);
    return api;
  }

  /// A push service that answers with [status].
  Future<(String, List<String>)> service({int status = 201}) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => http.close(force: true));
    final got = <String>[];
    http.listen((r) async {
      final body = await utf8.decoder.bind(r).join();
      got.add('${r.uri.path} $body ${r.headers.value('ttl')}');
      r.response.statusCode = status;
      await r.response.close();
    });
    return ('http://127.0.0.1:${http.port}', got);
  }

  /// As the Android part of the app does it.
  Future<int> register(
    ServerApi api,
    List<String> tickets,
    String? address,
  ) async {
    final client = HttpClient();
    try {
      final r = await client.postUrl(api.server.resolve('api/notify'));
      r.write(
        jsonEncode({
          'version': protocolVersion,
          'tickets': tickets,
          'address': address,
        }),
      );
      return (await r.close()).statusCode;
    } finally {
      client.close(force: true);
    }
  }

  /// Tickets of Anna and Ben, before the game has started.
  Future<(String, String)> lobby(ServerApi api) async {
    final anna = await api.create(
      const GameRequest(
        name: 'Anna',
        others: [SeatKind.open, SeatKind.open],
        width: 30,
        height: 24,
        landPercent: 50,
        skipIdle: false,
        limitSeconds: null,
        password: '',
      ),
    );
    final code = (await api.status([anna])).single!.code!;
    return (anna, await api.join(code, 'Ben'));
  }

  Future<void> endTurn(ServerApi api, String ticket) async {
    final c = GameConnection(api.server, ticket);
    await c.messages.firstWhere((m) => m is StateMessage && m.view.isMyTurn);
    expect(await c.send(const EndTurn()), isNull);
    await c.close();
  }

  Future<void> until(bool Function() done) async {
    for (var i = 0; !done() && i < 200; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(done(), isTrue);
  }

  test('whoever is up is woken, and nobody else', () async {
    final api = await start();
    final (address, got) = await service();
    final (anna, ben) = await lobby(api);
    expect(await register(api, [anna], '$address/anna'), 200);
    expect(await register(api, [ben, 'unknown'], '$address/ben'), 200);
    await api.start(anna);
    // Both have to know that the game has started.
    await until(() => got.length > 1);
    // The message is the same for everyone and says nothing.
    expect(got..sort(), ['/anna 1 86400', '/ben 1 86400']);
    got.clear();
    await endTurn(api, anna);
    await until(() => got.isNotEmpty);
    await endTurn(api, ben);
    await until(() => got.length > 1);
    expect(got, ['/ben 1 86400', '/anna 1 86400']);
    got.clear();

    expect(await register(api, [ben], null), 200);
    await endTurn(api, anna);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(got, isEmpty);
  });

  test('the creator is told when somebody joins', () async {
    final api = await start();
    final (address, got) = await service();
    final (anna, ben) = await lobby(api);
    await register(api, [anna], '$address/anna');
    await register(api, [ben], '$address/ben');
    await api.leave(ben);
    final code = (await api.status([anna])).single!.code!;
    await api.join(code, 'Cem');
    await until(() => got.isNotEmpty);
    expect(got, ['/anna 1 86400']);
  });

  test('nobody is forgotten because of a restart', () async {
    late EmpireServer server;
    var api = await start(onStart: (s) => server = s);
    final (anna, _) = await lobby(api);
    // Cannot be reached at first.
    await register(api, [anna], 'http://127.0.0.1:1/');
    final code = (await api.status([anna])).single!.code!;
    await api.join(code, 'Cem');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await server.stop();
    final (address, got) = await service();
    sqlite3.open('${folder.path}/fogfront.db')
      ..execute('UPDATE tickets SET push = ? WHERE push IS NOT NULL', [
        '$address/anna',
      ])
      ..close();
    api = await start(onStart: (s) => server = s);
    await until(() => got.isNotEmpty);
    // Told now, so it is not repeated.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await server.stop();
    await start();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(got, ['/anna 1 86400']);
  });

  test('an address that is gone is forgotten', () async {
    final api = await start();
    final (address, got) = await service(status: 410);
    final (anna, ben) = await lobby(api);
    await register(api, [anna], address);
    await api.start(anna);
    await until(() => got.length == 1);
    await endTurn(api, anna);
    await endTurn(api, ben);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(got, hasLength(1));
  });

  test('apps are told what is new, and older ones the whole status', () async {
    final api = await start();
    final (anna, ben) = await lobby(api);
    Future<Map<String, dynamic>?> news(String ticket) async =>
        ((await api.post('news', {
                  'tickets': [ticket, 'x' * 32],
                }))['games']
                as List)
            .cast<Map<String, dynamic>?>()
            .first;

    final waiting = (await news(anna))!;
    expect(waiting['phase'], 'lobby');
    expect(waiting['creator'], isTrue);
    expect(waiting['people'], hasLength(2));
    await api.start(anna);
    final mine = (await news(anna))!, theirs = (await news(ben))!;
    expect((mine['phase'], mine['needsMe']), ('running', true));
    expect((theirs['creator'], theirs['needsMe']), (false, false));
    final round = mine['round'];
    await endTurn(api, anna);
    expect((await news(anna))!['needsMe'], isFalse);
    expect((await news(ben))!['needsMe'], isTrue);
    expect(round, (await api.status([anna])).single!.turn);
    expect(await news('y' * 32), isNull);
  });

  test('the server is not sent into its own network', () async {
    final api = await start(localPush: false);
    final (address, got) = await service();
    final (anna, _) = await lobby(api);
    expect(await register(api, [anna], address), 400);
    expect(await register(api, [anna], 'https://u:p@example.org/'), 400);
    expect(await register(api, [anna], 'file:///etc/passwd'), 400);
    expect(await register(api, [anna], 'https://localhost/x'), 200);
    await expectLater(
      Pusher().wake(address.replaceFirst('127.0.0.1', 'localhost')),
      throwsA(isA<SocketException>()),
    );
    // The game goes on even if nobody can be reached.
    await api.start(anna);
    await endTurn(api, anna);
    expect(got, isEmpty);

    for (final (text, public) in [
      ('8.8.8.8', true),
      ('172.32.0.1', true),
      ('100.63.0.1', true),
      ('2a00:1450:4001::1', true),
      ('127.0.0.1', false),
      ('10.1.2.3', false),
      ('172.31.0.1', false),
      ('192.168.1.1', false),
      ('169.254.169.254', false),
      ('100.64.0.1', false),
      ('0.0.0.0', false),
      ('224.0.0.1', false),
      ('::1', false),
      ('::', false),
      ('::ffff:127.0.0.1', false),
      ('64:ff9b::7f00:1', false),
      ('64:ff9b::808:808', true),
      ('2002:7f00:1::', false),
      ('fd00::1', false),
      ('fe80::1', false),
    ]) {
      expect(isPublic(InternetAddress(text)), public, reason: text);
    }
  });

  test('databases of older versions are brought up to date', () async {
    sqlite3.open('${folder.path}/fogfront.db')
      ..execute('''
        CREATE TABLE games (id INTEGER PRIMARY KEY AUTOINCREMENT,
          status TEXT NOT NULL, code TEXT UNIQUE, request TEXT NOT NULL,
          seats TEXT NOT NULL, state TEXT, deadline INTEGER,
          updated INTEGER NOT NULL);
        CREATE TABLE tickets (hash TEXT PRIMARY KEY,
          game INTEGER NOT NULL REFERENCES games (id) ON DELETE CASCADE,
          seat INTEGER NOT NULL, UNIQUE (game, seat)) WITHOUT ROWID;
        PRAGMA user_version = 1;
      ''')
      ..close();
    final api = await start();
    final (anna, _) = await lobby(api);
    expect(await register(api, [anna], 'http://127.0.0.1:1/'), 200);
  });
}
