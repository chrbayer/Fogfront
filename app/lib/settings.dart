import 'dart:async';

import 'package:flutter/foundation.dart';

import 'session/save_store.dart';

/// What the player likes to see, on this device.
final settings = Settings();

enum Setting {
  /// The chances of possible attacks on the map.
  odds(true),

  /// Where the active unit can get to.
  reach(true),

  /// The small map in the corner.
  overview(true),

  /// The names of the cities on the map.
  cityNames(true),

  /// Smoke and wrecks after fights, and water that moves.
  liveMap(true),

  /// Signs and stronger colours to tell the players apart.
  signs(false),

  /// What others did in sight, shown at the begin of a turn.
  enemyMoves(true),

  /// Vibration for fights, losses and the begin of a turn.
  vibration(true),

  /// Music on the start page. Never heard while all sounds are off.
  music(true),

  /// Quiet waves and wind during a game, depending on what the map shows.
  ambience(true);

  const Setting(this.initially);
  final bool initially;
  String get _key => 'settings.$name';
}

/// How loud something is, on this device.
enum Volume {
  effects,
  music,
  ambience;

  /// Quieter than this, the switch is meant for.
  static const min = 0.1;
  String get _key => 'volume.$name';
}

class Settings extends ChangeNotifier {
  TextStorage? _storage;
  final Map<Setting, bool> _values = {};
  final Map<Volume, double> _volumes = {};

  static const _captured = 'settings.captured';

  /// The name of what captured cities build at once, null to be asked.
  String? get captured => _build;
  String? _build;

  set captured(String? type) {
    _build = type;
    notifyListeners();
    unawaited(_storage?.write(_captured, type ?? '').catchError((_) {}));
  }

  static const _lastGame = 'settings.newGame';

  /// What the form for a new game said last, as text.
  String? get lastGame => _game;
  String? _game;

  set lastGame(String? text) {
    _game = text;
    unawaited(_storage?.write(_lastGame, text ?? '').catchError((_) {}));
  }

  bool operator [](Setting s) => _values[s] ?? s.initially;

  /// Where the slider stands, up to 1.
  double volume(Volume v) => _volumes[v] ?? 1;

  /// What the sound is multiplied with. Ears judge in ratios, so half way
  /// down is much less than half.
  double gain(Volume v) => volume(v) * volume(v);

  void setVolume(Volume v, double value) {
    _volumes[v] = value;
    notifyListeners();
    unawaited(_storage?.write(v._key, '$value').catchError((_) {}));
  }

  Future<void> start(TextStorage storage) async {
    _storage = storage;
    try {
      for (final s in Setting.values) {
        final text = await storage.read(s._key);
        if (text != null) _values[s] = text != 'off';
      }
      final build = await storage.read(_captured);
      if (build != null) _build = build.isEmpty ? null : build;
      _game = await storage.read(_lastGame);
      for (final v in Volume.values) {
        final value = double.tryParse(await storage.read(v._key) ?? '');
        if (value != null) _volumes[v] = value.clamp(Volume.min, 1);
      }
      notifyListeners();
    } on Object catch (e) {
      debugPrint('Settings not readable: $e');
    }
  }

  void toggle(Setting s) {
    final on = _values[s] = !this[s];
    notifyListeners();
    unawaited(_storage?.write(s._key, on ? 'on' : 'off').catchError((_) {}));
  }
}
