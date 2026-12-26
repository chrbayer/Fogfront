import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../settings.dart';
import 'ogg.dart';
import 'sounds.dart';

/// What plays the piece; replaced in tests.
abstract interface class MusicOutput {
  /// From the beginning, over and over.
  Future<void> play();
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> setVolume(double volume);

  /// Whether another app plays music.
  Future<bool> othersPlay();
}

/// Music for the start page and everything before a game. Silent until
/// [start] was called.
final music = Music();

enum _State { stopped, playing, paused }

class Music with WidgetsBindingObserver {
  static const _fadeSteps = 15;
  static const _fadeStep = Duration(milliseconds: 100);

  /// Own sounds may still ring out, so others are asked for twice.
  static const _patience = Duration(seconds: 3);

  MusicOutput? _output;
  _State _state = _State.stopped;
  int _games = 0;
  bool _visible = true;
  bool _busy = false;
  bool _waitsForTap = false;

  bool get _wanted =>
      _games == 0 && _visible && sounds.on && settings[Setting.music];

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

  /// A game is on screen: the music fades out.
  void enterGame() {
    _games++;
    _settle();
  }

  void leaveGame() {
    _games--;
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
    if (_busy || _waitsForTap || _output == null) return;
    _busy = true;
    unawaited(_run().whenComplete(() => _busy = false));
  }

  /// Goes on until what is heard is what is wanted. A device without working
  /// sound must never disturb the game.
  Future<void> _run() async {
    try {
      while (_output != null && await _step(_output!)) {}
    } on Object catch (e) {
      debugPrint('Music failed: $e');
      _state = _State.stopped;
      if (kIsWeb) _waitForTap();
    }
  }

  /// False if there is nothing left to do.
  Future<bool> _step(MusicOutput out) async {
    if (_wanted) {
      if (_state == _State.playing) return false;
      if (await out.othersPlay()) {
        await Future<void>.delayed(_patience);
        if (!_wanted) return true;
        // Until the next time the app or this page comes back.
        if (await out.othersPlay()) return false;
      }
      await out.setVolume(0);
      _state == _State.paused ? await out.resume() : await out.play();
      _state = _State.playing;
      // The loop has no soft beginning of its own.
      for (var i = 1; i <= _fadeSteps && _wanted; i++) {
        await out.setVolume(i / _fadeSteps);
        await Future<void>.delayed(_fadeStep);
      }
      return true;
    }
    switch (_state) {
      case _State.stopped:
        return false;
      case _State.paused when !_visible:
        return false;
      case _State.playing when !_visible:
        await out.pause();
        _state = _State.paused;
      case _State.playing when _games > 0:
        for (var i = _fadeSteps - 1; i >= 0 && _visible; i--) {
          await out.setVolume(i / _fadeSteps);
          await Future<void>.delayed(_fadeStep);
          if (_wanted) {
            await out.setVolume(1);
            return true;
          }
        }
        await out.stop();
        _state = _State.stopped;
      case _:
        await out.stop();
        _state = _State.stopped;
    }
    return true;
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

  @override
  Future<void> play() =>
      _channel.invokeMethod('play', 'assets/music/title.ogg');
  @override
  Future<void> pause() => _channel.invokeMethod('pause');
  @override
  Future<void> resume() => _channel.invokeMethod('resume');
  @override
  Future<void> stop() => _channel.invokeMethod('stop');
  @override
  Future<void> setVolume(double volume) =>
      _channel.invokeMethod('volume', volume);
  @override
  Future<bool> othersPlay() async =>
      await _channel.invokeMethod<bool>('busy') ?? false;
}

class _AssetOutput implements MusicOutput {
  AudioPlayer? _player;

  Future<AudioPlayer> _open() async {
    if (_player case final player?) return player;
    final player = AudioPlayer();
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setSource(
      AssetSource('music/title.${playsOgg ? 'ogg' : 'mp3'}'),
    );
    return _player = player;
  }

  @override
  Future<void> play() async {
    final player = await _open();
    await player.seek(Duration.zero);
    await player.resume();
  }

  @override
  Future<void> pause() async => _player?.pause();
  @override
  Future<void> resume() async => (await _open()).resume();
  @override
  Future<void> stop() async => _player?.stop();
  @override
  Future<void> setVolume(double volume) async =>
      (await _open()).setVolume(volume);

  @override
  Future<bool> othersPlay() async => false;
}
