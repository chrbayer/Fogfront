import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  const shot = Shelled(
    pos: 1,
    from: 2,
    shooterOwner: 0,
    shooter: UnitType.battleship,
    targetOwner: 1,
    target: UnitType.army,
    damage: 1,
    hpLeft: 0,
  );

  Combat fight({required bool won, int attacker = 0}) => Combat(
    pos: 1,
    attackerOwner: attacker,
    attacker: UnitType.fighter,
    defenderOwner: 1 - attacker,
    defender: UnitType.army,
    attackerWon: won,
    survivorHp: 1,
  );

  FightRecord told(int player, List<GameEvent> events) => events.fold(
    const FightRecord(),
    (record, event) => record.after(event, player),
  );

  test('a fight counts for both sides, the other way round', () {
    final events = [
      fight(won: true),
      fight(won: true),
      fight(won: false),
      fight(won: true, attacker: 1),
    ];
    final a = told(0, events), b = told(1, events);
    expect(a.attack, (won: 2, lost: 1));
    expect(a.defense, (won: 0, lost: 1));
    expect(a.units[UnitType.fighter]!.attack, (won: 2, lost: 1));
    expect(a.units[UnitType.army]!.defense, (won: 0, lost: 1));
    expect(b.total, (won: a.total.lost, lost: a.total.won));
    // Somebody who only watches.
    expect(told(2, events).units, isEmpty);
  });

  test('cities and shells are counted apart', () {
    CityAttacked city(CityAttackResult result, {int by = 0, int? of = 1}) =>
        CityAttacked(5, by, UnitType.army, of, result);
    final events = [
      city(CityAttackResult.captured, of: null),
      city(CityAttackResult.repelled),
      city(CityAttackResult.unitDestroyed),
      city(CityAttackResult.missed),
      city(CityAttackResult.captured, by: 1, of: 0),
      city(CityAttackResult.repelled, by: 1, of: 0),
      shot,
    ];
    final a = told(0, events), b = told(1, events);
    expect((a.captured, a.failed, a.bombed), (1, 1, 1));
    expect((a.cityLost, a.held), (1, 1));
    expect((b.captured, b.failed, b.held, b.cityLost), (1, 1, 1, 0));
    expect(a.fire, (won: 1, lost: 0));
    expect(b.fire, (won: 0, lost: 1));
    expect(a.units, isEmpty);
  });

  test('a real fight is counted, sent and saved', () {
    final g = TestGame('0###1');
    final army = g.add(0, UnitType.army, 1, 0);
    g.add(1, UnitType.army, 2, 0);
    g.run(MoveUnit(army, 2));
    final mine = viewFor(g.state, 0).record!,
        theirs = g.state.players[1].record;
    expect(mine.attack.won + mine.attack.lost, 1);
    expect(theirs.defense, (won: mine.attack.lost, lost: mine.attack.won));

    Map<String, dynamic> sent(Map<String, dynamic> j) =>
        jsonDecode(jsonEncode(j)) as Map<String, dynamic>;
    final view = sent(viewFor(g.state, 0).toJson());
    expect(PlayerView.fromJson(view).record!.toJson(), mine.toJson());
    // An older server sends nothing.
    expect(PlayerView.fromJson(view..remove('record')).record, isNull);

    final saved = sent(g.state.toJson());
    expect(
      GameState.fromJson(saved).players[1].record.toJson(),
      theirs.toJson(),
    );
    final review = sent(Review.of(g.state).toJson());
    expect(Review.fromJson(review).records, hasLength(2));
    expect(Review.fromJson(review..remove('records')).records, isEmpty);

    // Games that are under way are counted from now on.
    for (final p in saved['players'] as List) {
      (p as Map).remove('record');
    }
    saved['turn'] = 17;
    final old = GameState.fromJson(saved).players[0].record;
    expect(old.since, 17);
    expect(old.units, isEmpty);
  });
}
