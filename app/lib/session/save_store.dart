import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'campaign.dart';
import 'career.dart';
import 'game_session.dart';
import 'workshop.dart';

/// What the list of saved games shows.
class SaveInfo {
  const SaveInfo(
    this.id,
    this.names,
    this.turn,
    this.savedAt,
    this.isOver, {
    this.rules,
    this.isGuided = false,
    this.mission,
    this.own,
  });

  SaveInfo.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      names = (j['names'] as List).cast<String>(),
      turn = j['turn'] as int,
      savedAt = DateTime.fromMillisecondsSinceEpoch(j['savedAt'] as int),
      isOver = j['over'] as bool,
      rules = j['rules'] as String?,
      isGuided = j['guided'] as bool? ?? false,
      mission = MissionId.values.asNameMap()[j['mission']],
      own = j['own'] as String?;

  final String id;
  final List<String> names;
  final int turn;
  final DateTime savedAt;
  final bool isOver;

  /// The id of the rule set. Missing until an old game is saved again.
  final String? rules;
  final bool isGuided;

  /// Null outside of the missions of the game.
  final MissionId? mission;

  /// What a mission or map made by a player is called.
  final String? own;

  Map<String, dynamic> toJson() => {
    'id': id,
    'names': names,
    'turn': turn,
    'savedAt': savedAt.millisecondsSinceEpoch,
    'over': isOver,
    'rules': ?rules,
    if (isGuided) 'guided': true,
    'mission': ?mission?.name,
    'own': ?own,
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

  /// How finished games ended.
  late final career = Career(_storage);

  /// How far the player has come in the campaign.
  late final campaign = Campaign(_storage);

  /// What the player has made.
  late final workshop = Workshop(_storage);

  /// Counts up whenever a game has been saved.
  static final saved = ValueNotifier(0);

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
      rules: session.view.rules.id,
      isGuided: session.guide != null,
      mission: switch (session.mission?.id) {
        final MissionId id => id,
        _ => null,
      },
      own: switch (session.mission?.id) {
        OwnMission(:final draft) => draft.name,
        _ => session.map?.name,
      },
    );
    final done = _last.then((_) async {
      await _storage.write('game.${session.id}', game);
      await _storage.write('info.${session.id}', jsonEncode(info.toJson()));
      saved.value++;
    });
    _last = done.catchError((_) {});
    return done;
  }

  /// All readable games, for a backup.
  Future<List<Map<String, dynamic>>> export() async => [
    for (final info in await list())
      if (await _storage.read('game.${info.id}') case final game?)
        {'info': info.toJson(), 'game': jsonDecode(game)},
  ];

  /// Takes over games from a backup, unless the state here is newer. Returns
  /// how many. Unreadable ones are left out.
  Future<int> import(List<Map<String, dynamic>> games) async {
    await _last;
    final known = {for (final i in await list()) i.id: i.savedAt};
    var count = 0;
    for (final g in games) {
      final SaveInfo info;
      final LocalSession session;
      try {
        info = SaveInfo.fromJson(g['info'] as Map<String, dynamic>);
        session = LocalSession.fromJson(g['game'] as Map<String, dynamic>);
      } on Object {
        continue;
      }
      if (session.id != info.id) continue;
      if (known[info.id] case final here? when !info.savedAt.isAfter(here)) {
        continue;
      }
      await _storage.write('game.${info.id}', jsonEncode(session.toJson()));
      await _storage.write('info.${info.id}', jsonEncode(info.toJson()));
      count++;
    }
    return count;
  }

  Future<void> delete(String id) async {
    await _last;
    await _storage.remove('info.$id');
    await _storage.remove('game.$id');
  }
}
