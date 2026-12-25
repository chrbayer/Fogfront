import 'dart:io';

import 'package:empire_app/sound/sounds.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  const moved = UnitMoved(0, UnitType.army, 1, 2, unit: 4);
  Combat fight(UnitType attacker, {required bool won}) => Combat(
    pos: 2,
    attackerOwner: 0,
    attacker: attacker,
    defenderOwner: 1,
    defender: UnitType.army,
    attackerWon: won,
    survivorHp: 1,
  );

  test('every sound has its file', () {
    for (final s in Sound.values) {
      expect(File('assets/sounds/${s.name}.wav').existsSync(), isTrue);
    }
  });

  test('of several events the most important one is heard', () {
    expect(soundsOf(const [], 0), (null, null));
    expect(soundsOf(const [moved], 0), (Sound.march, null));
    // Nobody hears the steps of others.
    expect(soundsOf(const [moved], 1), (null, null));
    expect(soundsOf([moved, fight(UnitType.army, won: true)], 0), (
      Sound.guns,
      null,
    ));
    expect(soundsOf([fight(UnitType.battleship, won: false)], 0), (
      Sound.cannon,
      Sound.explosion,
    ));
  });

  test('a captured city sounds different to both sides', () {
    const events = [
      CityAttacked(2, 0, UnitType.army, 1, CityAttackResult.captured),
    ];
    expect(soundsOf(events, 0), (Sound.guns, Sound.capture));
    expect(soundsOf(events, 1), (Sound.guns, Sound.alarm));
  });

  test('switching off is silent and remembered', () async {
    final storage = MemoryStorage();
    final played = <Sound>[];
    TestWidgetsFlutterBinding.ensureInitialized();
    final s = Sounds();
    await s.start(storage);
    s.output = played.add;
    s.play(Sound.turn);
    s.toggle();
    s.play(Sound.turn);
    expect(played, [Sound.turn]);
    final next = Sounds();
    await next.start(storage);
    expect(next.on, isFalse);
  });
}
