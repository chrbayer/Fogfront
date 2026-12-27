import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../settings.dart';
import 'ogg.dart';
import 'sounds.dart';

/// What goes on and on; the files in assets/music have the same names.
enum Track {
  title,
  sea,
  deep,
  land,
  fog,
  forest,
  mountain,
  desert,
  river,
  swamp,
  port,
  work,
  waste,
  orbit,
  oil,
}

/// What plays the tracks; replaced in tests.
abstract interface class MusicOutput {
  /// From the beginning, over and over.
  Future<void> play(Track track);
  Future<void> stop(Track track);
  Future<void> setVolume(Track track, double volume);

  /// Everything that plays right now.
  Future<void> pause();
  Future<void> resume();

  /// Whether another app plays music.
  Future<bool> othersPlay();
}

/// Music before a game and quiet sounds of the landscape during it. Silent
/// until [Music.start] was called.
final music = Music();

class Music with WidgetsBindingObserver {
  /// From silence to full takes two seconds, too fine to hear the steps.
  static const _step = 1 / 50;
  static const _stepTime = Duration(milliseconds: 40);

  /// Own sounds may still ring out, so others are asked for twice.
  static const _patience = Duration(seconds: 3);

  MusicOutput? _output;
  int _games = 0;

  /// Null in a game that has not shown its map yet.
  Map<Track, double>? _scene;

  /// Every track that plays or is paused, with its share of the sound. The
  /// volume is the square root of it: then the loudness stays the same while
  /// one goes over into the other.
  final Map<Track, double> _levels = {};

  /// How loud the player wanted each of them when it was last set.
  final Map<Track, double> _gains = {};
  bool _paused = false;
  bool _visible = true;
  bool _busy = false;

  /// Whether something changed while [_run] may already have been finished.
  bool _again = false;
  bool _waitsForTap = false;

  /// What should be heard, from 0 to 1.
  Map<Track, double> get _wanted {
    if (!_visible || !sounds.on) return const {};
    final title = settings[Setting.music]
        ? const {Track.title: 1.0}
        : const <Track, double>{};
    if (_games == 0) return title;
    if (!settings[Setting.ambience]) return const {};
    // The title goes on until there is something to go over into.
    return _scene ?? (_levels.containsKey(Track.title) ? title : const {});
  }

  /// Whether the player has switched [track] off: then it ends at once.
  bool _isOff(Track track) =>
      !sounds.on ||
      !settings[track == Track.title ? Setting.music : Setting.ambience];

  /// Sets how much of [track] is heard, as far as the player wants it loud.
  Future<void> _setLevel(MusicOutput out, Track track, double level) {
    final gain = _gains[track] = _gainOf(track);
    return out.setVolume(track, math.sqrt(level) * gain);
  }

  double _gainOf(Track track) =>
      settings.gain(track == Track.title ? Volume.music : Volume.ambience);

  /// Call it once the settings are known, or it is heard although it is off.
  void start([MusicOutput? output]) {
    _output =
        output ??
        (!kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? _AndroidOutput()
            : _AssetOutput());
    WidgetsBinding.instance.addObserver(this);
    sounds.addListener(_settle);
    settings.addListener(_settle);
    kIsWeb ? _waitForTap() : _settle();
  }

  @visibleForTesting
  void dispose() {
    _output = null;
    WidgetsBinding.instance.removeObserver(this);
    sounds.removeListener(_settle);
    settings.removeListener(_settle);
  }

  /// A game is on screen: the title fades out.
  void enterGame() {
    _games++;
    _scene = null;
    _settle();
  }

  void leaveGame() {
    _games--;
    _scene = null;
    _settle();
  }

  /// What the map shows, as shares from 0 to 1. Nothing at all is silent.
  void showScene(Map<Track, double> shares) {
    // In coarse steps, so that small movements change nothing.
    final scene = {
      for (final MapEntry(key: track, value: share) in shares.entries)
        if (share > 0.03) track: math.max(1, (20 * share).round()) / 20,
    };
    if (mapEquals(scene, _scene)) return;
    _scene = scene;
    _settle();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _settle();
  }

  void _settle() {
    if (_busy) _again = true;
    if (_busy || _waitsForTap || _output == null) return;
    _busy = true;
    unawaited(
      _run().whenComplete(() {
        _busy = false;
        if (!_again) return;
        _again = false;
        _settle();
      }),
    );
  }

  /// Goes on until what is heard is what is wanted. A device without working
  /// sound must never disturb the game.
  Future<void> _run() async {
    try {
      while (_output != null && await _approach(_output!)) {}
    } on Object catch (e) {
      debugPrint('Music failed: $e');
      _levels.clear();
      _paused = false;
      if (kIsWeb) _waitForTap();
    }
  }

