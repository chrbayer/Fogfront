import 'package:empire_protocol/empire_protocol.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import 'online_session.dart';

/// What the players told each other, and all that can be said.
class MessagesSheet extends StatelessWidget {
  const MessagesSheet({super.key, required this.session});

  final OnlineSession session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final l = AppLocalizations.of(context);
      final said = session.info.said;
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l.messages,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              subtitle: said.isEmpty ? Text(l.messagesHint) : null,
            ),
            // The latest first, next to the title where it is seen at once.
            for (final s in said.reversed.take(6))
              ListTile(
                dense: true,
                leading: PlayerFlag(s.seat),
                title: Text(l.phrase(s.phrase)),
                subtitle: Text('${session.names[s.seat]} · ${l.turnN(s.turn)}'),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final phrase in Phrase.values)
                    ActionChip(
                      avatar: const Icon(Icons.send, size: 16),
                      label: Text(l.phrase(phrase)),
                      onPressed: session.online
                          ? () => session.say(phrase)
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
