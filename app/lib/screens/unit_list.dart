import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import '../theme.dart';

/// All own units by what they are doing. A tap selects one on the map.
class UnitList extends StatefulWidget {
  const UnitList(this.controller, {super.key});
  final GameController controller;

  @override
  State<UnitList> createState() => _UnitListState();
}

class _UnitListState extends State<UnitList> {
  /// Only units of this type are shown, null for all.
  UnitType? _type;

  PlayerView? _view;
  final Map<int, PlannedRoute?> _plans = {};

  /// Finding the ways takes a moment, so it is done once per state of the game.
  void _plan(PlayerView view) {
    if (identical(view, _view)) return;
    _view = view;
    _plans.clear();
    for (final u in view.units.values) {
      if (u.host == null) _plans[u.id] = widget.controller.planOf(u);
    }
  }

  /// Soonest arrival first, then those who travel on and on.
  int _arrival(Unit u) => _plans[u.id]?.turns ?? 1 << 30;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      if (widget.controller.session.locked) return const SizedBox();
      final l = AppLocalizations.of(context);
      final view = widget.controller.view;
      _plan(view);
      final counts = <UnitType, int>{};
      for (final u in view.units.values) {
        counts.update(u.type, (n) => n + 1, ifAbsent: () => 1);
      }
      final type = counts.containsKey(_type) ? _type : null;

      final idle = <Unit>[], moving = <Unit>[], working = <Unit>[];
      final resting = <Unit>[], aboard = <Unit>[];
      for (final u in view.units.values) {
        if (type != null && u.type != type) continue;
        final group = u.host != null
            ? aboard
            : switch (u.order) {
                null => idle,
                Sentry() || DigIn() || Loading() => resting,
                Construct() || RoadTo() => working,
                GoTo() ||
                Gather() ||
                GoHome() ||
                Patrol() ||
                Escort() ||
                Explore() => moving,
              };
        group.add(u);
      }
      int byType(Unit a, Unit b) =>
          a.type != b.type ? a.type.index - b.type.index : a.id - b.id;
      // Those that can still move first.
      idle.sort((a, b) {
        final moves = (a.movesLeft > 0 ? 0 : 1) - (b.movesLeft > 0 ? 0 : 1);
        return moves != 0 ? moves : byType(a, b);
      });
      moving.sort((a, b) {
        final order = _arrival(a).compareTo(_arrival(b));
        return order != 0 ? order : byType(a, b);
      });
      working.sort(byType);
      resting.sort(byType);
      aboard.sort((a, b) => a.host != b.host ? a.host! - b.host! : a.id - b.id);

      final rows = <Object>[
        for (final (title, units) in [
          (l.unitsIdle, idle),
          (l.orderGoTo, moving),
          (l.unitsWorking, working),
          (l.unitsResting, resting),
          (l.onBoard, aboard),
        ])
          if (units.isNotEmpty) ...['$title (${units.length})', ...units],
      ];
      final text = Theme.of(context).textTheme;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(title: Text(l.units, style: text.headlineSmall)),
            if (counts.isEmpty) ListTile(title: Text(l.unitsNone)),
            if (counts.length > 1)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  spacing: 8,
                  children: [
                    for (final t in widget.controller.view.rules.types)
                      if (counts[t] case final n?)
                        FilterChip(
                          label: Text('${l.unitName(t)} $n'),
                          selected: t == type,
                          onSelected: (on) =>
                              setState(() => _type = on ? t : null),
                        ),
                  ],
                ),
              ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: rows.length < 30,
                itemCount: rows.length,
                itemBuilder: (context, i) => switch (rows[i]) {
                  final Unit u => _row(l, view, u),
                  final title => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text('$title', style: text.titleSmall),
                  ),
                },
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _row(AppLocalizations l, PlayerView view, Unit u) {
    final stats = view.rules[u.type];
    final plan = _plans[u.id];
    final arrival = plan == null ? null : l.arrival(plan);
    final cargo = stats.hosts.isEmpty ? 0 : widget.controller.loadOf(u);
    final details = [
      ?l.orderOf(u, widget.controller.view.routes),
      ?arrival,
      if (u.order == null && u.host == null)
        l.movesOf(u.movesLeft, view.rules.speed(u.type, u.hp)),
      if (u.host case final host?)
        if (view.units[host] case final ship?) l.unitName(ship.type),
      if (u.hp < stats.hp) l.hpOf(u.hp, stats.hp),
      if (u.fuel case final fuel?) l.fuelOf(fuel),
      if (cargo > 0)
        stats.capacity > 50
            ? l.guestsOf(widget.controller.cargoOf(u).length)
            : l.cargoOf(cargo, view.rules.capacity(u.type, u.hp)),
    ];
    return ListTile(
      leading: UnitBadge(u.type, colorOf(u.owner)),
      title: Text([l.unitName(u.type), ?l.place(view, u.pos)].join(' ')),
      subtitle: Text(details.join(' · ')),
      selected: u.id == widget.controller.selected?.id,
      onTap: () {
        Navigator.pop(context);
        widget.controller.show(u.pos, unit: u.id);
      },
    );
  }
}
