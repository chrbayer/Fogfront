import 'ground.dart';
import 'ruleset.dart';

/// Chance from 0 to 1 that [attacker] with [hp] beats a [defender], which is
/// assumed to be undamaged unless [defenderHp] says otherwise. [attack] and
/// [defense] are the combat efficiencies of the players, [ground] is what the
/// defender stands on. For [dugIn] and [shift] see [RuleSet.hitChanceFor].
double winChance(
  RuleSet rules,
  UnitType attacker,
  int hp,
  UnitType defender, {
  int? defenderHp,
  int attack = Efficiency.normal,
  int defense = Efficiency.normal,
  Ground ground = Ground.clear,
  bool dugIn = false,
  int shift = 0,
}) {
  int hits(int points, int damage) => (points + damage - 1) ~/ damage;
  final toWin = hits(defenderHp ?? rules[defender].hp, rules[attacker].damage);
  final toLose = hits(hp, rules[defender].damage);
  final p =
      rules.hitChanceFor(
        attacker,
        defender,
        attack: attack,
        defense: defense,
        ground: ground,
        dugIn: dugIn,
        shift: shift,
      ) /
      100;
  // row[l]: chance to win with l hits left to lose and w left to win.
  var row = [0.0, for (var l = 1; l <= toLose; l++) 1.0];
  for (var w = 1; w <= toWin; w++) {
    final next = List.filled(toLose + 1, 0.0);
    for (var l = 1; l <= toLose; l++) {
      next[l] = p * row[l] + (1 - p) * next[l - 1];
    }
    row = next;
  }
  return row[toLose];
}

/// Chance from 0 to 1 that one salvo of [shooter] destroys an undamaged
/// [target]. Every shot has to hit. Missiles strike the same way.
double salvoChance(RuleSet rules, UnitType shooter, UnitType target) {
  final explodes = rules[shooter].explodes;
  final p =
      (explodes
          ? rules.hitChanceFor(shooter, target)
          : rules.fireChanceFor(shooter, target)) /
      100;
  final damage = explodes ? rules[shooter].damage : rules[shooter].fireDamage;
  var chance = 1.0;
  for (var hp = rules[target].hp; hp > 0; hp -= damage) {
    chance *= p;
  }
  return chance;
}
