import 'dart:convert';
import 'dart:io';

import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/backup.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// What the app 0.58.1 has left on a device, and the backup it wrote of it.
/// The files must never be written anew.
void main() {
  late MemoryStorage storage;
  late String backup;
  setUp(() {
    final data = File('test/data/storage_0581.json').readAsStringSync();
    storage = MemoryStorage()
      ..values.addAll((jsonDecode(data) as Map).cast<String, String>());
    backup = File('test/data/backup_0581.json').readAsStringSync();
  });

  test('everything on the device is still there', () async {
    final saves = SaveStore(storage), online = OnlineStore(storage);
    expect({for (final i in await saves.list()) i.id}, {'test', 'over'});
    for (final id in ['test', 'over']) {
      expect((await saves.load(id))!.names, ['Anna', 'Ben']);
    }
    expect(await saves.career.games(), hasLength(3));
    expect(await saves.campaign.results(), hasLength(2));
    final work = (await saves.workshop.list()).single;
    expect(work.title, 'Inseln');
    expect((await saves.workshop.published(work.id))!.key, 'k' * 32);

    final tickets = await online.tickets();
    expect([for (final t in tickets) t.ticket], ['b' * 32, 'a' * 32]);
    expect(tickets.last.names, ['Anna', 'Ben']);
    expect(await online.lastServer(), 'http://192.168.1.5:8080/');
    expect(await online.lastName(), 'Anna');

    final settings = AppSettings(storage);
    await settings.ready;
    // All of them were switched.
    for (final s in Setting.values) {
      expect(settings[s], !s.initially, reason: s.name);
    }
    expect([for (final v in Volume.values) settings.level(v)], [0.3, 0.5, 0.7]);
    expect(settings.captured, 'fighter');
    expect(settings.lastGame, '{"rules":"advanced-1"}');
  });

  test('the same backup is written and read', () async {
    final now = await backupOf(
      SaveStore(storage),
      OnlineStore(storage),
    ).write();
    expect(jsonDecode(now), jsonDecode(backup));

    final empty = MemoryStorage();
    final all = backupOf(SaveStore(empty), OnlineStore(empty));
    expect(await all.read(backup), 4);
    // Games are written anew when they come in, but nothing else may change.
    expect(jsonDecode(await all.write()), jsonDecode(backup));
    expect(await all.read(backup), 0);
  });
}
