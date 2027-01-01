import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('links to works are found in messages and lead to the same', () {
    final server = Uri.parse('https://example.org/');
    final link = WorkLink(server, 'ABCDEFGH2345');
    for (final text in [
      '$link',
      '${link.appUri}',
      '„Insel“ für Fogfront: $link',
      'Schau mal:\n$link\nGruß',
    ]) {
      final parsed = WorkLink.parse(text)!;
      expect((parsed.server, parsed.code), (server, link.code), reason: text);
      // They are no invitations.
      expect(GameLink.parse(text), isNull);
    }
    expect(WorkLink.parse('/work/ABCDEFGH2345', here: server), isNotNull);
    for (final text in [
      '',
      'ABCDEFGH2345',
      '/work/ABCDEFGH2345',
      'https://example.org/#/work/abc',
      'https://example.org/#/join/ABC234',
    ]) {
      expect(WorkLink.parse(text), isNull, reason: text);
    }
  });

  group('links', () {
    final server = Uri.parse('https://play.example.org/');
    final ticket = 'a-_Z' * 8;

    test('survive sharing', () {
      for (final link in [
        GameLink.join(server, 'ABC234'),
        GameLink.ticket(server, ticket),
      ]) {
        for (final text in ['$link', ' $link\n', '${link.appUri(appScheme)}']) {
          final parsed = GameLink.parse(text)!;
          expect(parsed.server, server, reason: text);
          expect(parsed.code, link.code);
          expect(parsed.ticket, link.ticket);
        }
      }
    });

    test('work below a path and with a port', () {
      final server = Uri.parse('http://192.168.1.5:8080/empire/');
      final link = GameLink.parse('${GameLink.join(server, 'ABC234')}')!;
      expect(link.server, server);
    });

    test('are understood as the route of the web app', () {
      final link = GameLink.parse('/join/ABC234', here: server)!;
      expect((link.server, link.code), (server, 'ABC234'));
      expect(GameLink.parse('/', here: server), isNull);
    });

    test('may be plain codes', () {
      expect(GameLink.parse('abc 234')!.code, 'ABC234');
      expect(GameLink.parse('ABC-234')!.code, 'ABC234');
    });

    test('that make no sense are refused', () {
      for (final text in [
        '',
        'ABC23',
        'ABC10O',
        'https://example.org/',
        'https://example.org/#/join/ABC',
        'https://example.org/#/ticket/x',
        'https://example.org/#/other/ABC234',
        '::',
      ]) {
        expect(GameLink.parse(text), isNull, reason: text);
      }
    });
  });

  test('server addresses are completed', () {
    for (final (text, address) in [
      ('play.example.org', 'https://play.example.org/'),
      ('http://play.example.org', 'http://play.example.org/'),
      ('192.168.1.5:8080', 'http://192.168.1.5:8080/'),
      ('localhost:8080', 'http://localhost:8080/'),
      ('desk.local', 'http://desk.local/'),
      ('example.org/empire?x=1#y', 'https://example.org/empire/'),
    ]) {
      expect('${serverAddress(text)}', address);
    }
    expect(serverAddress(''), isNull);
    expect(serverAddress('ftp://example.org'), isNull);
  });

  test('names fit into one line', () {
    expect(cleanName('  Kim\n\u202eLee '), 'Kim Lee');
    expect(cleanName('x' * 50), hasLength(20));
    expect(cleanName('🚀' * 30).runes, hasLength(20));
    expect(() => cleanName(' \n'), throwsFormatException);
  });

  test('a view looks the same on the other side', () {
    var state = newGame(
      const GameConfig(seed: 3, width: 30, height: 24, landPercent: 50),
    );
    for (var i = 0; i < 60; i++) {
      final p = state.currentPlayer;
      final view = viewFor(state, p);
      final commands = [
        for (final c in view.ownCities.values)
          if (c.production == null) SetProduction(c.pos, UnitType.army),
        for (final u in view.units.values)
          if (u.order == null) SetOrder(u.id, const Explore()),
        const EndTurn(),
      ];
      for (final c in commands) {
        if (applyCommand(state, p, c) case Applied(state: final next)) {
          state = next;
        }
      }
    }
    for (final p in [0, 1]) {
      final view = viewFor(state, p);
      expect(view.units, isNotEmpty);
      final text = jsonEncode(view.toJson());
      final copy = PlayerView.fromJson(
        jsonDecode(text) as Map<String, dynamic>,
      );
      expect(jsonEncode(copy.toJson()), text);
      expect(copy.terrain, view.terrain);
      expect(copy.visible, view.visible);
      expect(copy.contacts, view.contacts);
      expect(copy.knownCities, view.knownCities);
    }
  });
}
