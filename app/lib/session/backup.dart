import '../frame.dart';
import '../online/online_store.dart';
import 'save_store.dart';

/// Everything of this device as one text: saved games completely, online ones
/// as tickets. Of the same saved game, the newer state stays.
Backup backupOf(SaveStore saves, OnlineStore online) {
  final career = saves.career, campaign = saves.campaign;
  final workshop = saves.workshop;
  return Backup(
    game: 'fogfront',
    parts: [
      BackupPart(
        'games',
        export: saves.export,
        import: (data) => saves.import(objectsIn(data)),
      ),
      ...online.backupParts,
      _silent('career', career.export, (d) => career.import(objectsIn(d))),
      _silent('campaign', campaign.export, campaign.import),
      _silent('works', workshop.export, (d) => workshop.import(objectsIn(d))),
      _silent('published', workshop.allPublished, workshop.importPublished),
    ],
  );
}

/// Only whole games are counted for the player.
BackupPart _silent(
  String key,
  Future<Object?> Function() export,
  Future<void> Function(Object? data) import,
) => BackupPart(
  key,
  export: export,
  import: (data) async {
    await import(data);
    return 0;
  },
);
