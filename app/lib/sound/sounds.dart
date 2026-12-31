import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

import '../session/save_store.dart';
import '../settings.dart';

/// Every sound of the app; the files in assets/sounds have the same names.
enum Sound {
  tap,
  march,
  drive,
  sail,
  fly,
  guns,
  cannon,
  explosion,
  launch,
  nuke,
  built,
  supply,
  shortage,
  turn,
  sighted,
  alarm,
  capture,
  victory,
  defeat,
}

/// The one place that makes noise. Silent until [start] was called, so tests
/// need no sound card.
final sounds = Sounds();

class Sounds extends ChangeNotifier {
  static const _key = 'settings.sound';

  TextStorage? _storage;
  bool _on = true;

  /// What actually plays; null for silence.
  void Function(Sound sound)? output;
  final Map<Sound, AudioPlayer> _players = {};

  bool get on => _on;

  Future<void> start(TextStorage storage) async {
    _storage = storage;
    output = _playFile;
    try {
      _on = await storage.read(_key) != 'off';
      notifyListeners();
      // Music of other apps goes on.
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    } on Object catch (e) {
      debugPrint('Sound setup failed: $e');
    }
  }

  void toggle() {
    _on = !_on;
    notifyListeners();
    unawaited(_storage?.write(_key, _on ? 'on' : 'off').catchError((_) {}));
    if (_on) play(Sound.tap);
  }

  void play(Sound? sound) {
    if (_on && sound != null) output?.call(sound);
  }

  /// Ends [sound] early if it still plays.
  void stop(Sound sound) => unawaited(
    _players[sound]?.stop().catchError(
      (Object e) => debugPrint('Sound ${sound.name} does not stop: $e'),
    ),
  );

  /// Plays what can be heard of [events], as far as it concerns [player].
  /// With [last], a tune for the end of the game follows instead of the outcome.
  void playEvents(List<GameEvent> events, int player, {bool last = false}) {
    final (first, second) = soundsOf(events, player);
    play(first);
    // The outcome is heard after the fight.
    if (second != null && !last && output != null) {
      Timer(const Duration(milliseconds: 650), () => play(second));
    }
  }

  void _playFile(Sound sound) => unawaited(_tryPlay(sound));

  /// A device without working sound must never disturb the game.
  Future<void> _tryPlay(Sound sound) async {
    try {
      var player = _players[sound];
      if (player == null) {
        player = _players[sound] = AudioPlayer();
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('sounds/${sound.name}.wav'));
      } else {
        await player.stop();
      }
      await player.setVolume(settings.gain(Volume.effects));
      await player.resume();
    } on Object catch (e) {
      debugPrint('Sound ${sound.name} failed: $e');
    }
  }
}

bool _isMissile(UnitType type) =>
    type == UnitType.shortMissile || type == UnitType.longMissile;

/// What happened and how it ended, for everything seen at the same time.
/// Only the most important of several events is heard.
@visibleForTesting
(Sound?, Sound?) soundsOf(List<GameEvent> events, int player) {
  Sound? noise, outcome;
  var noiseRank = 0, outcomeRank = 0;
  void hear(Sound sound, int rank) {
    if (rank > noiseRank) (noise, noiseRank) = (sound, rank);
  }

  void result(Sound sound, int rank) {
    if (rank > outcomeRank) (outcome, outcomeRank) = (sound, rank);
  }

  bool ship(UnitType type) => switch (type) {
    UnitType.army ||
    UnitType.fighter ||
    UnitType.tank ||
    UnitType.bomber ||
    UnitType.airbase ||
    UnitType.lightArtillery ||
    UnitType.heavyArtillery ||
    UnitType.antiAir ||
    UnitType.truck ||
    UnitType.helicopter ||
    UnitType.engineer ||
    UnitType.port ||
    UnitType.fort ||
    UnitType.scoutSatellite ||
    UnitType.armedSatellite ||
    UnitType.shortMissile ||
    UnitType.longMissile ||
    UnitType.shortNuke ||
    UnitType.longNuke ||
    UnitType.oilfield ||
    UnitType.supply ||
    UnitType.airTransport => false,
    _ => true,
  };

  for (final e in events) {
    switch (e) {
      case Combat():
        ship(e.attacker) ||
                ship(e.defender) ||
                e.attacker == UnitType.tank ||
                e.attacker == UnitType.bomber
            ? hear(Sound.cannon, 6)
            : hear(Sound.guns, 5);
        final lost = e.attackerWon ? e.defenderOwner : e.attackerOwner;
        if (lost == player) result(Sound.explosion, 2);
      case NuclearStrike(:final worked):
        // Heard all over the world.
        worked ? hear(Sound.nuke, 9) : hear(Sound.explosion, 7);
      case Shelled():
        _isMissile(e.shooter)
            ? hear(Sound.explosion, 7)
            : hear(Sound.cannon, 6);
        if (e.destroyed && e.targetOwner == player) {
          result(Sound.explosion, 2);
        }
      case CityAttacked(:final attacker) when _isMissile(attacker):
        hear(Sound.explosion, 7);
      case CityAttacked():
        ship(e.attacker) ||
                e.attacker == UnitType.lightArtillery ||
                e.attacker == UnitType.heavyArtillery ||
                e.attacker == UnitType.tank ||
                e.attacker == UnitType.bomber
            ? hear(Sound.cannon, 6)
            : hear(Sound.guns, 5);
        if (e.result == CityAttackResult.captured) {
          if (e.attackerOwner == player) {
            result(Sound.capture, 3);
          } else if (e.previousOwner == player) {
            result(Sound.alarm, 4);
          }
        }
      case MineStruck():
        hear(Sound.explosion, 7);
      case UnitLost():
        hear(Sound.explosion, 4);
      case EnemySighted() || CityDiscovered():
        hear(Sound.sighted, 3);
      // Up there it is silent.
      case UnitMoved(type: UnitType.scoutSatellite || UnitType.armedSatellite):
        break;
      case UnitMoved(:final owner, :final type) when owner == player:
        hear(switch (type) {
          UnitType.army || UnitType.engineer => Sound.march,
          UnitType.tank ||
          UnitType.lightArtillery ||
          UnitType.heavyArtillery ||
          UnitType.antiAir ||
          UnitType.truck => Sound.drive,
          UnitType.fighter ||
          UnitType.bomber ||
          UnitType.helicopter ||
          UnitType.airTransport ||
          UnitType.shortMissile ||
          UnitType.longMissile ||
          UnitType.shortNuke ||
          UnitType.longNuke => Sound.fly,
          _ => Sound.sail,
        }, 1);
      default:
    }
  }
  return (noise, outcome);
}

/// The worst or best news of the [report], otherwise the signal to begin.
Sound turnSound(List<GameEvent> report, int player) {
  bool any(bool Function(GameEvent e) test) => report.any(test);
  if (any((e) => e is CityAttacked && e.previousOwner == player)) {
    return Sound.alarm;
  }
  if (any((e) => e is SuppliesLost)) return Sound.shortage;
  if (any((e) => e is UnitBuilt || e is WorkDone)) return Sound.built;
  return any((e) => e is SupplyUsed) ? Sound.supply : Sound.turn;
}
