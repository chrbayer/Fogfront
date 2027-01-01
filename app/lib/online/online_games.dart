import 'package:empire_protocol/client.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../texts.dart';
import 'online_game_screen.dart';
import 'online_screen.dart';
import 'online_store.dart';

/// The start page from the online games that wait for the player down to the
/// other online games, with [menu] in between.
class OnlineGameList extends StatelessWidget {
  const OnlineGameList({
    super.key,
    required this.store,
    required this.menu,
    required this.onReturn,
  });
  final OnlineStore store;
  final List<Widget> menu;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => OnlineGames<GameInfo, ServerApi>(
    store: store,
    ask: (api, tickets) => api.status(tickets),
    describe: _describe,
    game: (ticket) => OnlineGameScreen(ticket: ticket, store: store),
    ways: (_) => OnlineScreen(store: store),
    menu: menu,
    onReturn: onReturn,
  );

  static OnlineEntry _describe(BuildContext context, GameInfo info) {
    final l = AppLocalizations.of(context);
    return OnlineEntry(
      names: [for (final s in info.seats) s.kind.isFree ? l.seatOpen : s.name],
      needsMe: info.isMyTurn,
      isOver: info.status == GameStatus.finished,
      status: switch (info.status) {
        GameStatus.lobby => l.statusLobby,
        GameStatus.finished => l.finished,
        GameStatus.running => [
          if (info.seats[info.seat].away)
            l.computerForYou
          else if (info.isMyTurn)
            l.statusYourTurn
          else
            l.statusTurnOf(info.names[info.currentPlayer]),
          l.turnN(info.turn),
          if (info.remainingSeconds case final s?)
            l.timeLeft(Duration(seconds: s)),
        ].join(' · '),
      },
    );
  }
}
