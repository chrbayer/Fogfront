import 'package:empire_protocol/empire_protocol.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../screens/dialogs.dart';
import '../texts.dart';
import '../theme.dart';
import 'online_session.dart';
import 'request.dart';
import 'share.dart';

/// Who takes part in a running game and how they are doing.
class PlayersSheet extends StatelessWidget {
  const PlayersSheet({super.key, required this.session});

  final OnlineSession session;

  Future<void> _replace(BuildContext context, int seat) async {
    final l = AppLocalizations.of(context);
    final name = session.names[seat];
    final sure = await confirm(
      context,
      title: l.newTicket,
      text: l.newTicketQuestion(name),
      action: l.newTicket,
    );
    if (!sure || !context.mounted) return;
    final ticket = await request(
      context,
      session.server,
      (api) => api.replaceTicket(session.ticket, seat),
    );
    if (ticket == null || !context.mounted) return;
    await shareTicket(context, name, GameLink.ticket(session.server, ticket));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final l = AppLocalizations.of(context);
      final info = session.info;
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l.players,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              subtitle: Text('${l.timeForTurn}: ${l.limit(info.limitSeconds)}'),
            ),
            for (final (i, seat) in info.seats.indexed)
              ListTile(
                leading: Icon(Icons.flag, color: colorOf(i)),
                title: Text(seat.name),
                subtitle: Text(_status(l, i, seat)),
                trailing:
                    info.isCreator && i != 0 && seat.kind == SeatKind.human
                    ? IconButton(
                        onPressed: () => _replace(context, i),
                        icon: const Icon(Icons.key),
                        tooltip: l.newTicket,
                      )
                    : null,
              ),
            ListTile(
              leading: const Icon(Icons.qr_code),
              title: Text(l.otherDevice),
              onTap: () => shareTicket(
                context,
                l.otherDevice,
                GameLink.ticket(session.server, session.ticket),
              ),
            ),
          ],
        ),
      );
    },
  );

  String _status(AppLocalizations l, int index, SeatInfo seat) => [
    if (index == session.info.seat) l.seatYou,
    if (!session.view.alive[index])
      l.seatOut
    else if (seat.kind == SeatKind.easy)
      l.computerEasy
    else if (seat.kind == SeatKind.normal)
      l.computerNormal
    else if (seat.kind == SeatKind.hard)
      l.computerHard
    else if (seat.away)
      l.seatAway
    else ...[
      seat.connected ? l.seatConnected : l.seatOffline,
      if (seat.missed > 0) l.seatMissed(seat.missed),
    ],
    if (session.view.efficiencies[index] case final e when !e.isNormal)
      l.efficiencyOf(e.production, e.combat),
  ].join(' · ');
}
