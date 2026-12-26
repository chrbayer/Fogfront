import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../texts.dart';
import '../map/glyphs.dart';
import 'online_session.dart';

/// Takes the place of the unit panel while others move.
class WaitingPanel extends StatelessWidget {
  const WaitingPanel(this.session, {super.key, this.onMessages, this.onReview});

  final OnlineSession session;
  final VoidCallback? onMessages;

  /// Null while the game goes on.
  final VoidCallback? onReview;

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
                  PlayerFlag(view.currentPlayer),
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
            if (onMessages != null || onReview != null)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  if (onReview != null)
                    TextButton.icon(
                      icon: const Icon(Icons.history),
                      label: Text(l.review),
                      onPressed: onReview,
                    ),
                  if (onMessages != null)
                    TextButton.icon(
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text(l.messages),
                      onPressed: onMessages,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
