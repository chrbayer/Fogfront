import '../frame.dart';
import '../settings.dart';

/// What goes on and on; the files in assets/music have the same names.
enum Tracks implements Track {
  /// The music of the start page.
  title(Setting.music, Volume.music),

  /// What the map shows.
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
  oil;

  const Tracks([this.on = Setting.ambience, this.level = Volume.ambience]);
  @override
  final Setting on;
  @override
  final Volume level;
  @override
  String get name => EnumName(this).name;
}

/// Music before a game and quiet sounds of the landscape wherever there is a
/// map: during a game and in the editor. Silent until [Music.start] was called.
final music = gameMusic();

Music gameMusic() => Music(
  settings,
  on: Setting.sound,
  tracks: Tracks.values,
  title: Tracks.title,
);
