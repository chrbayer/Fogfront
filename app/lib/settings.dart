import 'dart:async';

import 'package:empire_core/empire_core.dart';

import 'frame.dart';

/// What the player likes, on this device. Set once at the start.
late AppSettings settings;

enum Setting implements Toggle {
  /// The chances of possible attacks on the map.
  odds('settings.odds'),

  /// Where the active unit can get to.
  reach('settings.reach'),

  /// The small map in the corner.
  overview('settings.overview'),

  /// The names of the cities on the map.
  cityNames('settings.cityNames'),

  /// Smoke and wrecks after fights, and water that moves.
  liveMap('settings.liveMap'),

  /// Signs and stronger colours to tell the players apart.
  signs('settings.signs', initially: false),

  /// What others did in sight, shown at the begin of a turn.
  enemyMoves('settings.enemyMoves'),

  /// Vibration for fights, losses and the begin of a turn.
  vibration('settings.vibration'),

  /// Music on the start page. Never heard while all sounds are off.
  music('settings.music'),

  /// Quiet waves and wind during a game, depending on what the map shows.
  ambience('settings.ambience');

  const Setting(this.key, {this.initially = true});
  @override
  final String key;
  @override
  final bool initially;
}

/// How loud something is.
enum Volume implements Level {
  effects('volume.effects'),
  music('volume.music'),
  ambience('volume.ambience');

  const Volume(this.key);
  @override
  final String key;
  @override
  double get initially => 1;
}

class AppSettings extends Settings {
  AppSettings(this._storage)
    : super(
        _storage,
        Setting.values,
        levels: Volume.values,
        choices: [_captured],
      ) {
    _gameRead = _readGame();
  }

  final TextStorage _storage;
  late final Future<void> _gameRead;

  @override
  Future<void> get ready => Future.wait([super.ready, _gameRead]);

  static final _captured = OneOf('settings.captured', [
    '',
    for (final type in UnitType.values) type.name,
  ], initially: '');

  /// The name of what captured cities build at once, null to be asked.
  String? get captured => switch (choice(_captured)) {
    '' => null,
    final type => type,
  };
  set captured(String? type) => choose(_captured, type ?? '');

  static const _lastGame = 'settings.newGame';

  /// What the form for a new game said last, as text.
  String? get lastGame => _game;
  String? _game;

  set lastGame(String? text) {
    _game = text;
    unawaited(_storage.write(_lastGame, text ?? '').catchError((_) {}));
  }

  Future<void> _readGame() async {
    try {
      final text = await _storage.read(_lastGame);
      _game ??= text;
    } on Object {
      // Then the form is empty.
    }
  }

  /// What the sound is multiplied with. Ears judge in ratios, so half way
  /// down is much less than half.
  double gain(Volume v) => level(v) * level(v);
}
