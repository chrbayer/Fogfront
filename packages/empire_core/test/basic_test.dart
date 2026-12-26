import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

void main() {
  GameState game() => newGame(
    const GameConfig(
      seed: 4,
      width: 30,
      height: 24,
      rules: RuleSet.basic,
      skipIdle: false,
    ),
  );

  test('the basic rules know five units and survive saving', () {
    expect(RuleSet.basic.types, [
      UnitType.army,
      UnitType.destroyer,
      UnitType.transport,
      UnitType.cruiser,
      UnitType.battleship,
    ]);
    final s = GameState.fromJson(
      jsonDecode(jsonEncode(game().toJson())) as Map<String, dynamic>,
    );
    expect(s.rules, same(RuleSet.basic));
    final view = viewFor(s, 0);
    expect(PlayerView.fromJson(view.toJson()).rules, same(RuleSet.basic));
    expect(() => RuleSet.byId('advanced-9'), throwsFormatException);
    for (final rules in RuleSet.all) {
      expect(RuleSet.byId(rules.id), same(rules));
      // Everybody who is carried or carries exists as well.
      for (final t in rules.types) {
        if (rules[t].hosts.isNotEmpty) {
          expect(rules[t].hosts.any(rules.has), isTrue);
        }
      }
    }
  });

  test('what does not exist cannot be built', () {
    final s = game();
    final city = s.cities.values.firstWhere((c) => c.owner == 0).pos;
    for (final type in UnitType.values) {
      final result = applyCommand(s, 0, SetProduction(city, type));
      expect(
        result is Applied,
        RuleSet.basic.buildable.contains(type),
        reason: type.name,
      );
    }
    expect(
      (applyCommand(s, 0, SetAirRoute(city, city)) as Rejected).reason,
      Violation.invalidTarget,
    );
  });

  test('every unit takes the same time, however often it is built', () {
    var s = game();
    final city = s.cities.values.firstWhere((c) => c.owner == 0).pos;
    s = (applyCommand(
      s,
      0,
      SetProduction(city, UnitType.army),
    ) as Applied).state;
    final built = <int>[];
    while (s.turn < 20) {
      final before = s.unitsOf(0).length;
      s = (applyCommand(s, s.currentPlayer, const EndTurn()) as Applied).state;
      if (s.unitsOf(0).length > before) built.add(s.turn);
    }
    expect(built, [7, 13, 19]);
  });
}
