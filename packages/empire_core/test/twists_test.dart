import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

import 'expert_helpers.dart';

/// The same position with other options.
GameState withOptions(
  GameState s,
  Set<RuleOption> options, {
  Map<int, int> capitals = const {},
}) {
  final j = s.toJson();
  j['rules'] = RuleSet.expertWith({...s.rules.options, ...options}).id;
  final state = GameState.fromJson(j);
  capitals.forEach((player, pos) => state.players[player].capital = pos);
  for (final p in state.players) {
    p.sightings.clear();
  }
  updateKnowledge(state);
  return state;
}

Applied act(GameState s, int player, Command c) {
  final result = applyCommand(s, player, c);
  expect(result, isA<Applied>());
  return result as Applied;
}

void main() {
  group('capital', () {
    const option = {RuleOption.capital};

    test('can be added to all but the basic rules', () {
      for (final r in [RuleSet.standard, RuleSet.advanced]) {
        final rules = r.withOptions({...RuleOption.values});
        expect(r.possible, [RuleOption.capital, RuleOption.siege]);
        expect(rules.options, {RuleOption.capital, RuleOption.siege});
        expect(r.withOptions(option).options, option);
        expect(r.withOptions(option).plain, same(r));
        expect(r.withOptions(const {RuleOption.siege}), same(r));
        expect(rules.plain, same(r));
        expect(RuleSet.byId(rules.id), same(rules));
        expect(rules.withOptions(const {}), same(r));
        expect(rules.units, r.units);
      }
      expect(RuleSet.basic.possible, isEmpty);
      expect(RuleSet.basic.withOptions(option), same(RuleSet.basic));
      expect(RuleSet.expert.possible, RuleOption.values);
      expect(() => RuleSet.byId('standard-2+woodland'), throwsFormatException);
    });

    test('is the city everybody begins in, and survives saving', () {
      for (final r in [RuleSet.standard, RuleSet.advanced, RuleSet.expert]) {
        final s = newGame(
          GameConfig(seed: 5, players: 3, rules: r.withOptions(option)),
        );
        final back = GameState.fromJson(s.toJson());
        for (var p = 0; p < 3; p++) {
          final pos = s.cities.values.singleWhere((c) => c.owner == p).pos;
          expect(s.players[p].capital, pos);
          expect(back.players[p].capital, pos);
          // Nobody knows yet where the others are.
          expect(viewFor(s, p).capitals, {pos: p});
        }
        final same = newGame(GameConfig(seed: 5, players: 3, rules: r));
        expect(same.players.every((p) => p.capital == null), isTrue);
        expect(same.terrain, s.terrain);
      }
    });

    test('whoever loses it is out, with everything else', () {
      var s = withOptions(
        draw('0###1\n##1##\n#####'),
        option,
        capitals: {0: 0, 1: 4},
      );
      put(s, 1, UnitType.army, 0, y: 2);
      for (var i = 0; i < 20; i++) {
        put(s, 0, UnitType.army, 3, y: i % 2);
      }
      updateKnowledge(s);
      expect(viewFor(s, 0).capitals, {0: 0, 4: 1});
      for (final u in [...s.unitsOf(0)]) {
        if (s.winner != null) break;
        s = act(s, 0, MoveUnit(u.id, 4)).state;
      }
      expect(s.winner, 0);
      expect(s.players[1].alive, isFalse);
      expect(s.cities[4]!.owner, 0);
      // The other city is free again.
      expect(s.cities[7]!.owner, isNull);
      expect(s.unitsOf(1), isEmpty);
    });

    test('any other city may fall', () {
      var s = withOptions(draw('0##1#\n##1##'), option, capitals: {0: 0, 1: 3});
      for (var i = 0; i < 20; i++) {
        put(s, 0, UnitType.army, 1, y: 1);
      }
      for (final u in [...s.unitsOf(0)]) {
        if (s.cities[7]!.owner == 0) break;
        s = act(s, 0, MoveUnit(u.id, 7)).state;
      }
      expect(s.cities[7]!.owner, 0);
      expect(s.winner, isNull);
      expect(s.players[1].alive, isTrue);
    });

    test('its garrison has to be beaten first, one by one', () {
      var wins = 0, games = 0;
      for (var seed = 0; seed < 400; seed++) {
        final s = withOptions(
          draw('0##1#', seed: seed),
          option,
          capitals: {0: 0, 1: 3},
        );
        final att = put(s, 0, UnitType.army, 2);
        final guards = [
          put(s, 1, UnitType.army, 3),
          put(s, 1, UnitType.army, 3),
        ];
        // Does not defend anything.
        final fighter = put(s, 1, UnitType.fighter, 3);
        final after = act(s, 0, MoveUnit(att.id, 3));
        games++;
        expect(after.eventsFor(0).whereType<Combat>(), hasLength(1));
        expect(after.eventsFor(0).whereType<CityAttacked>(), isEmpty);
        expect(after.state.cities[3]!.owner, 1);
        expect(after.state.units, contains(fighter.id));
        final left = guards.where((g) => after.state.units.containsKey(g.id));
        if (after.state.units[att.id] case final winner?) {
          wins++;
          expect(left, hasLength(1));
          // Nobody moves into a city that has not fallen.
          expect(winner.pos, 2);
        } else {
          expect(left, hasLength(2));
        }
      }
      expect(wins * 100 / games, closeTo(50, 7));
    });

    test('elsewhere a garrison defends nothing', () {
      final s = withOptions(draw('0##1#'), option, capitals: {0: 0});
      final att = put(s, 0, UnitType.army, 2);
      put(s, 1, UnitType.army, 3);
      final after = act(s, 0, MoveUnit(att.id, 3));
      expect(after.eventsFor(0).whereType<CityAttacked>(), hasLength(1));
    });

    test('a drawn map has a chosen one or the best', () {
      StartMap map({Set<int> capitals = const {}, Map<int, int>? quality}) =>
          StartMap(
            width: 12,
            height: 10,
            cells: '0#0#######11${'#' * 108}'.split(''),
            rules: RuleSet.advanced.withOptions(option),
            sight: Sight.fog,
            capitals: capitals,
            quality: quality ?? const {},
          );
      List<int?> of(StartMap m) => [
        for (final p in StartMap.fromJson(m.toJson()).begin(1).players)
          p.capital,
      ];
      // Furthest from the enemy.
      expect(of(map()), [0, 11]);
      expect(of(map(quality: {2: 110})), [2, 11]);
      expect(of(map(quality: {2: 110}, capitals: {0, 10})), [0, 10]);
      for (final wrong in [
        {0, 2},
        {1},
      ]) {
        expect(
          () => StartMap.fromJson(map(capitals: wrong).toJson()),
          throwsFormatException,
        );
      }
    });
  });

  group('high ground', () {
    test('lets land units see further', () {
      for (final (ground, more) in [('h', 1), ('m', 1), ('#', 0), ('f', 0)]) {
        final plain = draw('$ground########0');
        final army = put(plain, 0, UnitType.army, 0);
        final usual = plain.sightOf(army);
        final s = withOptions(plain, const {RuleOption.highGround});
        expect(plain.sightOf(army), usual);
        expect(s.sightOf(s.units[army.id]!), usual + more);
        put(s, 1, UnitType.army, usual + 1);
        updateKnowledge(s);
        expect(viewFor(s, 0).contacts.contains(usual + 1), more == 1);
      }
    });

    test('does nothing for aircraft', () {
      final s = withOptions(draw('h########0'), const {RuleOption.highGround});
      final fighter = put(s, 0, UnitType.fighter, 0);
      expect(s.sightOf(fighter), s.rules[UnitType.fighter].sight);
    });
  });

  group('woodland', () {
    const option = {RuleOption.woodland};

    test('hides land units until somebody is next to them', () {
      for (final watcher in [UnitType.army, UnitType.fighter, UnitType.tank]) {
        for (final (at, seen) in [(1, true), (2, false)]) {
          final s = withOptions(draw('#ff######0'), option);
          put(s, 0, watcher, 0);
          put(s, 1, UnitType.army, at);
          updateKnowledge(s);
          expect(
            viewFor(s, 0).contacts.contains(at),
            seen,
            reason: '$watcher $at',
          );
          expect(s.notices(0, UnitType.army, at), seen);
          // The field itself is in sight all the same.
          final reach = s.sightOf(s.unitsOf(0).first);
          expect(viewFor(s, 0).visible.contains(at), at <= reach);
        }
      }
    });

    test('a city does not see them either, but who is in the open', () {
      final s = withOptions(draw('0#f#\n0###'), option);
      put(s, 1, UnitType.army, 2);
      put(s, 1, UnitType.army, 2, y: 1);
      updateKnowledge(s);
      expect(viewFor(s, 0).contacts, {6});
    });

    test('no aircraft, and nobody if all is open', () {
      final s = withOptions(draw('0#f#'), option);
      expect(s.isHidden(UnitType.fighter, 2), isFalse);
      expect(s.isHidden(UnitType.fort, 2), isFalse);
      expect(s.isHidden(UnitType.tank, 2), isTrue);
      final j = s.toJson()..['sight'] = Sight.all.name;
      final open = GameState.fromJson(j);
      put(open, 1, UnitType.army, 2);
      updateKnowledge(open);
      expect(viewFor(open, 0).contacts, {2});
    });

    test('fields in sight and units noticed agree', () {
      final s = withOptions(draw('0#f#ff\n#ffhff\nff##ff'), {
        ...option,
        RuleOption.highGround,
      });
      put(s, 0, UnitType.army, 3, y: 1);
      for (var pos = 0; pos < s.grid.size; pos++) {
        if (s.cities.containsKey(pos) || pos == 9) continue;
        final one = s.clone();
        put(one, 1, UnitType.army, pos % 6, y: pos ~/ 6);
        updateKnowledge(one);
        expect(
          viewFor(one, 0).contacts.contains(pos),
          one.notices(0, UnitType.army, pos),
          reason: '$pos',
        );
      }
    });
  });
}
