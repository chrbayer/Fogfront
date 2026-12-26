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

  /// Signs and stronger colours to tell the players apart.
  signs(false),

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

class Settings extends ChangeNotifier {
  TextStorage? _storage;
  final Map<Setting, bool> _values = {};

  bool operator [](Setting s) => _values[s] ?? s.initially;

  Future<void> start(TextStorage storage) async {
    _storage = storage;
    try {
      for (final s in Setting.values) {
        final text = await storage.read(s._key);
        if (text != null) _values[s] = text != 'off';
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
