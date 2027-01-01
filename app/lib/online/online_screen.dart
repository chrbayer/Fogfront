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

typedef _Show = Future<void> Function(Widget page);

/// All ways into an online game.
class OnlineScreen extends StatelessWidget {
  const OnlineScreen({super.key, required this.store});
  final OnlineStore store;

  Future<void> _scan(BuildContext context, _Show show) async {
    final text = await scanText(
      context,
      prompt: AppLocalizations.of(context).scanPrompt,
    );
    if (text == null || !context.mounted) return;
    if (mapRoute(text, store.saves) ?? workRoute(text, store)
        case final route?) {
      await Navigator.push(context, route);
      return;
    }
    final link = GameLink.parse(text);
    if (link == null) {
      return showMessage(context, AppLocalizations.of(context).scanInvalid);
    }
    await show(
      link.ticket != null && link.server != null
          ? TicketScreen(link: link, store: store)
          : JoinScreen(link: link, store: store, atOnce: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OnlineWays(
      store: store,
      actions: const [ManualButton()],
      ways: [
        OnlineWay(
          Icons.add,
          l.createOnline,
          l.createOnlineHint,
          (show) => show(CreateScreen(store: store)),
        ),
        OnlineWay(
          Icons.groups_outlined,
          l.openGames,
          l.wayOpenGames,
          (show) => show(OpenGamesScreen(store: store)),
        ),
        OnlineWay(
          Icons.login,
          l.joinOnline,
          l.joinOnlineHint,
          (show) => show(JoinScreen(store: store)),
        ),
        if (canScan)
          OnlineWay(
            Icons.qr_code_scanner,
            l.scan,
            l.scanHint,
            (show) => _scan(context, show),
          ),
      ],
    );
  }
}
