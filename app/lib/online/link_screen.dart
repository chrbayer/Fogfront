import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'join_screen.dart';
import 'online_game_screen.dart';
import 'online_store.dart';
import 'open_app.dart' if (dart.library.js_interop) 'open_app_web.dart';

/// The page for a link the app was opened with; null for all other routes.
Route<void>? linkRoute(String? name, OnlineStore store) {
  final link = name == null ? null : GameLink.parse(name, here: webServer);
  if (link == null) return null;
  return MaterialPageRoute<void>(
    builder: (_) => link.ticket != null && link.server != null
        ? TicketScreen(link: link, store: store)
        : JoinScreen(link: link, store: store),
  );
}

/// Asks before a seat moves to this device.
class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key, required this.link, required this.store});

  final GameLink link;
  final OnlineStore store;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OpenInApp(link),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final ticket = OnlineTicket(link.server!, link.ticket!);
                  final navigator = Navigator.of(context);
                  await store.add(ticket);
                  await navigator.pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          OnlineGameScreen(ticket: ticket, store: store),
                    ),
                  );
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
  const OpenInApp(this.link, {super.key});
  final GameLink link;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const SizedBox();
    }
    return OutlinedButton.icon(
      icon: const Icon(Icons.open_in_new),
      label: Text(AppLocalizations.of(context).openInApp),
      onPressed: () => openApp(link.appUri),
    );
  }
}
