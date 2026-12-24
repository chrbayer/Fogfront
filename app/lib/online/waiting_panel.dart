import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../texts.dart';
import '../theme.dart';
import 'online_session.dart';

/// Takes the place of the unit panel while others move.
class WaitingPanel extends StatelessWidget {
  const WaitingPanel(this.session, {super.key});

  final OnlineSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final view = session.view;
    final left = session.timeLeft;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (session.isOver)
              Text(l.finished, textAlign: TextAlign.center)
            else if (session.me.away) ...[
              Text(l.computerForYou, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: session.online ? session.takeOver : null,
                child: Text(l.takeOver),
              ),
            ] else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flag, color: colorOf(view.currentPlayer)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      [
                        l.statusTurnOf(session.names[view.currentPlayer]),
                        if (left != null) l.timeLeft(left),
                      ].join(' · '),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
