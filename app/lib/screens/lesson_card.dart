import 'package:material_ui/material_ui.dart';

import '../coach.dart';
import '../l10n/app_localizations.dart';
import '../texts.dart';

/// The hint of the moment, above the map.
class LessonCard extends StatelessWidget {
  const LessonCard(this.coach, {super.key, required this.onShow});

  final Coach coach;
  final void Function(int pos) onShow;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: coach,
    builder: (context, _) {
      final lesson = coach.lesson;
      if (lesson == null) return const SizedBox();
      final l = AppLocalizations.of(context);
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l.lesson(lesson, coach.rules))),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.end,
                    children: [
                      TextButton(
                        onPressed: coach.toggle,
                        child: Text(l.hintsOff),
                      ),
                      if (coach.place case final pos?)
                        TextButton(
                          onPressed: () => onShow(pos),
                          child: Text(l.show),
                        ),
                      TextButton(
                        onPressed: coach.dismiss,
                        child: Text(l.gotIt),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
