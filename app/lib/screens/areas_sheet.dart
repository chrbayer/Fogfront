import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../texts.dart';

/// Where new units gather, who is there, and what to do with them.
class AreasSheet extends StatelessWidget {
  const AreasSheet({super.key, required this.controller, this.only});

  final GameController controller;

  /// Shows nothing but this area, or all of them if null.
  final int? only;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      if (controller.session.locked) return const SizedBox();
      final l = AppLocalizations.of(context);
      final view = controller.view;
      final areas = [
        for (final a in view.areas)
          if (only == null || a.id == only) a,
      ];
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            if (only == null) ...[
              Text(l.areas, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(view.areas.isEmpty ? l.areasNone : l.areasHint),
            ],
            for (final a in areas) ...[
              if (only == null) const Divider(height: 32),
              ..._area(context, a),
            ],
            if (only == null &&
                view.isMyTurn &&
                view.areas.length < RallyArea.most) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.add),
                  label: Text(l.areaNew),
                  onPressed: () {
                    Navigator.pop(context);
                    controller.chooseArea();
                  },
                ),
              ),
            ],
          ],
        ),
      );
    },
  );

  List<Widget> _area(BuildContext context, RallyArea area) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final view = controller.view;
    final coming = controller.comingTo(area);
    void leave(VoidCallback then) {
      Navigator.pop(context);
      then();
    }

    return [
      Text(l.areaName(area.name), style: theme.titleMedium),
      Text(
        [
          if (area.only case final only?) l.areaFor(only),
          l.areaRoom(view.routes, area),
          if (area.calls case final n?) l.areaCallsAt(n),
          if (coming > 0) l.areaComing(coming),
        ].join(' · '),
      ),
      if (controller.gatheredIn(area).isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l.areaEmpty),
        ),
      // Troops and ships seldom go to the same place.
      for (final ships in [false, true])
        if (controller.gatheredIn(area, ships: ships) case final units
            when units.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(l.unitCounts(units), style: theme.bodyLarge),
          if (view.isMyTurn)
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () =>
                      leave(() => controller.chooseGroupTarget(units)),
                  child: Text(l.areaSend),
                ),
                if (units.any((u) => u.order != null))
                  OutlinedButton(
                    onPressed: () => leave(() => controller.wake(units)),
                    child: Text(l.areaWake),
                  ),
                if (units.any((u) => u.order == null))
                  OutlinedButton(
                    onPressed: () => controller.guard(units),
                    child: Text(l.areaGuard),
                  ),
              ],
            ),
        ],
      const SizedBox(height: 4),
      Wrap(
        spacing: 8,
        children: [
          TextButton(
            onPressed: () => leave(() => controller.show(area.center)),
            child: Text(l.show),
          ),
          if (view.isMyTurn) ...[
            TextButton(
              onPressed: () => leave(() => controller.chooseArea(area)),
              child: Text(l.areaChange),
            ),
            TextButton(
              onPressed: () => controller.send(RemoveArea(area.id)),
              child: Text(l.areaRemove),
            ),
          ],
        ],
      ),
    ];
  }
}
