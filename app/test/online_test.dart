import 'dart:async';
import 'dart:convert';

import 'package:empire_app/city_names.dart';
import 'package:empire_app/frame.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/lobby.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/review_screen.dart';
import 'package:empire_app/screens/scenery.dart';
import 'package:empire_app/sound/sounds.dart';
import 'package:empire_app/session/computers.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/session/workshop.dart';
import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/client.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// A server with one game for two, as seen by the first player.
class FakeConnection implements GameConnection {
  FakeConnection(this.server, this.ticket);

  @override
  final Uri server;
  @override
  final String ticket;
  final _messages = StreamController<ServerMessage>.broadcast(sync: true);
  final _changes = StreamController<void>.broadcast(sync: true);
  @override
  bool online = true;
  @override
  ServerError? error;
  GameState? state;
  List<GameEvent> report = [];
  List<Notice> notices = [];
  int backs = 0;
  bool away = false;
  int? limit = 24 * 3600;
  List<Said> said = [];
  bool finished = false;
  SeatKind other = SeatKind.human;
  RuleSet rules = RuleSet.standard;
  DrawnMap? drawn;
  int seat = 0;
  Map<int, String> places = const {};

  GameInfo get info => GameInfo(
    status: state == null
        ? GameStatus.lobby
        : finished
        ? GameStatus.finished
        : GameStatus.running,
    said: [...said],
    rules: rules,
    map: drawn,
    seat: seat,
    seats: [
      SeatInfo(name: 'Anna', kind: SeatKind.human, connected: true, away: away),
      state == null
          ? const SeatInfo(name: '', kind: SeatKind.open)
          : SeatInfo(name: 'Ben', kind: other, missed: 1),
    ],
    code: state == null ? 'ABC234' : null,
    limitSeconds: limit,
    turn: state?.turn ?? 0,
    currentPlayer: state?.currentPlayer ?? 0,
    remainingSeconds: state == null ? null : 7300,
  );

  void push([List<GameEvent> events = const []]) => _messages.add(
    state == null
        ? InfoMessage(info)
        : StateMessage(
            info: info,
            view: viewFor(state!, 0),
            report: report,
            notices: notices,
            events: events,
            places: places,
          ),
  );

  void apply(int player, Command command) {
    final result = applyCommand(state!, player, command) as Applied;
    state = result.state;
    push(result.eventsFor(0));
  }

  void change() => _changes.add(null);

  @override
  Stream<ServerMessage> get messages => _messages.stream;
  @override
  Stream<void> get changes => _changes.stream;
  @override
  Future<Violation?> send(Command command) async {
    if (applyCommand(state!, 0, command) case Rejected(:final reason)) {
      return reason;
    }
    apply(0, command);
    return null;
  }

  /// Adds what [seat] says, as the server would.
  void hear(int seat, Phrase phrase) {
    said.add(Said(said.length + 1, seat, phrase, state!.turn));
    if (seat != 0) notices.add(Notice(NoticeKind.said, seat, phrase: phrase));
    push();
  }

  @override
  bool say(Phrase phrase) {
    hear(0, phrase);
    return true;
  }

  @override
  void back() => backs++;
  @override
  void retry() {
    error = null;
    change();
    push();
  }

