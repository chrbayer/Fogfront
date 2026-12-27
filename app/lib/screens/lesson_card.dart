import 'package:material_ui/material_ui.dart';

import '../coach.dart';
import '../l10n/app_localizations.dart';
import '../texts.dart';

/// The hint of the moment, above the map.
class LessonCard extends StatelessWidget {
  const LessonCard(
    this.coach, {
    super.key,
    required this.onShow,
    required this.onSkip,
  });

  final Coach coach;
  final void Function(int pos) onShow;

  /// Lets a computer move until there is something new.
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: coach,
    builder: (context, _) {
      final lesson = coach.lesson;
      final unit = coach.newUnit;
      final l = AppLocalizations.of(context);
      if (lesson == null && unit == null) {
        return coach.canSkip ? _next(l) : const SizedBox();
      }
      final text = unit == null
          ? l.lesson(lesson!, coach.rules)
          : l.newUnit(l.unitName(unit), l.guideText(unit, coach.rules));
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
                      Expanded(child: Text(text)),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.end,
                    children: [
                      TextButton(
                        onPressed: coach.toggle,
                        child: Text(l.hintsOff),
                      ),
                      if (coach.place case final pos? when unit == null)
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

  Widget _next(AppLocalizations l) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
          child: Row(
            children: [
              Expanded(child: Text(l.skipTry)),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onSkip,
                icon: const Icon(Icons.fast_forward),
                label: Text(l.skipNext),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
