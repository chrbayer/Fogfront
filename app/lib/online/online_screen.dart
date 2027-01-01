import 'package:empire_protocol/client.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../screens/manual_screen.dart';
import '../screens/play.dart';
import 'create_screen.dart';
import 'join_screen.dart';
import 'link_screen.dart';
import 'online_store.dart';
import 'open_games_screen.dart';
import 'scanner.dart';

/// All ways into an online game.
class OnlineScreen extends StatefulWidget {
  const OnlineScreen({super.key, required this.store});
  final OnlineStore store;

  @override
  State<OnlineScreen> createState() => _OnlineScreenState();
}

class _OnlineScreenState extends State<OnlineScreen> {
  Future<void> _show(Widget screen) async {
    Future<int> count() async => (await widget.store.tickets()).length;
    final before = await count();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    // A new game is on the start page, so the way back leads there. It may
    // have taken the place of the form and still be open.
    if (await count() > before && mounted) {
      if (ModalRoute.of(context) case final here? when here.isActive) {
        here.isCurrent
            ? Navigator.pop(context)
            : Navigator.removeRoute(context, here);
      }
    }
  }

  Future<void> _scan() async {
    final text = await scanText(
      context,
      prompt: AppLocalizations.of(context).scanPrompt,
    );
    if (text == null || !mounted) return;
    if (mapRoute(text, widget.store.saves) case final route?) {
      await Navigator.push(context, route);
      return;
    }
    if (workRoute(text, widget.store) case final route?) {
      await Navigator.push(context, route);
      return;
    }
    final link = GameLink.parse(text);
    if (link == null) {
      return showMessage(context, AppLocalizations.of(context).scanInvalid);
    }
    await _show(
      link.ticket != null && link.server != null
          ? TicketScreen(link: link, store: widget.store)
          : JoinScreen(link: link, store: widget.store, atOnce: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget way(IconData icon, String title, String hint, VoidCallback onTap) =>
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(hint),
            trailing: const Icon(Icons.chevron_right),
            onTap: onTap,
          ),
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.playOnline),
        actions: const [ManualButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                way(
                  Icons.add,
                  l.createOnline,
                  l.createOnlineHint,
                  () => _show(CreateScreen(store: widget.store)),
                ),
                way(
                  Icons.groups_outlined,
                  l.openGames,
                  l.wayOpenGames,
                  () => _show(OpenGamesScreen(store: widget.store)),
                ),
                way(
                  Icons.login,
                  l.joinOnline,
                  l.joinOnlineHint,
                  () => _show(JoinScreen(store: widget.store)),
                ),
                if (canScan)
                  way(Icons.qr_code_scanner, l.scan, l.scanHint, _scan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
