import 'package:empire_app/l10n/app_localizations_de.dart';
import 'package:empire_app/texts.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l = AppLocalizationsDe();
  final rules = newGame(const GameConfig(seed: 0, players: 2)).rules;

  String text(int viewer, {required int hp, int? damage, bool won = false}) =>
      l.describe(
        Combat(
          pos: 0,
          attackerOwner: 0,
          attacker: UnitType.fighter,
          defenderOwner: 1,
          defender: UnitType.transport,
          attackerWon: won,
          survivorHp: hp,
          survivorDamage: damage,
        ),
        viewer,
        ['Anna', 'Ben'],
        rules,
      )!;

  test('a lost attack tells whether the enemy was damaged', () {
    const lost = 'Angriff verloren: Jäger gegen Transporter (Ben)';
    expect(
      text(0, hp: 1, damage: 2),
      '$lost\nTransporter beschädigt: noch 1 von 3 Trefferpunkten',
    );
    expect(
      text(0, hp: 2, damage: 0),
      '$lost\nTransporter nicht getroffen: weiterhin 2 von 3 Trefferpunkten',
    );
    expect(text(0, hp: 3, damage: 0), '$lost\nTransporter unbeschädigt');
  });

  test('the defender learns the same', () {
    expect(text(1, hp: 1, damage: 1), contains('noch 1 von 3'));
  });

  test('reports of older versions still show what is left', () {
    expect(text(0, hp: 2), contains('noch 2 von 3'));
  });

  test('units with one hit point need no such line', () {
    expect(text(0, hp: 1, damage: 0, won: true), isNot(contains('\n')));
  });
}
