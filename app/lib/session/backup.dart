import 'dart:convert';

import '../online/online_store.dart';
import 'save_store.dart';

/// All games of this device as one text: saved ones completely, online ones
/// as tickets.
Future<String> writeBackup(SaveStore saves, OnlineStore online) async =>
    jsonEncode({
      'fogfront': 1,
      'games': await saves.export(),
      'tickets': [for (final t in await online.tickets()) t.toJson()],
      'name': await online.lastName(),
      'career': await saves.career.export(),
      'campaign': await saves.campaign.export(),
      'works': await saves.workshop.export(),
      'published': await saves.workshop.allPublished(),
    });

/// Adds the games of a backup to those that are here. Nothing gets lost: of
/// the same saved game, the newer state stays. Returns the number of games
/// that were taken over.
///
/// Throws a [FormatException] if [text] is no backup.
Future<int> readBackup(String text, SaveStore saves, OnlineStore online) async {
  final Object? data = jsonDecode(text);
  if (data is! Map<String, dynamic> || data['fogfront'] != 1) {
    throw const FormatException('Not a backup');
  }
  List<Map<String, dynamic>> list(String key) => switch (data[key]) {
    final List<dynamic> l => l.whereType<Map<String, dynamic>>().toList(),
    _ => const [],
  };
  final games = await saves.import(list('games'));
  final tickets = await online.import(list('tickets'));
  await saves.career.import(list('career'));
  await saves.campaign.import(data['campaign']);
  await saves.workshop.import(list('works'));
  await saves.workshop.importPublished(data['published']);
  if (data['name'] case final String name) await online.suggestName(name);
  return games + tickets;
}
