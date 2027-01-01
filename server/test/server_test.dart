import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/client.dart';
import 'package:empire_server/empire_server.dart';
import 'package:empire_server/src/legal.dart';
import 'package:empire_server/src/limiter.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

/// A player with a connection, as the app would have.
class Player {
  Player(Uri server, this.ticket)
    : connection = GameConnection(
        server,
        ticket,
        retryAfter: const Duration(milliseconds: 20),
      ) {
    connection.messages.listen((m) {
      switch (m) {
        case InfoMessage():
          info = m.info;
        case StateMessage():
          info = m.info;
          state = m;
        case _:
      }
      _changed.add(null);
    });
    connection.changes.listen((_) => _changed.add(null));
    addTearDown(connection.close);
  }

  final String ticket;
  final GameConnection connection;
  final _changed = StreamController<void>.broadcast();
  GameInfo? info;
  StateMessage? state;

  PlayerView get view => state!.view;

  Future<void> until(bool Function() condition) async {
    final limit = DateTime.now().add(const Duration(seconds: 10));
    while (!condition()) {
      final left = limit.difference(DateTime.now());
      await _changed.stream.first.timeout(left);
    }
  }

  Future<void> untilMyTurn() =>
      until(() => state != null && (view.isMyTurn || view.winner != null));

  /// Gives every idle city and unit something to do and ends the turn.
  Future<void> playTurn() async {
    await untilMyTurn();
    for (final c in view.ownCities.values.toList()) {
      if (c.production == null) {
        await connection.send(SetProduction(c.pos, UnitType.army));
      }
    }
    for (final u in view.units.values.toList()) {
      if (u.order == null) {
        await connection.send(SetOrder(u.id, const Explore()));
      }
    }
    expect(await connection.send(const EndTurn()), isNull);
  }
}