  /// One step towards what is wanted. False if there is nothing left to do.
  Future<bool> _approach(MusicOutput out) async {
    if (!_visible) {
      if (_paused || _levels.isEmpty) return false;
      _paused = true;
      await out.pause();
      return true;
    }
    if (_levels.keys.where(_isOff).firstOrNull case final track?) {
      _levels.remove(track);
      await out.stop(track);
      return true;
    }
    final wanted = _wanted;
    if (_levels.isEmpty) _paused = false;
    if (wanted.isEmpty && _levels.isEmpty) return false;
    if (wanted.isNotEmpty && (_paused || _levels.isEmpty)) {
      if (await out.othersPlay()) {
        await Future<void>.delayed(_patience);
        if (!mapEquals(wanted, _wanted)) return true;
        // Until the next time something changes.
        if (await out.othersPlay()) return false;
      }
      if (!_visible) return true;
    }
    if (_paused) {
      _paused = false;
      await out.resume();
      return true;
    }
    final goals = {
      for (final t in Track.values)
        if (wanted.containsKey(t) || _levels.containsKey(t))
          t: wanted[t] ?? 0.0,
    };
    for (final MapEntry(key: track, value: level) in {..._levels}.entries) {
      if (_gains[track] != _gainOf(track)) await _setLevel(out, track, level);
    }
    var steps = 0;
    for (final MapEntry(key: track, value: goal) in goals.entries) {
      if (!_levels.containsKey(track)) {
        // None of them has a soft beginning of its own.
        await _setLevel(out, track, 0);
        await out.play(track);
        _levels[track] = 0;
      }
      final way = (goal - _levels[track]!).abs();
      steps = math.max(steps, (way / _step - 1e-6).ceil());
    }
    for (final MapEntry(key: track, value: goal) in goals.entries) {
      final now = _levels[track]!;
      if (steps == 0 && goal == 0) {
        _levels.remove(track);
        await out.stop(track);
      } else if (now != goal) {
        // All of them arrive at the same time.
        final next = steps <= 1 ? goal : now + (goal - now) / steps;
        _levels[track] = next;
        await _setLevel(out, track, next);
      }
    }
    if (steps > 0) await Future<void>.delayed(_stepTime);
    return steps > 0;
  }

  /// Browsers allow no sound before the first tap.
  void _waitForTap() {
    if (_waitsForTap) return;
    _waitsForTap = true;
    late final PointerRoute route;
    route = (event) {
      if (event is! PointerUpEvent) return;
      GestureBinding.instance.pointerRouter.removeGlobalRoute(route);
      _waitsForTap = false;
      _settle();
    };
    GestureBinding.instance.pointerRouter.addGlobalRoute(route);
  }
}

/// Has Android go round without a gap, which its usual player cannot do.
class _AndroidOutput implements MusicOutput {
  static const _channel = MethodChannel('fogfront/audio');

  Map<String, Object> _of(Track track, [double? volume]) => {
    'asset': 'assets/music/${track.name}.ogg',
    'volume': ?volume,
  };

  @override
  Future<void> play(Track track) => _channel.invokeMethod('play', _of(track));
  @override
  Future<void> stop(Track track) => _channel.invokeMethod('stop', _of(track));
  @override
  Future<void> setVolume(Track track, double volume) =>
      _channel.invokeMethod('volume', _of(track, volume));
  @override
  Future<void> pause() => _channel.invokeMethod('pause');
  @override
  Future<void> resume() => _channel.invokeMethod('resume');
  @override
  Future<bool> othersPlay() async =>
      await _channel.invokeMethod<bool>('busy') ?? false;
}

class _AssetOutput implements MusicOutput {
  final Map<Track, AudioPlayer> _players = {};
  final Set<Track> _playing = {};

  Future<AudioPlayer> _open(Track track) async {
    if (_players[track] case final player?) return player;
    final player = AudioPlayer();
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setSource(
      AssetSource('music/${track.name}.${playsOgg ? 'ogg' : 'mp3'}'),
    );
    return _players[track] = player;
  }

  @override
  Future<void> play(Track track) async {
    final player = await _open(track);
    await player.seek(Duration.zero);
    await player.resume();
    _playing.add(track);
  }

  @override
  Future<void> stop(Track track) async {
    _playing.remove(track);
    await _players[track]?.stop();
  }

  @override
  Future<void> setVolume(Track track, double volume) async =>
      (await _open(track)).setVolume(volume);

  @override
  Future<void> pause() async {
    for (final track in _playing) {
      await _players[track]?.pause();
    }
  }

  @override
  Future<void> resume() async {
    for (final track in _playing) {
      await _players[track]?.resume();
    }
  }

  @override
  Future<bool> othersPlay() async => false;
}
