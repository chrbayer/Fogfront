import 'dart:async';
import 'dart:convert';

import 'package:empire_protocol/client.dart';
import 'package:flutter/foundation.dart';

import '../session/save_store.dart';
import 'turn_alerts.dart';

/// How servers are reached. Tests replace these.
ServerApi Function(Uri server) openApi = ServerApi.new;
GameConnection Function(Uri server, String ticket) openConnection =
    GameConnection.new;

/// Address the web app was loaded from; its server is most likely meant.
Uri? get webServer =>
    kIsWeb ? serverAddress(Uri.base.removeFragment().toString()) : null;

/// A seat in an online game. Whoever has the ticket has the seat.
class OnlineTicket {
  const OnlineTicket(this.server, this.ticket, {this.names = const []});

  OnlineTicket.fromJson(Map<String, dynamic> j)
    : server = Uri.parse(j['server'] as String),
      ticket = j['ticket'] as String,
      names = (j['names'] as List).cast<String>();

  final Uri server;
  final String ticket;

  /// As last seen, for when the server cannot be reached.
  final List<String> names;

  Map<String, dynamic> toJson() => {
    'server': '$server',
    'ticket': ticket,
    'names': names,
  };
}

/// Keeps the tickets of this device and what was last typed into the forms.
class OnlineStore extends ChangeNotifier {
  OnlineStore(this._storage, {this.alerts}) {
    if (alerts != null) unawaited(tickets().then(alerts!.setGames));
  }

  /// Null on devices without notifications.
  final TurnAlerts? alerts;

  /// Where games go that are played to their end on this device.
  late final saves = SaveStore(_storage);

  static const _key = 'online.tickets';

  final TextStorage _storage;
  Future<void> _last = Future.value();

  Future<List<OnlineTicket>> tickets() async {
    final text = await _storage.read(_key);
    if (text == null) return [];
    try {
      return [
        for (final t in jsonDecode(text) as List)
          OnlineTicket.fromJson(t as Map<String, dynamic>),
      ];
    } on Object {
      return [];
    }
  }

  /// Newest first. Replaces an entry with the same ticket.
  Future<void> add(OnlineTicket ticket) => _change(
    (list) => [ticket, ...list.where((t) => t.ticket != ticket.ticket)],
  );

  /// Adds the tickets of a backup that are not here yet. Returns how many.
  Future<int> import(List<Map<String, dynamic>> tickets) async {
    final read = <OnlineTicket>[];
    for (final j in tickets) {
      try {
        final t = OnlineTicket.fromJson(j);
        if (serverAddress('${t.server}') == t.server) read.add(t);
      } on Object {
        continue;
      }
    }
    var count = 0;
    await _change((list) {
      final known = {for (final t in list) t.ticket};
      final added = [
        for (final t in read)
          if (known.add(t.ticket)) t,
      ];
      count = added.length;
      return [...list, ...added];
    });
    return count;
  }

  /// Fills in the name for the forms if there is none.
  Future<void> suggestName(String name) async {
    if (name.isNotEmpty && (await lastName()).isEmpty) {
      await _storage.write('online.name', name);
    }
  }

  Future<void> remove(String ticket) =>
      _change((list) => [...list.where((t) => t.ticket != ticket)]);

  /// Remembers the names without changing the order.
  Future<void> rename(String ticket, List<String> names) => _change(
    (list) => [
      for (final t in list)
        t.ticket == ticket ? OnlineTicket(t.server, ticket, names: names) : t,
    ],
  );

  // One change after another, so none gets lost.
  Future<void> _change(List<OnlineTicket> Function(List<OnlineTicket>) change) {
    final done = _last.then((_) async {
      final list = change(await tickets());
      await _storage.write(
        _key,
        jsonEncode([for (final t in list) t.toJson()]),
      );
      notifyListeners();
      unawaited(alerts?.setGames(list));
    });
    _last = done.catchError((_) {});
    return done;
  }

  /// Open to everyone. Any other server can be chosen in the app.
  static final publicServer = Uri.parse('https://fogfront.criby.de/');

  /// The web version belongs to the server it comes from.
  static Uri get usualServer => webServer ?? publicServer;

  Future<String> lastServer() async =>
      await _storage.read('online.server') ?? '$usualServer';
  Future<String> lastName() async => await _storage.read('online.name') ?? '';

  Future<void> remember(Uri server, String name) async {
    await _storage.write('online.server', '$server');
    await _storage.write('online.name', name);
  }
}