  @override
  void check() {}
  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Some time, where `pumpAndSettle` would wait for a spinner forever.
Future<void> wait(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late FakeConnection connection;
  late OnlineStore store;
  late List<(String, Map<String, dynamic>)> requests;
  late Map<String, Object?> Function(String action) answer;

  setUp(() {
    requests = [];
    openConnection = (server, ticket) =>
        connection = FakeConnection(server, ticket);
    answer = (action) => switch (action) {
      'info' => {'password': false},
      'create' || 'join' || 'replace' => {'ticket': 't' * 32},
      'status' => {
        'games': [connection.info.toJson()],
      },
      _ => {'ok': true},
    };
    openApi = (server) => ServerApi(
      server,
      client: MockClient((request) async {
        final action = request.url.pathSegments.last;
        requests.add((
          action,
          jsonDecode(request.body) as Map<String, dynamic>,
        ));
        final body = answer(action);
        return http.Response(
          jsonEncode(body),
          body.containsKey('error') ? 400 : 200,
        );
      }),
    );
  });

  /// The store has to be created within the simulated time of the test.
  void online(String name, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(name, (tester) async {
        store = OnlineStore(MemoryStorage());
        await body(tester);
      });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(400, 2000),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      EmpireApp(
        store: SaveStore(MemoryStorage()),
        online: store,
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// From the start page to all ways into an online game.
  Future<void> ways(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Online spielen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Online spielen'));
    await tester.pumpAndSettle();
  }

  GameState map() => newGame(
    const GameConfig(
      seed: 0,
      width: 30,
      height: 24,
      landPercent: 50,
      skipIdle: false,
    ),
  );

  /// A running game, opened from the start page.
  Future<void> play(
    WidgetTester tester, {
    Size size = const Size(400, 860),
    double textScale = 1,
    GameState? state,
    void Function()? prepare,
  }) async {
    await store.add(
      OnlineTicket(Uri.parse('http://desk/'), 't' * 32, names: ['Anna', 'Ben']),
    );
    connection = FakeConnection(Uri.parse('http://desk/'), 't' * 32)
      ..state = map();
    await open(tester, size: size, textScale: textScale);
    await tester.scrollUntilVisible(find.text('Anna, Ben'), 100);
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna, Ben'));
    await wait(tester);
    connection.state = state ?? map();
    prepare?.call();
    connection.push();
    await tester.pumpAndSettle();
  }

  online('the server tells who runs it', (tester) async {
    answer = (_) => {
      'pages': [
        {
          'title': 'Impressum',
          'sections': [
            {'title': 'Kontakt', 'text': 'E-Mail: anna@example.org'},
          ],
        },
      ],
    };
    await open(tester);
    Future<void> show() async {
      await tester.ensureVisible(find.text('Impressum und Datenschutz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Impressum und Datenschutz'));
      await tester.pumpAndSettle();
    }

    await show();
    expect(find.text('E-Mail: anna@example.org'), findsOneWidget);
    expect(find.text('Angaben von fogfront.criby.de'), findsOneWidget);
    expect(requests.last.$2['language'], 'de');

    Navigator.of(tester.element(find.text('E-Mail: anna@example.org'))).pop();
    await tester.pumpAndSettle();
    await ways(tester);
    await tester.ensureVisible(find.text('Online-Partie erstellen'));
    await tester.tap(find.text('Online-Partie erstellen'));
    await tester.pumpAndSettle();
    answer = (_) => {'pages': <Object>[]};
    await show();
    expect(find.text('Dieser Server nennt keinen Betreiber.'), findsOneWidget);
  });

  online('a game is created and starts with the last player', (tester) async {
    await open(tester);
    await ways(tester);
    await tester.tap(find.text('Online-Partie erstellen'));
    await tester.pumpAndSettle();
    // Whoever changes nothing plays on the public server.
    expect(find.text('Öffentlicher Server'), findsOneWidget);
    expect(find.text('fogfront.criby.de'), findsOneWidget);
    await tester.tap(find.text('Ändern'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Zurück zum üblichen Server'), findsNothing);
    await tester.enterText(find.widgetWithText(TextField, 'Server'), '');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Zurück zum üblichen Server'), findsOneWidget);
    await tester.ensureVisible(find.text('Partie erstellen'));
    await tester.tap(find.text('Partie erstellen'));
    await tester.pumpAndSettle();
    expect(find.text('Bitte eine Serveradresse eingeben.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Server'),
      '192.168.1.5:8080',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Dein Name'), 'Anna');

    // The message from before is still in the way.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    // The password is asked for only where it is needed.
    answer = (action) =>
        action == 'info' ? {'password': true} : {'ticket': 't' * 32};
    await tester.ensureVisible(find.text('Partie erstellen'));
    await tester.tap(find.text('Partie erstellen'));
    await tester.pumpAndSettle();
    expect(requests.map((r) => r.$1), ['info']);
    await tester.enterText(
      find.widgetWithText(TextField, 'Serverpasswort'),
      'secret',
    );
    await tester.ensureVisible(find.text('Partie erstellen'));
    await tester.tap(find.text('Partie erstellen'));
    await wait(tester);
    final body = requests.singleWhere((r) => r.$1 == 'create').$2;
    expect(body['password'], 'secret');
    expect(body['others'], ['open']);
    expect(body['limit'], 24 * 3600);
    expect(connection.server, Uri.parse('http://192.168.1.5:8080/'));

    connection.push();
    await tester.pumpAndSettle();
    expect(find.byType(Lobby), findsOneWidget);
    expect(find.text('ABC234'), findsOneWidget);
    final shared = <String>[];
    final before = shareText;
    shareText = (text) async => shared.add(text);
    addTearDown(() => shareText = before);
    await tester.tap(find.text('Teilen'));
    expect(shared.single, contains('#/join/ABC234'));
    expect(find.text('Freier Platz'), findsOneWidget);

    connection.state = map();
    connection.push();
    await tester.pumpAndSettle();
    expect(find.byType(Lobby), findsNothing);
    expect(find.byType(MapView), findsOneWidget);
    expect(findTitle('Zug 1 · noch 2 Std.'), findsOneWidget);
    expect((await store.tickets()).single.names, ['Anna', 'Ben']);
    await tester.pumpWidget(const SizedBox());
  });

  final waiting = {
    'games': [
      const OpenGame(
        id: 'list-1',
        seats: [SeatKind.human, SeatKind.forAll, SeatKind.open, SeatKind.easy],
        width: 60,
        height: 40,
        landPercent: 35,
        limitSeconds: 24 * 3600,
        rules: RuleSet.advanced,
        sight: Sight.map,
        efficiencies: [Efficiency(production: 80)],
      ).toJson(),
    ],
  };

  for (final (size, scale) in [
    (const Size(400, 1400), 1.0),
    (const Size(360, 640), 1.6),
    (const Size(740, 360), 1.0),
  ]) {
    online('open games are joined from the list, $size', (tester) async {
      await open(tester, size: size, textScale: scale);
      answer = (action) => switch (action) {
        'open' => waiting,
        _ => {'ticket': 't' * 32},
      };
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.pumpAndSettle();
        await tester.tap(find.text(text));
        await wait(tester);
      }

      await ways(tester);
      await tap('Offene Partien');
      expect(find.textContaining('60 × 40 Felder'), findsOneWidget);
      expect(
        find.text('1 dabei, 1 frei · 1 Platz für Eingeladene · 1 Computer'),
        findsOneWidget,
      );
      expect(find.textContaining('Platz 1: Produktion 80 %'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // First the name is asked for.
      await tap('Beitreten');
      expect(requests.where((r) => r.$1 == 'joinOpen'), isEmpty);
      await tester.enterText(
        find.widgetWithText(TextField, 'Dein Name'),
        'Eve',
      );
      await tester.pumpAndSettle();
      answer = (action) => switch (action) {
        'open' => {'games': <Object>[]},
        _ => {'error': 'tooLate'},
      };
      // Somebody was faster, so the list is asked for again.
      await tap('Beitreten');
      expect(
        find.textContaining('keine Partie auf Mitspieler'),
        findsOneWidget,
      );
      answer = (action) => switch (action) {
        'open' => waiting,
        _ => {'ticket': 't' * 32},
      };
      await tester.pump(const Duration(seconds: 16));
      await wait(tester);
      await tap('Beitreten');
      final body = requests.lastWhere((r) => r.$1 == 'joinOpen').$2;
      expect((body['id'], body['name']), ('list-1', 'Eve'));
      connection.push();
      await tester.pumpAndSettle();
      expect(find.byType(Lobby), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  Draft island(String name) {
    final d = Draft(width: 20, height: 12, name: name);
    for (var x = 2; x < 18; x++) {
      d.paint((x, 5), Draft.land);
    }
    return d
      ..paint((2, 5), '0')
      ..paint((17, 5), '1')
      ..names[(2, 5)] = 'Westheim'
      ..names[(17, 5)] = 'Ostheim';
  }

  for (final (size, scale) in const [
    (Size(400, 2000), 1.0),
    (Size(320, 3000), 1.6),
    (Size(860, 1600), 1.0),
  ]) {
    online('a game is created on an own map at $size x $scale', (tester) async {
      await store.saves.workshop.save(
        OwnWork(WorkKind.map, drafts: [island('Alte Insel')]),
      );
      final three = island('Drei')..paint((9, 5), '2');
      await store.saves.workshop.save(OwnWork(WorkKind.map, drafts: [three]));
      // Neither scenarios nor what is not finished can be chosen.
      await store.saves.workshop.save(
        OwnWork(WorkKind.scenario, drafts: [island('Szenario')]),
      );
      await store.saves.workshop.save(
        OwnWork(WorkKind.map, drafts: [Draft(width: 20, height: 12)]),
      );
      await open(tester, size: size, textScale: scale);
      await ways(tester);
      await tester.ensureVisible(find.text('Online-Partie erstellen'));
      await tester.tap(find.text('Online-Partie erstellen'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Dein Name'),
        'Anna',
      );
      await tester.ensureVisible(find.text('Eigene Karte'));
      await tester.tap(find.text('Eigene Karte'));
      await tester.pumpAndSettle();
      expect(find.text('Szenario'), findsNothing);
      final choice = find.byType(DropdownButtonFormField<Draft>);
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      expect(find.text('Ohne Namen'), findsNothing);
      await tester.tap(find.text('Drei').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Partie erstellen'));
      await tester.tap(find.text('Partie erstellen'));
      await wait(tester);
      final body = requests.singleWhere((r) => r.$1 == 'create').$2;
      final request = GameRequest.fromJson(body);
      expect(request.map!.name, 'Drei');
      expect(request.map!.players, 3);
      expect(request.others, hasLength(2));
      expect(request.map!.names.values, contains('Ostheim'));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (seat, name) in [(0, 'Insel'), (1, 'Insel'), (1, '')]) {
    online('the lobby tells $seat about the map "$name"', (tester) async {
      await store.add(
        OnlineTicket(
          Uri.parse('http://desk/'),
          't' * 32,
          names: ['Anna', 'Ben'],
        ),
      );
      // The start page lists it under the names of both.
      connection = FakeConnection(Uri.parse('http://desk/'), 't' * 32)
        ..state = map();
      await open(tester);
      await tester.scrollUntilVisible(find.text('Anna, Ben'), 100);
      await tester.ensureVisible(find.text('Anna, Ben'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anna, Ben'));
      await wait(tester);
      connection
        ..seat = seat
        ..drawn = DrawnMap(name, 20, 12)
        ..push();
      await tester.pumpAndSettle();
      final title = name.isEmpty ? 'Eigene Karte' : name;
      expect(find.text('Karte: $title · 20 × 12 Felder'), findsOneWidget);
      expect(
        find.textContaining('Anna hat die Karte selbst gezeichnet'),
        seat == 0 ? findsNothing : findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  online('the list tells which maps were drawn', (tester) async {
    await open(tester);
    answer = (action) => switch (action) {
      'open' => {
        'games': [
          const OpenGame(
            id: 'list-1',
            seats: [SeatKind.human, SeatKind.forAll],
            width: 20,
            height: 12,
            landPercent: 0,
            limitSeconds: null,
            rules: RuleSet.advanced,
            sight: Sight.map,
            isDrawn: true,
          ).toJson(),
        ],
      },
      _ => {'ok': true},
    };
    await ways(tester);
    await tester.ensureVisible(find.text('Offene Partien'));
    await tester.tap(find.text('Offene Partien'));
    await tester.pumpAndSettle();
    expect(find.textContaining('20 × 12 Felder'), findsOneWidget);
    expect(find.textContaining('kennt sie schon'), findsOneWidget);
    expect(find.textContaining('0 %'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  online('a game is taken home with the names of its map', (tester) async {
    final state = island('Insel').begin(1);
    final session = LocalSession.start(
      id: 'a',
      names: const ['Anna', 'Computer'],
      computers: const [null, ComputerLevel.easy],
      state: state,
      placesOnline: const {102: 'Westheim'},
    );
    final json = jsonDecode(jsonEncode(session.toJson()));
    final again = LocalSession.fromJson(json as Map<String, dynamic>);
    expect(again.places, {102: 'Westheim'});
  });

  online('without an own map the player is told where to draw one', (
    tester,
  ) async {
    await open(tester);
    await ways(tester);
    await tester.tap(find.text('Online-Partie erstellen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Dein Name'), 'Anna');
    await tester.tap(find.text('Eigene Karte'));
    await tester.pumpAndSettle();
    expect(find.textContaining('keine spielbare eigene Karte'), findsOneWidget);
    await tester.ensureVisible(find.text('Partie erstellen'));
    await tester.tap(find.text('Partie erstellen'));
    await tester.pumpAndSettle();
    expect(requests.where((r) => r.$1 == 'create'), isEmpty);
    // Back to a rolled one everything is as usual.
    await tester.ensureVisible(find.text('Gewürfelt'));
    await tester.tap(find.text('Gewürfelt'));
    await tester.pumpAndSettle();
    expect(find.text('Regeln'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpWidget(const SizedBox());
  });

  online('names of an own map appear as they are found', (tester) async {
    final state = island('Insel').begin(1);
    int at(int x) => 5 * 20 + x;
    await play(
      tester,
      state: state,
      prepare: () => connection
        ..drawn = const DrawnMap('Insel', 20, 12)
        ..places = {at(2): 'Westheim'},
    );
    expect(placeNames, {at(2): 'Westheim'});
    connection
      ..places = {at(2): 'Westheim', at(17): 'Ostheim'}
      ..push();
    await tester.pumpAndSettle();
    expect(placeNames![at(17)], 'Ostheim');
    // Such games do not count.
    connection
      ..state!.winner = 0
      ..finished = true
      ..push();
    await tester.pumpAndSettle();
    expect(await store.saves.career.games(), isEmpty);
    await tester.pump(const Duration(seconds: 60));
    await tester.pumpWidget(const SizedBox());
    expect(placeNames, isNull);
  });

  online('each free seat is for everybody or for friends', (tester) async {
    await open(tester);
    await ways(tester);
    await tester.tap(find.text('Online-Partie erstellen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Dein Name'), 'Anna');
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(find.text('Nur mit Einladung'), findsNothing);
    await tester.ensureVisible(find.text('Für alle sichtbar'));
    await tester.tap(find.text('Für alle sichtbar'));
    await tester.pumpAndSettle();
    expect(find.text('Nur mit Einladung'), findsNWidgets(2));
    await tester.tap(find.text('Nur mit Einladung').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Ist kein Platz für alle'), findsNothing);
    await tester.tap(find.text('Nur mit Einladung').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Ist kein Platz für alle'), findsOneWidget);
    await tester.tap(find.text('Für alle').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Partie erstellen'));
    await tester.tap(find.text('Partie erstellen'));
    await wait(tester);
    final body = requests.singleWhere((r) => r.$1 == 'create').$2;
    expect(body['others'], ['open', 'forAll']);
    await tester.pumpWidget(const SizedBox());
  });

  online('players greet each other', (tester) async {
    await play(tester);
    connection.hear(1, Phrase.goodMove);
    await tester.pump();
    expect(find.text('Ben: „Guter Zug!“'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(find.text('Ben: „Guter Zug!“'), findsNothing);
    // Once is enough, but the report still tells it.
    connection.push();
    await tester.pumpAndSettle();
    expect(find.text('Ben: „Guter Zug!“'), findsNothing);
    await tester.tap(find.byTooltip('Bericht'));
    await tester.pumpAndSettle();
    expect(find.text('Ben: „Guter Zug!“'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    connection.apply(0, const EndTurn());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nachrichten'));
    await tester.pumpAndSettle();
    expect(findTitle('Ben · Zug 1'), findsOneWidget);
    await tester.tap(find.text('Danke!'));
    await tester.pumpAndSettle();
    expect(connection.said.last.phrase, Phrase.thanks);
    // The title of the game reads the same.
    expect(findTitle('Anna · Zug 1'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.6),
    (const Size(740, 360), 1.6),
  ]) {
    online('the review comes with the end, on $size', (tester) async {
      final over = map();
      final frames = Review.of(over).toJson();
      await play(tester, size: size, textScale: scale);
      connection.apply(0, const Resign());
      await tester.pumpAndSettle();
      // Others may still be playing.
      expect(find.text('Rückblick'), findsNothing);
      connection.finished = true;
      connection.push();
      await tester.pumpAndSettle();
      answer = (action) => {'review': frames};
      await tester.ensureVisible(find.text('Rückblick'));
      await tester.tap(find.text('Rückblick'));
      await tester.pumpAndSettle();
      expect(requests.last.$1, 'review');
      expect(find.byType(ReviewScreen), findsOneWidget);
      expect(find.text('Ben'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  online('a pasted link is enough to join', (tester) async {
    await open(tester);
    await ways(tester);
    await tester.tap(find.text('Online-Partie beitreten'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Dein Name'), 'Ben');
    await tester.enterText(
      find.widgetWithText(TextField, 'Code oder Link'),
      'https://play.example.org/#/join/ABC234',
    );
    answer = (_) => {'error': 'unknownCode'};
    await tester.tap(find.text('Beitreten'));
    await tester.pumpAndSettle();
    expect(requests.single.$2, containsPair('code', 'ABC234'));
    expect(find.text('Zu diesem Code wartet keine Partie.'), findsOneWidget);
    expect(await store.tickets(), isEmpty);
    answer = (_) => {'ticket': 't' * 32};
    await tester.tap(find.text('Beitreten'));
    await wait(tester);
    expect(connection.server, Uri.parse('https://play.example.org/'));
    expect(await store.tickets(), hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  group('the scanner', () {
    const channel = MethodChannel('turn_frame/scanner');
    // Stands for the Android part.
    void scans(WidgetTester tester, Future<String?> Function() scan) => tester
        .binding
        .defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) => scan());

    online('joins at once if the name is known', (tester) async {
      await store.remember(Uri.parse('http://other/'), 'Ben');
      await open(tester);
      await ways(tester);
      scans(tester, () async => 'http://desk:8090/#/join/ABC234');
      await tester.tap(find.byIcon(Icons.qr_code_scanner));
      await wait(tester);
      final body = requests.singleWhere((r) => r.$1 == 'join').$2;
      expect(body, containsPair('code', 'ABC234'));
      expect(body, containsPair('name', 'Ben'));
      expect(connection.server, Uri.parse('http://desk:8090/'));
      expect(await store.tickets(), hasLength(1));
      // The way back leads to the start page, where the game is listed.
      answer = (_) => {
        'games': [null],
      };
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Neues Spiel'), findsOneWidget);
      expect(find.text('Offene Partien'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    online('asks for the name the first time', (tester) async {
      await open(tester);
      await ways(tester);
      scans(tester, () async => 'http://desk:8090/#/join/ABC234');
      await tester.tap(find.byIcon(Icons.qr_code_scanner));
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      expect(find.text('http://desk:8090/'), findsOneWidget);
      expect(find.text('ABC234'), findsOneWidget);
      // Scanning in the form uses the name that was typed there.
      await tester.enterText(
        find.widgetWithText(TextField, 'Dein Name'),
        'Cleo',
      );
      scans(tester, () async => 'http://desk:8091/#/join/DEF567');
      await tester.tap(find.byIcon(Icons.qr_code_scanner));
      await wait(tester);
      final body = requests.singleWhere((r) => r.$1 == 'join').$2;
      expect(body, containsPair('code', 'DEF567'));
      expect(body, containsPair('name', 'Cleo'));
      expect(connection.server, Uri.parse('http://desk:8091/'));
      await tester.pumpWidget(const SizedBox());
    });

    online('asks before a seat moves to this device', (tester) async {
      await open(tester);
      await ways(tester);
      scans(tester, () async => 'http://desk/#/ticket/${'t' * 32}');
      for (final fromForm in [false, true]) {
        if (fromForm) {
          await tester.tap(find.text('Online-Partie beitreten'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byIcon(Icons.qr_code_scanner));
        await tester.pumpAndSettle();
        expect(find.text('Hier weiterspielen'), findsOneWidget);
        expect(await store.tickets(), isEmpty);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tester.pumpWidget(const SizedBox());
    });

    online('explains why nothing happens', (tester) async {
      await open(tester);
      await ways(tester);
      scans(tester, () async => 'https://example.org/');
      await tester.tap(find.byIcon(Icons.qr_code_scanner));
      await tester.pumpAndSettle();
      expect(
        find.text('Dieser QR-Code gehört zu keiner Partie.'),
        findsOneWidget,
      );
      scans(tester, () async => throw PlatformException(code: 'camera'));
      await tester.tap(find.byIcon(Icons.qr_code_scanner));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ohne Kamera'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      // Going back needs no explanation.
      scans(tester, () async => null);
      await tester.tap(find.byIcon(Icons.qr_code_scanner));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Online-Partie beitreten'), findsOneWidget);
    });
  });

  online('turns begin and end by themselves', (tester) async {
    await play(tester);
    await tester.tap(find.byType(MapView));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Armee'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beenden'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ben ist dran'), findsOneWidget);
    expect(find.text('Zug beenden'), findsNothing);

    // While waiting, a city can be looked at but not changed.
    await tester.tap(find.byTooltip('Städte'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Produktion'), findsOneWidget);
    expect(find.text('Sammelpunkt setzen'), findsNothing);
    await tester.tap(find.text('Jäger'));
    await tester.pumpAndSettle();
    expect(find.text('Produktion'), findsOneWidget);
    expect(find.text('Das geht nicht.'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    connection
      ..notices = [const Notice(NoticeKind.newTicket, 1)]
      ..report = [const TurnsSkipped(3)]
      ..apply(1, const EndTurn());
    await tester.pumpAndSettle();
    expect(find.text('Neues Ticket ausgegeben für Ben'), findsOneWidget);
    expect(find.text('3 Züge übersprungen'), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    // Repeating the state, as after a reconnect, does not open it again.
    connection.push();
    await tester.pumpAndSettle();
    expect(find.text('3 Züge übersprungen'), findsNothing);
    expect(find.text('Zug beenden'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  online('returning takes over from the computer', (tester) async {
    await play(tester, prepare: () => connection.away = true);
    expect(connection.backs, 1);
    // Later on, only the player decides.
    connection
      ..apply(0, const EndTurn())
      ..push();
    await tester.pumpAndSettle();
    expect(connection.backs, 1);
    await tester.tap(find.text('Selbst weiterspielen'));
    expect(connection.backs, 2);
    await tester.pumpWidget(const SizedBox());
  });

  online('connection problems are shown', (tester) async {
    await play(tester);
    connection
      ..online = false
      ..change();
    await tester.pumpAndSettle();
    expect(find.textContaining('Verbindung unterbrochen'), findsOneWidget);
    connection
      ..online = true
      ..error = ServerError.replaced
      ..change();
    await tester.pumpAndSettle();
    expect(find.byType(MapView), findsNothing);
    await tester.tap(find.text('Hier weiterspielen'));
    await tester.pumpAndSettle();
    expect(find.byType(MapView), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  online('an eliminated player sees the defeat', (tester) async {
    final heard = <Sound>[];
    sounds.output = heard.add;
    addTearDown(() => sounds.output = null);
    await play(tester);
    connection.apply(0, const Resign());
    await tester.pumpAndSettle();
    // With two players the other one has won.
    expect(find.text('Ben gewinnt'), findsOneWidget);
    expect(tester.widget<Scenery>(find.byType(Scenery).last).mood, Mood.defeat);
    await tester.pump(const Duration(seconds: 1));
    expect(heard, contains(Sound.defeat));
    expect(heard, isNot(contains(Sound.victory)));
    await tester.pumpWidget(const SizedBox());
  });

  for (final (other, alone) in [
    (SeatKind.human, false),
    (SeatKind.hard, true),
  ]) {
    online('a game against ${other.name} is played out at home: $alone', (
      tester,
    ) async {
      runWithoutHumans = (task) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return playOn(task);
      };
      await play(tester, prepare: () => connection.other = other);
      final before = answer;
      answer = (action) => action == 'takeHome'
          ? {'state': connection.state!.toJson()}
          : before(action);
      await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aufgeben'));
      await tester.pumpAndSettle();
      final button = find.text('KI weiterspielen lassen');
      expect(button, alone ? findsOneWidget : findsNothing);
      if (!alone) return tester.pumpWidget(const SizedBox());
      expect(find.textContaining('holt dafür den Spielstand'), findsOneWidget);
      await tester.tap(button);
      for (
        var i = 0;
        i < 300 && find.byType(ReviewScreen).evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(ReviewScreen), findsOneWidget);
      expect(requests.map((r) => r.$1), contains('takeHome'));
      // Given up on the server as well, and kept here.
      expect(connection.state!.players[0].alive, isFalse);
      final kept = (await store.saves.list()).single;
      expect(kept.isOver, isTrue);
      final game = (await store.saves.load(kept.id))!;
      expect(game.gaveUp, 1);
      expect(game.computers, [null, ComputerLevel.hard]);
      expect(game.turn, greaterThan(1));
      game.dispose();
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpWidget(const SizedBox());
    });
  }

  online('the creator can hand out a new ticket', (tester) async {
    await play(tester);
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spieler'));
    await tester.pumpAndSettle();
    expect(find.text('Nicht verbunden · 1 Zug versäumt'), findsOneWidget);
    await tester.tap(find.byTooltip('Neues Ticket'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Neues Ticket'));
    await tester.pumpAndSettle();
    expect(requests.last.$1, 'replace');
    expect(requests.last.$2['seat'], 1);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.tap(find.text('Link kopieren'));
    await tester.pumpAndSettle();
    expect(copied, 'http://desk/#/ticket/${'t' * 32}');
    await tester.pumpWidget(const SizedBox());
  });

  online('a game that waits for the player comes first', (tester) async {
    await store.add(OnlineTicket(Uri.parse('http://desk/'), 'a' * 32));
    await store.add(OnlineTicket(Uri.parse('http://desk/'), 'b' * 32));
    connection = FakeConnection(Uri.parse('http://desk/'), 'b' * 32)
      ..state = map();
    answer = (_) => {
      'games': [null, connection.info.toJson()],
    };
    await open(tester);
    double y(String text) => tester.getTopLeft(find.textContaining(text)).dy;
    expect(y('Du bist dran'), lessThan(y('Neues Spiel')));
    expect(y('Nicht mehr auf dem Server'), greaterThan(y('Online spielen')));
    expect(find.byTooltip('Aus der Liste entfernen'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  online('the list shows where it is my turn', (tester) async {
    await store.add(OnlineTicket(Uri.parse('http://desk/'), 'a' * 32));
    await store.add(OnlineTicket(Uri.parse('http://desk/'), 'b' * 32));
    connection = FakeConnection(Uri.parse('http://desk/'), 'a' * 32)
      ..state = map();
    answer = (_) => {
      'games': [connection.info.toJson(), null],
    };
    await open(tester);
    expect(find.text('Du bist dran · Zug 1 · noch 2 Std.'), findsOneWidget);
    expect(find.text('Nicht mehr auf dem Server'), findsOneWidget);
    await tester.tap(find.byTooltip('Aus der Liste entfernen').last);
    await tester.pumpAndSettle();
    expect(await store.tickets(), hasLength(1));
    openApi = (server) => ServerApi(
      server,
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await tester.tap(find.byTooltip('Aktualisieren'));
    await tester.pumpAndSettle();
    expect(find.text('Der Server ist nicht erreichbar.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  online('links open the right page while the app runs', (tester) async {
    await open(tester);
    Future<void> follow(String link) async {
      await tester.binding.handlePushRoute(link);
      await tester.pumpAndSettle();
    }

    await follow('fogfront://open/join/ABC234?server=http%3A%2F%2Fdesk%2F');
    expect(find.text('ABC234'), findsOneWidget);
    expect(find.text('http://desk/'), findsOneWidget);
    await follow('/ticket/${'t' * 32}?server=http%3A%2F%2Fdesk%2F');
    expect(await store.tickets(), isEmpty);
    await tester.tap(find.text('Hier weiterspielen'));
    await wait(tester);
    expect((await store.tickets()).single.ticket, 't' * 32);
    await tester.pumpWidget(const SizedBox());
  });

  // Overflowing layouts make these tests fail.
  for (final (name, size, scale) in [
    ('small phone with large text', const Size(320, 568), 1.6),
    ('landscape with large text', const Size(740, 360), 1.6),
  ]) {
    online('fits on: $name', (tester) async {
      await play(tester, size: size, textScale: scale);
      await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spieler'));
      await tester.pumpAndSettle();
      final other = find.text('Auf anderem Gerät weiterspielen');
      await tester.scrollUntilVisible(
        other,
        60,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(other);
      await tester.pumpAndSettle();
      await tester.tap(other);
      await tester.pumpAndSettle();
      // Whoever has this link plays instead of the player.
      expect(find.text('Teilen'), findsNothing);
      expect(find.text('Link kopieren'), findsOneWidget);
      await tester.tap(find.text('Schließen'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      connection.apply(0, const EndTurn());
      await tester.pumpAndSettle();
      expect(find.textContaining('Ben ist dran'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      openConnection = FakeConnection.new;
    });
  }
}
