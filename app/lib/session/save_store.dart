import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'game_session.dart';

/// What the list of saved games shows.
class SaveInfo {
  const SaveInfo(this.id, this.names, this.turn, this.savedAt, this.isOver);

  SaveInfo.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      names = (j['names'] as List).cast<String>(),
      turn = j['turn'] as int,
      savedAt = DateTime.fromMillisecondsSinceEpoch(j['savedAt'] as int),
      isOver = j['over'] as bool;

  final String id;
  final List<String> names;
  final int turn;
  final DateTime savedAt;
  final bool isOver;

  Map<String, dynamic> toJson() => {
    'id': id,
    'names': names,
    'turn': turn,
    'savedAt': savedAt.millisecondsSinceEpoch,
    'over': isOver,
  };
}

/// Where texts are kept between two starts of the app.
abstract class TextStorage {
  Future<Set<String>> keys();
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class PreferencesStorage implements TextStorage {
  final _prefs = SharedPreferencesAsync();

  @override
  Future<Set<String>> keys() => _prefs.getKeys();
  @override
  Future<String?> read(String key) => _prefs.getString(key);
  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);
  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

class SaveStore {
  SaveStore(this._storage);

  final TextStorage _storage;

  // Saves run one after another, so an older one never overwrites a newer one.
  Future<void> _last = Future.value();

  /// Newest first. Unreadable entries are left out.
  Future<List<SaveInfo>> list() async {
    final infos = <SaveInfo>[];
    for (final key in await _storage.keys()) {
      if (!key.startsWith('info.')) continue;
      final text = await _storage.read(key);
      if (text == null) continue;
      try {
        infos.add(SaveInfo.fromJson(jsonDecode(text) as Map<String, dynamic>));
      } on Object {
        continue;
      }
    }
    return infos..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  /// Returns null if the game is missing or cannot be read.
  Future<LocalSession?> load(String id) async {
    final text = await _storage.read('game.$id');
    if (text == null) return null;
    try {
      return LocalSession.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } on Object {
      // Damaged or from a different version.
      return null;
    }
  }

  Future<void> save(LocalSession session) {
    final game = jsonEncode(session.toJson());
    final info = SaveInfo(
      session.id,
      session.names,
      session.turn,
      DateTime.now(),
      session.isOver,
    );
    final done = _last.then((_) async {
      await _storage.write('game.${session.id}', game);
      await _storage.write('info.${session.id}', jsonEncode(info.toJson()));
    });
    _last = done.catchError((_) {});
    return done;
  }

  Future<void> delete(String id) async {
    await _last;
    await _storage.remove('info.$id');
    await _storage.remove('game.$id');
  }
}
