import 'dart:async';

import 'package:flutter/foundation.dart';

import 'session/save_store.dart';

/// What the player likes to see, on this device.
final settings = Settings();

class Settings extends ChangeNotifier {
  static const _oddsKey = 'settings.odds';

  TextStorage? _storage;
  bool _showOdds = true;

  /// Whether the map shows the chances of possible attacks.
  bool get showOdds => _showOdds;

  Future<void> start(TextStorage storage) async {
    _storage = storage;
    try {
      _showOdds = await storage.read(_oddsKey) != 'off';
      notifyListeners();
    } on Object catch (e) {
      debugPrint('Settings not readable: $e');
    }
  }

  void toggleOdds() {
    _showOdds = !_showOdds;
    notifyListeners();
    unawaited(
      _storage?.write(_oddsKey, _showOdds ? 'on' : 'off').catchError((_) {}),
    );
  }
}