void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('empire'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<(EmpireServer, ServerApi)> start({
    String password = '',
    int maxGames = 200,
    String? web,
    Operator? operator,
    int port = 0,
    Duration grace = const Duration(hours: 1),
  }) async {
    final server = await EmpireServer.start(
      ServerConfig(
        port: port,
        database: '${folder.path}/fogfront.db',
        password: password,
        maxGames: maxGames,
        web: web,
        operator: operator,
        graceAfterStart: grace,
      ),
    );
    addTearDown(server.stop);
    final api = ServerApi(Uri.parse('http://127.0.0.1:${server.port}/'));
    addTearDown(api.close);
    return (server, api);
  }

  GameRequest request({
    List<SeatKind> others = const [SeatKind.open],
    int? limit,
    String password = '',
    List<Efficiency> efficiencies = const [],
    Sight sight = Sight.fog,
  }) => GameRequest(
    name: 'Anna',
    others: others,
    width: 30,
    height: 24,
    landPercent: 50,
    skipIdle: false,
    limitSeconds: limit,
    password: password,
    efficiencies: efficiencies,
    sight: sight,
  );

  Future<(int, String)> get(Uri address) async {
    final client = HttpClient();
    try {
      final response = await (await client.getUrl(address)).close();
      return (response.statusCode, await utf8.decodeStream(response));
    } finally {
      client.close();
    }
  }

  Matcher refuses(ServerError error) =>
      throwsA(isA<ServerException>().having((e) => e.error, 'error', error));

  Future<GameInfo?> info(ServerApi api, String ticket) async =>
      (await api.status([ticket])).single;

  /// A running game of two humans.
  Future<(Player, Player)> pair(ServerApi api, {int? limit}) async {
    final anna = Player(api.server, await api.create(request(limit: limit)));
    await anna.until(() => anna.info != null);
    final ben = Player(api.server, await api.join(anna.info!.code!, 'Ben'));
    await anna.untilMyTurn();
    await ben.until(() => ben.state != null);
    return (anna, ben);
  }

  test('efficiencies go from the creator to every player', () async {
    final (_, api) = await start();
    const uneven = [Efficiency(combat: 80), Efficiency(production: 100)];
    final anna = Player(
      api.server,
      await api.create(request(efficiencies: uneven)),
    );
    await anna.until(() => anna.info != null);
    final ben = Player(api.server, await api.join(anna.info!.code!, 'Ben'));
    await ben.until(() => ben.state != null);
    final known = ben.state!.view.efficiencies;
    expect(
      [for (final e in known) (e.production, e.combat)],
      [(50, 80), (100, 50)],
    );
    for (final bad in [
      const [Efficiency(combat: 101)],
      List.filled(3, const Efficiency()),
    ]) {
      await expectLater(
        api.create(request(efficiencies: bad)),
        refuses(ServerError.badRequest),
      );
    }
  });

  test('a game starts as soon as everyone has joined', () async {
    final (_, api) = await start();
    final ticket = await api.create(
      request(others: [SeatKind.open, SeatKind.easy, SeatKind.open]),
    );
    final lobby = (await info(api, ticket))!;
    expect(lobby.status, GameStatus.lobby);
    expect(lobby.code, matches(RegExp(r'^[A-Z2-9]{6}$')));

    final ben = await api.join(lobby.code!.toLowerCase(), ' Ben ');
    expect((await info(api, ben))!.names, ['Anna', 'Ben', 'Computer 3', '']);
    final cleo = await api.join(lobby.code!, 'Cleo');
    final running = (await info(api, cleo))!;
    expect(running.status, GameStatus.running);
    expect(running.code, isNull);
    expect(running.seat, 3);
    expect({ticket, ben, cleo}, hasLength(3));
    await expectLater(
      api.join(lobby.code!, 'Dora'),
      refuses(ServerError.unknownCode),
    );
  });

  test('computers take open seats if the creator starts early', () async {
    final (_, api) = await start();
    final ticket = await api.create(
      request(others: [SeatKind.open, SeatKind.open]),
    );
    final code = (await info(api, ticket))!.code!;
    final ben = await api.join(code, 'Ben');
    await expectLater(api.start(ben), refuses(ServerError.notAllowed));
    await api.start(ticket);
    final running = (await info(api, ticket))!;
    expect(running.seats.last.kind, SeatKind.normal);
    expect(running.names, ['Anna', 'Ben', 'Computer 3']);
    await expectLater(api.start(ticket), refuses(ServerError.tooLate));
    await expectLater(api.leave(ben), refuses(ServerError.tooLate));
  });

  test('players may leave before the start', () async {
    final (_, api) = await start();
    final ticket = await api.create(
      request(others: [SeatKind.open, SeatKind.open]),
    );
    final code = (await info(api, ticket))!.code!;
    final ben = await api.join(code, 'Ben');
    await api.leave(ben);
    expect(await info(api, ben), isNull);
    expect((await info(api, ticket))!.seats[1].kind, SeatKind.open);
    await api.leave(ticket);
    expect(await info(api, ticket), isNull);
    await expectLater(api.join(code, 'Ben'), refuses(ServerError.unknownCode));
  });

  group('open games', () {
    const forAll = SeatKind.forAll, open = SeatKind.open;

    Future<List<SeatKind>> kinds(ServerApi api, String ticket) async => [
      for (final s in (await info(api, ticket))!.seats) s.kind,
    ];

    test('are listed without names and codes', () async {
      final (_, api) = await start();
      final secret = await api.create(request());
      expect(await api.openGames(), isEmpty);
      final anna = await api.create(
        request(
          others: [forAll, open, SeatKind.easy],
          limit: 3600,
          sight: Sight.map,
          efficiencies: const [Efficiency(production: 80)],
        ),
      );
      final game = (await api.openGames()).single;
      expect(game.seats, [SeatKind.human, forAll, open, SeatKind.easy]);
      expect(game.freeSeats, 1);
      expect((game.width, game.height, game.landPercent), (30, 24, 50));
      expect((game.limitSeconds, game.sight), (3600, Sight.map));
      expect(game.efficiencies.single.production, 80);

      final client = HttpClient();
      addTearDown(() => client.close(force: true));
      final asked = await client.postUrl(api.server.resolve('api/open'))
        ..write(jsonEncode({'version': protocolVersion}));
      final text = await utf8.decodeStream(await asked.close());
      expect(text, isNot(contains('Anna')));
      for (final ticket in [secret, anna]) {
        expect(text, isNot(contains(ticket)));
        expect(text, isNot(contains((await info(api, ticket))!.code!)));
      }
      // What is in the list is no code either.
      await expectLater(
        api.join(game.id, 'Eve'),
        refuses(ServerError.unknownCode),
      );
    });

    test('keep the seats of invited friends', () async {
      final (_, api) = await start();
      final anna = await api.create(request(others: [forAll, open, forAll]));
      final code = (await info(api, anna))!.code!;
      final id = (await api.openGames()).single.id;
      final eve = await api.joinOpen(id, 'Eve');
      expect((await info(api, eve))!.seat, 1);
      // Whoever leaves makes room for the same people as before.
      await api.leave(eve);
      expect(await kinds(api, anna), [SeatKind.human, forAll, open, forAll]);
      await api.joinOpen(id, 'Eve');
      await api.joinOpen(id, 'Finn');
      expect(await api.openGames(), isEmpty);
      await expectLater(api.joinOpen(id, 'Gus'), refuses(ServerError.tooLate));
      expect((await info(api, anna))!.status, GameStatus.lobby);
      final ben = await api.join(code, 'Ben');
      final running = (await info(api, ben))!;
      expect(running.seat, 2);
      expect(running.status, GameStatus.running);
      expect(running.names, ['Anna', 'Eve', 'Ben', 'Finn']);
      await expectLater(api.joinOpen(id, 'Gus'), refuses(ServerError.tooLate));
    });

    test('also let in friends once their seats are taken', () async {
      final (_, api) = await start();
      final anna = await api.create(request(others: [forAll, open]));
      final code = (await info(api, anna))!.code!;
      expect((await info(api, await api.join(code, 'Ben')))!.seat, 2);
      expect((await info(api, await api.join(code, 'Cem')))!.seat, 1);
    });

    test('disappear with their creator', () async {
      final (_, api) = await start();
      final anna = await api.create(request(others: [forAll]));
      final id = (await api.openGames()).single.id;
      await api.leave(anna);
      expect(await api.openGames(), isEmpty);
      await expectLater(api.joinOpen(id, 'Eve'), refuses(ServerError.tooLate));
    });

    test('and their codes are deleted if nobody touches them', () async {
      var (server, api) = await start();
      final anna = await api.create(request(others: [forAll, forAll]));
      final fresh = await api.create(request(others: [forAll]));
      final code = (await info(api, anna))!.code!;
      final port = server.port;
      await server.stop();
      final old = DateTime.now().subtract(const Duration(days: 8));
      sqlite3.open('${folder.path}/fogfront.db')
        ..execute('UPDATE games SET updated = ? WHERE id = 1', [
          old.millisecondsSinceEpoch,
        ])
        ..close();
      (server, api) = await start(port: port);
      while (await info(api, anna) != null) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(await api.openGames(), hasLength(1));
      expect(await info(api, fresh), isNotNull);
      await expectLater(
        api.join(code, 'Ben'),
        refuses(ServerError.unknownCode),
      );
    });

    test('survive restarts at every step up to the start', () async {
      var (server, api) = await start();
      final port = server.port;
      Future<void> restart() async {
        await server.stop();
        (server, api) = await start(port: port);
      }

      final anna = await api.create(request(others: [forAll, open]));
      final code = (await info(api, anna))!.code!;
      final id = (await api.openGames()).single.id;
      await restart();
      expect((await api.openGames()).single.id, id);
      expect(await kinds(api, anna), [SeatKind.human, forAll, open]);

      final eve = await api.joinOpen(id, 'Eve');
      await restart();
      expect(await api.openGames(), isEmpty);
      expect((await info(api, eve))!.names, ['Anna', 'Eve', '']);
      expect((await info(api, anna))!.code, code);

      await api.leave(eve);
      await restart();
      expect((await api.openGames()).single.id, id);
      final finn = await api.joinOpen(id, 'Finn');

      // Down between the last player and the start of the game.
      await api.join(code, 'Ben');
      await server.stop();
      sqlite3.open('${folder.path}/fogfront.db')
        ..execute(
          "UPDATE games SET status = 'lobby', state = NULL, code = 'ABCDEF'",
        )
        ..execute('DELETE FROM frames')
        ..close();
      (server, api) = await start(port: port);
      while ((await info(api, finn))!.status != GameStatus.running) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect((await info(api, anna))!.code, isNull);
    });

    test('are joined while the server restarts, and only once', () async {
      final (server, api) = await start();
      final anna = await api.create(request(others: [forAll, forAll]));
      final id = (await api.openGames()).single.id;
      final port = server.port;
      await server.stop();
      final eve = api.joinOpen(id, 'Eve');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await start(port: port);
      expect((await info(api, await eve))!.seat, 1);

      // The answer was lost, so the app asks once more.
      Future<String> again() async {
        final client = HttpClient();
        try {
          final asked = await client.postUrl(api.server.resolve('api/joinOpen'))
            ..write(
              jsonEncode({
                'version': protocolVersion,
                'id': id,
                'name': 'Eve',
                'ticket': await eve,
              }),
            );
          return await utf8.decodeStream(await asked.close());
        } finally {
          client.close();
        }
      }

      expect(await again(), jsonEncode({'ticket': await eve}));
      expect((await info(api, anna))!.names, ['Anna', 'Eve', '']);
    });
  });

  test('two players take turns and see only their own side', () async {
    final (_, api) = await start();
    final (anna, ben) = await pair(api);
    expect(ben.view.isMyTurn, isFalse);
    expect(await ben.connection.send(const EndTurn()), Violation.notYourTurn);
    final theirs = ben.view.ownCities.keys.single;
    expect(anna.view.ownCities.keys, isNot(contains(theirs)));
    expect(anna.view.terrain, contains(null));
    expect(
      await anna.connection.send(SetProduction(theirs, UnitType.army)),
      Violation.unknownCity,
    );
    for (var i = 0; i < 12; i++) {
      await anna.playTurn();
      await ben.playTurn();
    }
    await anna.untilMyTurn();
    expect(anna.view.turn, 13);
    expect(anna.view.units, isNotEmpty);
    expect(ben.view.units.values.every((u) => u.owner == 1), isTrue);
  });

  test('a report covers everything since the end of the last turn', () async {
    final (_, api) = await start();
    final (anna, ben) = await pair(api);
    while (anna.state!.report.whereType<UnitBuilt>().isEmpty) {
      await anna.playTurn();
      await ben.playTurn();
      await anna.untilMyTurn();
      expect(anna.view.turn, lessThan(12));
    }
    // It is still there on another device, and gone after the turn.
    final other = Player(api.server, anna.ticket);
    await other.until(() => other.state != null);
    expect(other.state!.report.whereType<UnitBuilt>(), hasLength(1));
    await anna.until(() => anna.connection.error != null);
    expect(anna.connection.error, ServerError.replaced);
    await other.playTurn();
    await other.until(() => !other.view.isMyTurn);
    expect(other.state!.report.whereType<UnitBuilt>(), isEmpty);
  });

  test('computers move by themselves', () async {
    final (_, api) = await start();
    final ticket = await api.create(
      request(others: [SeatKind.easy, SeatKind.normal]),
    );
    await api.start(ticket);
    final anna = Player(api.server, ticket);
    for (var i = 1; i <= 20; i++) {
      await anna.until(() => anna.state != null && anna.view.turn == i);
      await anna.playTurn();
    }
  });

  test('resigning ends the game for both', () async {
    final (_, api) = await start();
    final (anna, ben) = await pair(api);
    // Allowed outside the own turn as well.
    expect(await ben.connection.send(const Resign()), isNull);
    await anna.until(() => anna.info!.status == GameStatus.finished);
    expect(anna.view.winner, 0);
    await ben.until(() => ben.info!.status == GameStatus.finished);
    expect(ben.view.alive, [true, false]);
  });

  test('a game survives a restart with every single command', () async {
    final (server, api) = await start();
    final (anna, ben) = await pair(api);
    final city = anna.view.ownCities.keys.single;
    await anna.connection.send(SetProduction(city, UnitType.fighter));
    final port = server.port;
    await server.stop();
    await anna.until(() => !anna.connection.online);
    // Given while the server is away, carried out later.
    final pending = anna.connection.send(const EndTurn());
    await start(port: port);
    expect(await pending, isNull);
    await ben.untilMyTurn();
    await anna.until(() => anna.connection.online && !anna.view.isMyTurn);
    expect(anna.view.ownCities[city]!.production, UnitType.fighter);
  });

  test('only the last human can take a game home', () async {
    final (_, api) = await start();
    final (anna, ben) = await pair(api);
    await anna.playTurn();
    for (final p in [anna, ben]) {
      await expectLater(
        api.takeHome(p.ticket),
        refuses(ServerError.notAllowed),
      );
    }
    await expectLater(
      api.takeHome('x' * 32),
      refuses(ServerError.unknownTicket),
    );

    // Alone against computers there is nobody to betray.
    final cleo = Player(
      api.server,
      await api.create(
        request(others: const [SeatKind.hard], sight: Sight.map),
      ),
    );
    await cleo.until(() => cleo.info != null);
    if (cleo.state == null) await api.start(cleo.ticket);
    await cleo.untilMyTurn();
    expect(cleo.view.terrain, isNot(contains(null)));
    await cleo.playTurn();
    await cleo.untilMyTurn();
    final (:state, :places) = await api.takeHome(cleo.ticket);
    expect(places, isEmpty);
    expect(state.turn, cleo.view.turn);
    expect(state.sight, Sight.map);
    expect(state.history, isNotEmpty);
    expect(state.unitsOf(0).map((u) => u.id), cleo.view.units.keys);
    // It is still there and goes on.
    expect(await cleo.connection.send(const Resign()), isNull);
    await cleo.until(() => cleo.info!.status == GameStatus.finished);
    await expectLater(
      api.takeHome(cleo.ticket),
      refuses(ServerError.notAllowed),
    );
  });

  group('maps drawn by players', () {
    // One long island with a city for each, and two that nobody has found.
    StartMap map({int cities = 0}) => StartMap(
      width: 40,
      height: 12,
      cells: [
        for (var y = 0; y < 12; y++)
          for (var x = 0; x < 40; x++)
            switch ((x, y)) {
              (3, 5) => '0',
              (36, 5) => '1',
              (20, 5) || (24, 6) => '*',
              _ when y > 8 && y * 40 + x < 360 + cities => '*',
              _ when y > 2 && y < 9 && x > 1 && x < 38 => '#',
              _ => '.',
            },
      ],
      rules: RuleSet.advanced,
      sight: Sight.fog,
      name: 'Lange Insel',
      names: const {
        203: 'Westhafen',
        236: 'Osthafen',
        220: 'Mittelstadt',
        264: 'Verstecken',
      },
      units: const [StartUnit(1, UnitType.tank, 235)],
    );

    GameRequest on(StartMap map, [List<SeatKind> others = const [.open]]) =>
        GameRequest.on(
          map,
          name: 'Anna',
          others: others,
          skipIdle: false,
          limitSeconds: null,
        );

    test(
      'are played on by all, and only names of found places are told',
      () async {
        var (server, api) = await start();
        final ticket = await api.create(on(map()));
        final lobby = (await info(api, ticket))!;
        expect(lobby.map!.name, 'Lange Insel');
        expect((lobby.map!.width, lobby.map!.height), (40, 12));
        expect(lobby.rules, RuleSet.advanced);
        // The map has to be there after a restart.
        await server.stop();
        (server, api) = await start();
        final second = await api.join(lobby.code!, 'Ben');
        var anna = Player(api.server, ticket), ben = Player(api.server, second);
        await anna.untilMyTurn();
        await ben.until(() => ben.state != null);
        expect(anna.view.ownCities.keys, [203]);
        expect(ben.view.ownCities.keys, [236]);
        expect(ben.view.units.values.single.type, UnitType.tank);
        expect(anna.state!.places, {203: 'Westhafen'});
        expect(ben.state!.places, {236: 'Osthafen'});
        expect(jsonEncode(anna.state!.toJson()), isNot(contains('Osthafen')));
        expect(jsonEncode(anna.state!.toJson()), isNot(contains('Verstecken')));

        await server.stop();
        (server, api) = await start();
        anna = Player(api.server, ticket);
        ben = Player(api.server, second);
        await anna.untilMyTurn();
        expect(anna.state!.places, {203: 'Westhafen'});
        // Once there is nothing to hide any more, all of them are told.
        expect(await anna.connection.send(const Resign()), isNull);
        await ben.until(() => ben.info?.status == GameStatus.finished);
        expect(ben.state!.places, hasLength(4));
      },
    );

    test('are taken home with the names', () async {
      final (_, api) = await start();
      final anna = Player(
        api.server,
        await api.create(on(map(), const [SeatKind.easy])),
      );
      await api.start(anna.ticket).catchError((_) {});
      await anna.untilMyTurn();
      final (:state, :places) = await api.takeHome(anna.ticket);
      expect(state.grid.width, 40);
      expect(places[264], 'Verstecken');
    });

    test('show strangers nothing that somebody has written', () async {
      final (_, api) = await start();
      final ticket = await api.create(on(map(), const [SeatKind.forAll]));
      final game = (await api.openGames()).single;
      expect(game.isDrawn, isTrue);
      expect((game.width, game.height), (40, 12));
      expect((await info(api, ticket))!.map!.name, '');
      await api.joinOpen(game.id, 'Eve');
      final anna = Player(api.server, ticket);
      await anna.untilMyTurn();
      expect(anna.state!.places, isEmpty);
    });

    test('are refused if they do not fit', () async {
      final (_, api) = await start();
      for (final bad in [
        on(map(), const [SeatKind.open, SeatKind.open]),
        on(map(), const [SeatKind.human]),
        on(
          StartMap(
            width: 40,
            height: 12,
            cells: List.filled(480, '#')..[0] = '0',
            rules: RuleSet.standard,
            sight: Sight.fog,
          ),
        ),
        on(
          StartMap(
            width: 40,
            height: 12,
            cells: List.filled(480, '*')
              ..[0] = '0'
              ..[9] = '1',
            rules: RuleSet.standard,
            sight: Sight.fog,
          ),
        ),
      ]) {
        await expectLater(api.create(bad), refuses(ServerError.badRequest));
      }
      expect(await api.openGames(), isEmpty);
    });

    test('of the largest size fit into a request', () async {
      final (_, api) = await start();
      // Hardly two fields alike, with names for as many cities as allowed.
      final large = StartMap(
        width: 100,
        height: 80,
        cells: [
          for (var i = 0; i < 8000; i++)
            switch (i) {
              0 => '0',
              7999 => '1',
              _ when i % 33 == 0 => '*',
              _ => i.isEven ? '#' : 'd',
            },
        ],
        rules: RuleSet.advanced,
        sight: Sight.all,
        names: {for (var i = 33; i < 7999; i += 33) i: 'ß' * StartMap.maxName},
        roads: {
          for (var i = 1; i < 7999; i++)
            if (i % 33 > 0) i,
        },
      );
      expect(large.isTooFull, isFalse);
      final ticket = await api.create(on(large, const [SeatKind.easy]));
      expect((await info(api, ticket))!.map!.width, 100);
    });
  });

  group('works passed on by link', () {
    Map<String, dynamic> work({String name = 'Insel', String kind = 'map'}) => {
      'fogfrontWork': 1,
      'id': 'abcdefgh',
      'kind': kind,
      'name': '',
      'drafts': [
        {
          'id': 'ijklmnop',
          'name': name,
          'width': 12,
          'height': 10,
          'map': 'AB118.',
          'rules': 'basic-1',
          'before': 'Es war einmal \u001b[31m',
          'units': [
            {
              'at': [1, 1],
              'type': 'army',
            },
          ],
        },
      ],
    };

    test(
      'can be opened, replaced and taken away, also after a restart',
      () async {
        var (server, api) = await start();
        final key = ServerApi.newKey();
        final code = await api.publish(work(), key);
        expect(WorkLink.isCode(code), isTrue);
        expect(await api.work(code), work());
        // The same once more, as after an answer that got lost.
        expect(await api.publish(work(), key), code);
        await server.stop();
        (server, api) = await start();
        expect(await api.publish(work(name: 'Neu'), key), code);
        expect(await api.work(code), work(name: 'Neu'));
        final other = await api.publish(work(), ServerApi.newKey());
        expect(other, isNot(code));
        await expectLater(
          api.unpublish(ServerApi.newKey()),
          refuses(ServerError.unknownWork),
        );
        await api.unpublish(key);
        await expectLater(api.work(code), refuses(ServerError.unknownWork));
        expect(await api.work(other), work());
        // Neither the key nor a code can be read from the file.
        await server.stop();
        final bytes = File('${folder.path}/fogfront.db').readAsBytesSync();
        expect(latin1.decode(bytes), isNot(contains(key)));
      },
    );

    test('are blocked by a report until the operator decides', () async {
      final (_, api) = await start();
      final key = ServerApi.newKey();
      final code = await api.publish(work(), key);
      await api.report(code);
      await expectLater(api.work(code), refuses(ServerError.blocked));
      await expectLater(
        api.publish(work(name: 'Neu'), key),
        refuses(ServerError.blocked),
      );

      final lines = <String>[];
      bool manage(List<String> arguments) => manageWorks(
        '${folder.path}/fogfront.db',
        arguments,
        (line) => lines.add(line),
      );
      expect(manage(['--works']), isTrue);
      expect(lines.first, allOf(contains(code), contains('reported')));
      expect(lines.first, contains('map "Insel"'));
      expect(manage(['--show-work', code]), isTrue);
      expect(lines.join(), contains('Es war einmal'));
      expect(lines.join(), isNot(contains('\u001b')));
      expect(manage(['--allow-work', code]), isTrue);
      expect(await api.work(code), work());
      // That was decided already, but a new version is something new.
      await api.report(code);
      expect(await api.work(code), work());
      await api.publish(work(name: 'Neu'), key);
      await api.report(code);
      await expectLater(api.work(code), refuses(ServerError.blocked));
      expect(manage(['--delete-work', code]), isTrue);
      await expectLater(api.work(code), refuses(ServerError.unknownWork));
      expect(manage(['--delete-work', code]), isFalse);
      expect(manage(['--works', 'x']), isFalse);
    });

    test('are deleted if nobody opens them for a year', () async {
      var (server, api) = await start();
      final old = await api.publish(work(), ServerApi.newKey());
      final used = await api.publish(work(), ServerApi.newKey());
      await server.stop();
      int ago(int days) =>
          DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch;
      sqlite3.open('${folder.path}/fogfront.db')
        ..execute('UPDATE works SET used = ?', [ago(364)])
        ..close();
      (server, api) = await start();
      await api.work(used);
      await server.stop();
      sqlite3.open('${folder.path}/fogfront.db')
        ..execute('UPDATE works SET used = used - ?', [
          const Duration(days: 2).inMilliseconds,
        ])
        ..close();
      (server, api) = await start();
      expect(await api.work(used), work());
      await expectLater(api.work(old), refuses(ServerError.unknownWork));
    });

    test('have to be works, and there is an end to them', () async {
      final (_, api) = await start();
      final draft = (work()['drafts'] as List).single as Map<String, dynamic>;
      for (final bad in [
        <String, dynamic>{},
        {...work(), 'fogfrontWork': 2},
        {...work(), 'kind': 'virus'},
        {...work(), 'drafts': <Object>[]},
        {
          ...work(),
          'drafts': [draft, draft],
        },
        {...work(), 'intro': 'x' * 2000},
        {
          ...work(),
          'drafts': [
            {...draft, 'map': 'AB119.'},
          ],
        },
        {
          ...work(),
          'drafts': [
            {...draft, 'width': 5000},
          ],
        },
        {
          ...work(),
          'drafts': [
            {...draft, 'file': 'x' * 2000},
          ],
        },
      ]) {
        await expectLater(
          api.publish(bad, ServerApi.newKey()),
          refuses(ServerError.badRequest),
          reason: '$bad',
        );
      }
      await expectLater(
        api.publish(work(), 'short'),
        refuses(ServerError.badRequest),
      );
      for (var i = 0; i < 30; i++) {
        await api.publish(work(), ServerApi.newKey());
      }
      await expectLater(
        api.publish(work(), ServerApi.newKey()),
        refuses(ServerError.tooManyAttempts),
      );
      // Nobody can try out codes.
      for (var i = 0; i < 10; i++) {
        await expectLater(
          api.work('A' * WorkLink.codeLength),
          refuses(ServerError.unknownWork),
        );
      }
      await expectLater(
        api.work('A' * WorkLink.codeLength),
        refuses(ServerError.tooManyAttempts),
      );
    });

    test('take a password where games do', () async {
      final (_, api) = await start(password: 'secret');
      final key = ServerApi.newKey();
      await expectLater(
        api.publish(work(), key),
        refuses(ServerError.wrongPassword),
      );
      final code = await api.publish(work(), key, password: 'secret');
      // Opening one is free, like joining a game.
      expect(await api.work(code), work());
    });
  });

  test('the review is only for finished games and survives restarts', () async {
    var (server, api) = await start();
    final (anna, ben) = await pair(api);
    await expectLater(api.review(anna.ticket), refuses(ServerError.notAllowed));
    for (var i = 0; i < 2; i++) {
      await anna.playTurn();
      await ben.playTurn();
    }
    await anna.untilMyTurn();
    final port = server.port;
    await server.stop();
    (server, api) = await start(port: port);
    await anna.until(() => anna.connection.online);
    await anna.playTurn();
    await ben.playTurn();
    await anna.untilMyTurn();
    expect(jsonEncode(anna.state!.toJson()), isNot(contains('history')));
    expect(await anna.connection.send(const Resign()), isNull);
    await ben.until(() => ben.info!.status == GameStatus.finished);
    final review = await api.review(ben.ticket);
    expect([for (final f in review.frames) f.turn], [1, 2, 3, 4, 4]);
    expect(review.frames.last.tallies.first.cities, 0);
    await expectLater(api.review('x' * 32), refuses(ServerError.unknownTicket));
  });

  test('messages reach the others at once and wait for them', () async {
    final (_, api) = await start();
    final (anna, ben) = await pair(api);
    expect(anna.connection.say(Phrase.hello), isTrue);
    await ben.until(() => ben.info!.said.isNotEmpty);
    expect(ben.info!.said.single.toJson(), {
      'nr': 1,
      'seat': 0,
      'phrase': 'hello',
      'turn': 1,
    });
    expect(ben.state!.notices.single.phrase, Phrase.hello);
    await anna.until(() => anna.info!.said.isNotEmpty);
    expect(anna.state!.notices, isEmpty);
    // It stays in the report until the end of the next own turn.
    await anna.playTurn();
    await ben.untilMyTurn();
    expect(ben.state!.notices, hasLength(1));
    await ben.playTurn();
    expect(ben.state!.notices, isEmpty);
    // Nobody can fill the database, and it works after the game as well.
    await anna.untilMyTurn();
    await anna.connection.send(const Resign());
    for (var i = 0; i < 30; i++) {
      anna.connection.say(Phrase.goodGame);
    }
    await ben.until(() => ben.info!.said.last.nr == 31);
    expect(ben.info!.said, hasLength(20));
    expect(
      ben.state!.notices.where((n) => n.kind == NoticeKind.said),
      hasLength(20),
    );
  });

  test('a database from before the history is converted', () async {
    var (server, api) = await start();
    final (anna, ben) = await pair(api);
    await anna.playTurn();
    await ben.playTurn();
    await anna.untilMyTurn();
    final port = server.port;
    await server.stop();
    final db = sqlite3.open('${folder.path}/fogfront.db')
      ..execute('DROP TABLE frames')
      ..execute('ALTER TABLE games DROP COLUMN said')
      ..execute('DROP INDEX games_listing')
      ..execute('ALTER TABLE games DROP COLUMN listing')
      ..execute('ALTER TABLE tickets DROP COLUMN wake')
      ..execute('DROP TABLE works')
      ..execute('PRAGMA user_version = 2');
    db.close();
    (server, api) = await start(port: port);
    await anna.until(() => anna.connection.online);
    await anna.playTurn();
    await ben.playTurn();
    await anna.untilMyTurn();
    await anna.connection.send(const Resign());
    await ben.until(() => ben.info!.status == GameStatus.finished);
    final review = await api.review(ben.ticket);
    expect([for (final f in review.frames) f.turn], [3, 3]);
  });

  test('a repeated command is carried out only once', () async {
    final (_, api) = await start();
    final (anna, ben) = await pair(api);
    await anna.connection.close();
    final socket = await WebSocket.connect(
      '${api.server.resolve('api/play')}'.replaceFirst('http', 'ws'),
    );
    addTearDown(socket.close);
    socket
      ..add(
        '{"t":"hello","version":$protocolVersion,"ticket":"${anna.ticket}"}',
      )
      ..add('{"t":"command","id":"x","command":{"cmd":"endTurn"}}')
      ..add('{"t":"command","id":"x","command":{"cmd":"endTurn"}}');
    final results = await socket
        .where((m) => (m as String).contains('"t":"result"'))
        .take(2)
        .toList();
    expect(results.toSet(), {'{"t":"result","id":"x","violation":null}'});
    await ben.untilMyTurn();
    expect(ben.view.turn, 1);
  });

  test('a beaten computer surrenders, but never for an absent human', () async {
    for (final absent in [false, true]) {
      var (server, api) = await start();
      final port = server.port;
      final anna = Player(
        api.server,
        await api.create(request(others: [SeatKind.normal])),
      );
      await api.start(anna.ticket);
      await anna.untilMyTurn();
      expect(anna.view.surrenderOffers, isEmpty);
      await server.stop();

      // Everything but one city belongs to Anna.
      final db = sqlite3.open('${folder.path}/fogfront.db');
      final row = db.select('SELECT * FROM games ORDER BY id DESC').first;
      final state = jsonDecode(row['state'] as String) as Map<String, dynamic>;
      for (final c in (state['cities'] as List).cast<Map<String, dynamic>>()) {
        if (c['owner'] != 1) c['owner'] = 0;
      }
      final seats = jsonDecode(row['seats'] as String) as List;
      if (absent) {
        (seats[1] as Map<String, dynamic>)
          ..['kind'] = 'human'
          ..['away'] = true;
      }
      db
        ..execute('UPDATE games SET state = ?, seats = ? WHERE id = ?', [
          jsonEncode(state),
          jsonEncode(seats),
          row['id'],
        ])
        ..close();
      (server, _) = await start(port: port);

      await anna.until(() => anna.view.ownCities.length > 2);
      final turn = anna.view.turn;
      await anna.playTurn();
      await anna.until(() => anna.view.turn > turn && anna.view.isMyTurn);
      if (absent) {
        expect(anna.view.surrenderOffers, isEmpty);
      } else {
        expect(anna.view.surrenderOffers, {1});
        expect(anna.state!.report.whereType<SurrenderOffered>(), hasLength(1));
        await anna.connection.send(const AnswerSurrender(true));
        await anna.until(() => anna.view.winner == 0);
      }
      await anna.connection.close();
      await server.stop();
    }
  });

  group('time', () {
    Future<void> expire(EmpireServer server) async {
      // The limit is at least ten seconds; tests move the clock instead.
      final db = sqlite3.open('${folder.path}/fogfront.db');
      db.execute('UPDATE games SET deadline = 1 WHERE deadline IS NOT NULL');
      db.close();
    }

    test('passes only in games with a limit', () async {
      final (_, api) = await start();
      final (anna, _) = await pair(api);
      expect(anna.info!.remainingSeconds, isNull);
      final (cleo, _) = await pair(api, limit: 3600);
      expect(cleo.info!.remainingSeconds, inInclusiveRange(3590, 3600));
    });

    test('runs out, and the computer takes over until the return', () async {
      var (server, api) = await start(grace: Duration.zero);
      final port = server.port;
      final (anna, ben) = await pair(api, limit: 3600);
      await ben.connection.close();
      for (var missed = 1; missed <= 3; missed++) {
        await anna.playTurn();
        await anna.until(() => anna.info!.currentPlayer == 1);
        await server.stop();
        await expire(server);
        (server, _) = await start(port: port, grace: Duration.zero);
        await anna.untilMyTurn();
        await anna.until(() => anna.view.turn == missed + 1);
        expect(anna.info!.seats[1].missed, missed);
        expect(anna.info!.seats[1].away, missed == 3);
        expect(
          anna.state!.notices.map((n) => n.kind),
          contains(NoticeKind.missedTurn),
        );
      }
      // Turns no longer wait for Ben.
      await anna.playTurn();
      await anna.until(() => anna.view.turn == 5 && anna.view.isMyTurn);

      final again = Player(api.server, ben.ticket);
      await again.until(() => again.state != null);
      expect(again.info!.seats[1].away, isTrue);
      again.connection.back();
      await again.until(() => !again.info!.seats[1].away);
      await anna.playTurn();
      await again.untilMyTurn();
      expect(again.view.turn, 5);
    });

    test('a game without anybody present waits', () async {
      var (server, api) = await start(grace: Duration.zero);
      final port = server.port;
      final ticket = await api.create(
        request(others: [SeatKind.normal], limit: 3600),
      );
      await api.start(ticket);
      for (var i = 0; i < 3; i++) {
        await server.stop();
        await expire(server);
        (server, api) = await start(port: port, grace: Duration.zero);
        while ((await info(api, ticket))!.seats[0].missed == i) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
      }
      final waiting = (await info(api, ticket))!;
      expect(waiting.seats[0].away, isTrue);
      expect(waiting.remainingSeconds, isNull);
      expect(waiting.status, GameStatus.running);
      final anna = Player(api.server, ticket);
      await anna.until(() => anna.state != null);
      anna.connection.back();
      await anna.untilMyTurn();
      await anna.until(() => anna.info!.remainingSeconds != null);
    });

    test('is granted after the server was down', () async {
      var (server, api) = await start();
      final port = server.port;
      final (anna, _) = await pair(api, limit: 24 * 3600);
      await server.stop();
      await expire(server);
      (server, api) = await start(port: port);
      final now = (await info(api, anna.ticket))!;
      expect(now.seats[0].missed, 0);
      expect(now.remainingSeconds, greaterThan(3500));
    });
  });

  test('a lost ticket is replaced for all to see', () async {
    final (_, api) = await start();
    final (anna, ben) = await pair(api);
    await expectLater(
      api.replaceTicket(ben.ticket, 0),
      refuses(ServerError.notAllowed),
    );
    await expectLater(
      api.replaceTicket(anna.ticket, 0),
      refuses(ServerError.badRequest),
    );
    final fresh = await api.replaceTicket(anna.ticket, 1);
    await ben.until(() => ben.connection.error != null);
    expect(ben.connection.error, ServerError.unknownTicket);
    final again = Player(api.server, fresh);
    await again.until(() => again.state != null);
    expect(again.view.player, 1);
    for (final p in [anna, again]) {
      await p.until(() => p.state!.notices.isNotEmpty);
      expect(p.state!.notices.single.kind, NoticeKind.newTicket);
      expect(p.state!.notices.single.seat, 1);
    }
  });

  test('tickets are not readable in the database', () async {
    final (server, api) = await start();
    final ticket = await api.create(request());
    await server.stop();
    final bytes = [
      for (final f in folder.listSync().whereType<File>())
        String.fromCharCodes(f.readAsBytesSync()),
    ].join();
    expect(bytes, contains('Anna'));
    expect(bytes, isNot(contains(ticket)));
  });

  group('protection', () {
    test('a password for creating, but not for joining', () async {
      final (_, api) = await start(password: 'secret');
      expect(await api.needsPassword(), isTrue);
      await expectLater(
        api.create(request()),
        refuses(ServerError.wrongPassword),
      );
      final ticket = await api.create(request(password: 'secret'));
      await api.join((await info(api, ticket))!.code!, 'Ben');
    });

    test('nobody can fill the server alone', () async {
      final (_, api) = await start();
      for (var i = 0; i < 20; i++) {
        await api.create(request());
      }
      await expectLater(
        api.create(request()),
        refuses(ServerError.tooManyAttempts),
      );
    });

    test('limits count networks, not single addresses of IPv6', () {
      expect(clientKey('203.0.113.7'), '203.0.113.7');
      expect(clientKey('::ffff:203.0.113.7'), '203.0.113.7');
      expect(clientKey('2001:db8:1:2:3:4:5:6'), '2001:db8:1:2::/64');
      expect(clientKey('2001:db8:1:2::9'), clientKey('2001:db8:1:2:ffff::1'));
      expect(clientKey('2001:db8:1:3::9'), isNot(clientKey('2001:db8:1:2::9')));
      expect(clientKey('nonsense'), 'nonsense');
    });

    test('the operator is named to browsers and apps', () async {
      final (_, api) = await start(
        operator: const Operator(
          ['Anna <Muster>', 'Weg 1', '12345 Ort'],
          'anna@example.org',
          logDays: 14,
        ),
      );
      for (final (path, title) in [
        ('impressum', 'Impressum'),
        ('datenschutz', 'Datenschutzerklärung'),
      ]) {
        final (status, text) = await get(api.server.resolve(path));
        expect(status, 200);
        expect(text, contains('<h1>$title</h1>'));
        expect(text, contains('Anna &lt;Muster&gt;<br>Weg 1<br>12345 Ort'));
        expect(text, contains('anna@example.org'));
      }
      final german = await api.legal('de');
      expect(german.map((p) => p.title), ['Impressum', 'Datenschutzerklärung']);
      expect(
        german.last.sections.map((s) => s.text).join(),
        contains('nach spätestens 14 Tagen'),
      );
      expect((await api.legal('fr')).first.title, 'Legal notice');
    });

    test('without an operator there are no such pages', () async {
      final (_, api) = await start();
      expect(await api.legal('de'), isEmpty);
      expect((await get(api.server.resolve('impressum'))).$1, 404);
    });

    test('the operator is set by the environment', () {
      final config = ServerConfig.fromEnvironment({
        'FOGFRONT_OPERATOR': 'Anna Muster; Weg 1;12345 Ort;',
        'FOGFRONT_EMAIL': 'anna@example.org',
      });
      expect(config.operator!.lines, ['Anna Muster', 'Weg 1', '12345 Ort']);
      expect(config.operator!.logDays, isNull);
      expect(ServerConfig.fromEnvironment({}).operator, isNull);
      expect(
        () => ServerConfig.fromEnvironment({'FOGFRONT_EMAIL': 'a@b.c'}),
        throwsFormatException,
      );
    });

    test('addresses are forgotten when their time is over', () async {
      final limiter = Limiter(1, const Duration(milliseconds: 20))..add('a');
      expect(limiter.isBlocked('a'), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      limiter.tidy();
      expect(limiter.size, 0);
    });

    test('guessing codes is stopped', () async {
      final (_, api) = await start();
      for (var i = 0; i < 10; i++) {
        await expectLater(
          api.join('AAAAAA', 'Eve'),
          refuses(ServerError.unknownCode),
        );
      }
      await expectLater(
        api.join('AAAAAA', 'Eve'),
        refuses(ServerError.tooManyAttempts),
      );
    });

    test('the number of games is limited', () async {
      final (_, api) = await start(maxGames: 1);
      await api.create(request());
      await expectLater(api.create(request()), refuses(ServerError.serverFull));
    });

    test('nonsense is refused', () async {
      final (_, api) = await start();
      for (final bad in [
        request(others: []),
        request(others: List.filled(4, SeatKind.open)),
        request(limit: 1),
      ]) {
        await expectLater(api.create(bad), refuses(ServerError.badRequest));
      }
      final client = HttpClient();
      addTearDown(() => client.close(force: true));
      for (final body in ['', 'x', '[]', '{}', '{"version":0}', 'x' * 99999]) {
        final request = await client.postUrl(api.server.resolve('api/create'));
        request.write(body);
        final response = await request.close();
        expect(
          response.statusCode,
          400,
          reason: body.substring(0, body.length.clamp(0, 9)),
        );
        await response.drain<void>();
      }
      final player = Player(api.server, 'x' * 32);
      await player.until(() => player.connection.error != null);
      expect(player.connection.error, ServerError.unknownTicket);
    });
  });

  test('browsers ask whether the web version is still the same', () async {
    final web = Directory.systemTemp.createTempSync('fogfront_web');
    addTearDown(() => web.deleteSync(recursive: true));
    File('${web.path}/index.html').writeAsStringSync('old');
    final (_, api) = await start(web: web.path);
    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final first = await (await client.getUrl(api.server)).close();
    await first.drain<void>();
    expect(first.headers.value('cache-control'), 'no-cache');
    // Nothing is sent again as long as it is the same.
    final again = await client.getUrl(api.server);
    again.headers.set('if-none-match', first.headers.value('etag')!);
    final second = await again.close();
    await second.drain<void>();
    expect(second.statusCode, HttpStatus.notModified);
    expect(second.headers.value('cache-control'), 'no-cache');
  });

  test('the web app is delivered, but nothing outside of it', () async {
    final web = Directory('${folder.path}/web')..createSync();
    File('${web.path}/index.html').writeAsStringSync('<p>Empire</p>');
    final (_, api) = await start(web: web.path);
    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    Future<int> status(String path) async {
      final request = await client.getUrl(
        Uri.parse('http://127.0.0.1:${api.server.port}$path'),
      );
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    }

    expect(await status('/'), 200);
    expect(await status('/api/health'), 200);
    expect(await status('/../fogfront.db'), isNot(200));
    expect(await status('/%2e%2e/fogfront.db'), isNot(200));
    expect(await status('/..%2ffogfront.db'), isNot(200));
  });
}
