import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

/// Two islands, with a port for each of two players.
StartMap islands({
  List<StartUnit> units = const [],
  int supply = 0,
  RuleSet rules = RuleSet.advanced,
}) => StartMap(
  width: 16,
  height: 10,
  cells: [
    '................',
    '..###......###..',
    '.##0##....##1##.',
    '..#f#......###..',
    '...*........*...',
    '................',
    '................',
    '......##........',
    '......*#........',
    '................',
  ].join().split(''),
  rules: rules,
  sight: Sight.fog,
  name: 'Zwei Inseln',
  names: const {35: 'Westhafen', 44: 'Osthafen'},
  quality: const {35: 90},
  units: units,
  supply: supply,
);

Map<String, dynamic> copyOf(StartMap map) =>
    jsonDecode(jsonEncode(map.toJson())) as Map<String, dynamic>;

void main() {
  test('a map comes back as it was and begins the same', () {
    final map = islands(
      units: const [
        StartUnit(0, UnitType.transport, 16, cargo: UnitType.army, count: 2),
        StartUnit(1, UnitType.army, 28, hp: 1),
      ],
    );
    final again = StartMap.fromJson(copyOf(map));
    expect(again.toJson(), map.toJson());
    expect(again.begin(7).toJson(), map.begin(7).toJson());
    final state = again.begin(7);
    expect(state.cities[35]!.owner, 0);
    expect(state.cities[35]!.efficiency, 90);
    expect(state.units.values.where((u) => u.owner == 0), hasLength(3));
    expect(state.units.values.where((u) => u.host != null), hasLength(2));
    expect(state.cities, hasLength(5));
    // Nobody knows more than they can see.
    expect(state.players[0].knownCities.keys, isNot(contains(44)));
    expect(state.history, hasLength(1));
  });

  test('all players begin with the same supplies', () {
    final rules = RuleSet.expertWith(const {RuleOption.economy});
    final state = islands(supply: 5, rules: rules).begin(1);
    expect(state.cities[35]!.supply, 5);
    expect(state.cities[44]!.supply, 5);
    expect(state.cities[67]!.supply, 0);
  });

  test('without names nothing is left that somebody has written', () {
    final text = jsonEncode(islands().unnamed.toJson());
    expect(text, isNot(contains('hafen')));
    expect(text, isNot(contains('Inseln')));
  });

  test('names become short and stay in one line', () {
    final json = copyOf(islands())
      ..['names'] = [
        [35, 'a\n\u202e  b${'c' * 99}'],
        [44, ' \n '],
      ];
    final names = StartMap.fromJson(json).names;
    expect(names.keys, [35]);
    expect(names[35], startsWith('a b'));
    expect(names[35]!.length, StartMap.maxName);
  });

  test('what makes no sense is refused', () {
    void refused(void Function(Map<String, dynamic>) change) {
      final json = copyOf(islands());
      change(json);
      expect(
        () => StartMap.fromJson(json),
        throwsA(anyOf(isA<FormatException>(), isA<Error>())),
        reason: '$json',
      );
    }

    Map<String, dynamic> unit(UnitType type, int at, [int owner = 0]) => {
      'owner': owner,
      'type': type.name,
      'at': at,
    };
    refused((j) => j['width'] = 17);
    refused((j) => j['width'] = 100000);
    refused((j) => j['map'] = '9999999999.');
    refused((j) => j['map'] = 'x160.');
    // The second player is missing, or the first.
    refused((j) => j['map'] = 'A159.');
    refused((j) => j['map'] = 'BC158.');
    refused((j) => j['rules'] = 'chess');
    refused((j) => j['supply'] = 3);
    refused(
      (j) => j['quality'] = [
        [0, 90],
      ],
    );
    refused(
      (j) => j['quality'] = [
        [35, 5000],
      ],
    );
    refused((j) => j['resources'] = [1]);
    refused(
      (j) => j['names'] = [
        [160, 'x'],
      ],
    );
    // At sea, in a foreign city, on the same field, and for nobody.
    refused((j) => j['units'] = [unit(UnitType.army, 0)]);
    refused((j) => j['units'] = [unit(UnitType.army, 44)]);
    refused(
      (j) => j['units'] = [unit(UnitType.army, 28), unit(UnitType.army, 28)],
    );
    refused((j) => j['units'] = [unit(UnitType.army, 28, 2)]);
    refused(
      (j) => j['units'] = [
        {...unit(UnitType.transport, 0), 'cargo': 'army', 'count': 20},
      ],
    );
    refused(
      (j) => j['units'] = [
        {...unit(UnitType.army, 28), 'hp': 99},
      ],
    );
    // Nothing of this is wrong with the map itself.
    expect(StartMap.fromJson(copyOf(islands())).players, 2);
  });

  test('a rolled map stays below the limits', () {
    for (final seed in [1, 2, 3]) {
      final state = newGame(
        GameConfig(
          seed: seed,
          players: 4,
          width: 80,
          height: 60,
          landPercent: 50,
        ),
      );
      expect(state.cities.length, lessThan(StartMap.maxCities ~/ 2));
    }
  });
}
