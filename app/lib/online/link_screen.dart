import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../screens/play.dart';
import 'join_screen.dart';
import 'online_game_screen.dart';
import 'online_store.dart';
import 'work_share.dart';
import 'open_app.dart' if (dart.library.js_interop) 'open_app_web.dart';

/// The page for a link the app was opened with; null for all other routes.
Route<void>? linkRoute(String? name, OnlineStore store) {
  if (name == null) return null;
  if (mapRoute(name, store.saves) case final route?) return route;
  if (workRoute(name, store) case final route?) return route;
  final link = GameLink.parse(name, here: webServer);
  if (link == null) return null;
  return MaterialPageRoute<void>(
    builder: (_) => link.ticket != null && link.server != null
        ? TicketScreen(link: link, store: store)
        : JoinScreen(link: link, store: store),
  );
}

/// The page for a link to a map, a scenario or a campaign; null for all others.
Route<void>? workRoute(String text, OnlineStore store) =>
    switch (WorkLink.parse(text, here: webServer)) {
      null => null,
      final link => MaterialPageRoute<void>(
        builder: (_) => WorkScreen(link, store: store),
      ),
    };

/// Asks before a seat moves to this device. Games that are on it already, as
/// from a notification, open at once.
class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.link, required this.store});

  final GameLink link;
  final OnlineStore store;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  bool _unknown = false;

  @override
  void initState() {
    super.initState();
    _openKnown();
  }

  Future<void> _openKnown() async {
    final known = (await widget.store.tickets())
        .where((t) => t.ticket == widget.link.ticket)
        .firstOrNull;
    if (!mounted) return;
    known == null ? setState(() => _unknown = true) : _open(known);
  }

  /// Closes whatever was open: one ticket allows only one connection.
  void _open(OnlineTicket ticket) => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (_) => OnlineGameScreen(ticket: ticket, store: widget.store),
    ),
    (route) => route.isFirst,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!_unknown) return const Scaffold();
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OpenInApp(widget.link),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final link = widget.link;
                  final ticket = OnlineTicket(link.server!, link.ticket!);
                  await widget.store.add(ticket);
                  if (mounted) _open(ticket);
                },
                child: Text(l.reconnect),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// In the browser of a phone, the installed app is the better place to play.
class OpenInApp extends StatelessWidget {
  OpenInApp(GameLink link, {super.key}) : uri = link.appUri(appScheme);

  OpenInApp.work(WorkLink link, {super.key}) : uri = link.appUri;

  /// The same map on the form of the app.
  OpenInApp.map(String code, {super.key})
    : uri = Uri.parse('fogfront://open/map/$code');

  final Uri uri;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const SizedBox();
    }
    return OutlinedButton.icon(
      icon: const Icon(Icons.open_in_new),
      label: Text(AppLocalizations.of(context).openInApp),
      onPressed: () => openApp(uri),
    );
  }
}
