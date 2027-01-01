import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import '../theme.dart';
import 'unit_panel.dart';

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

  /// The units chosen for a common order, null while a tap selects one.
  Set<int>? _chosen;

  /// The groups that show their units one by one.
  final Set<String> _unfolded = {};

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
          if (units.isNotEmpty) ...[
            '$title (${units.length})',
            ..._grouped(l, view, title, units),
          ],
      ];
      final text = Theme.of(context).textTheme;
      // What cannot take a common order is left out, just as who is hidden.
      final able = [
        for (final u in view.units.values)
          if ((type == null || u.type == type) && widget.controller.canPick(u))
            u,
      ];
      final chosen = view.isMyTurn && _chosen != null
          ? [
              for (final u in able)
                if (_chosen!.contains(u.id)) u,
            ]
          : null;
      final head = [
        ListTile(title: Text(l.units, style: text.headlineSmall)),
        if (counts.isEmpty) ListTile(title: Text(l.unitsNone)),
        if (counts.length > 1 || able.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: [
                if (view.isMyTurn)
                  FilterChip(
                    avatar: chosen == null ? const Icon(Icons.checklist) : null,
                    label: Text(l.chooseSeveral),
                    selected: chosen != null,
                    onSelected: (on) =>
                        setState(() => _chosen = on ? {} : null),
                  ),
                if (counts.length > 1)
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
        if (chosen != null)
          CheckboxListTile(
            title: Text(l.chooseAll),
            controlAffinity: ListTileControlAffinity.leading,
            tristate: true,
            value: chosen.isEmpty
                ? false
                : chosen.length == able.length
                ? true
                : null,
            onChanged: (_) => setState(
              () => _chosen = chosen.length == able.length
                  ? {}
                  : {for (final u in able) u.id},
            ),
          ),
      ];
      // The buttons need room as well: then the rest scrolls with the units.
      final items = <Object>[if (chosen != null) ...head, ...rows];
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (chosen == null) ...head,
            Flexible(
              child: ListView.builder(
                shrinkWrap: items.length < 30,
                itemCount: items.length,
                itemBuilder: (context, i) => switch (items[i]) {
                  final Widget part => part,
                  final Unit u => _row(l, view, u, chosen),
                  final _Group g => _groupRow(l, g, chosen),
                  (final Unit u, inGroup: true) => Padding(
                    padding: const EdgeInsetsDirectional.only(start: 24),
                    child: _row(l, view, u, chosen),
                  ),
                  final title => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text('$title', style: text.titleSmall),
                  ),
                },
              ),
            ),
            if (chosen != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.controller.pickUnits(chosen);
                      },
                      child: Text(l.pickOnMap),
                    ),
                    ...groupOrders(
                      l,
                      widget.controller,
                      chosen,
                      then: () => setState(() => _chosen = null),
                      leave: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );

  /// [units] with those put together that would all read the same.
  List<Object> _grouped(
    AppLocalizations l,
    PlayerView view,
    String section,
    List<Unit> units,
  ) {
    final groups = <(String, String), List<Unit>>{};
    for (final u in units) {
      groups.putIfAbsent(_textOf(l, view, u), () => []).add(u);
    }
    return [
      for (final MapEntry(key: (title, details), value: same) in groups.entries)
        if (same.length == 1)
          same.single
        else ...[
          _Group(
            '$section|$title|$details',
            l.severalUnits(same.length, title),
            details,
            same,
          ),
          if (_unfolded.contains('$section|$title|$details'))
            for (final u in same) (u, inGroup: true),
        ],
    ];
  }

  Widget _groupRow(AppLocalizations l, _Group group, List<Unit>? chosen) {
    final open = _unfolded.contains(group.key);
    void fold() => setState(
      () => open ? _unfolded.remove(group.key) : _unfolded.add(group.key),
    );
    final badge = UnitBadge(
      group.units.first.type,
      colorOf(group.units.first.owner),
    );
    final arrow = Icon(open ? Icons.expand_less : Icons.expand_more);
    if (chosen == null) {
      return Semantics(
        expanded: open,
        child: ListTile(
          leading: badge,
          title: Text(group.title),
          subtitle: Text(group.details),
          trailing: arrow,
          selected: group.units.any(
            (u) => u.id == widget.controller.selected?.id,
          ),
          onTap: fold,
        ),
      );
    }
    final able = group.units.where(widget.controller.canPick).toList();
    final count = able.where(chosen.contains).length;
    void choose() => setState(
      () => count == able.length
          ? _chosen!.removeAll(able.map((u) => u.id))
          : _chosen!.addAll(able.map((u) => u.id)),
    );
    return ListTile(
      leading: Checkbox(
        tristate: true,
        value: count == 0
            ? false
            : count == able.length
            ? true
            : null,
        onChanged: able.isEmpty ? null : (_) => choose(),
      ),
      title: Text(group.title),
      subtitle: Text(group.details),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: arrow,
            tooltip: open ? l.showLess : l.showEach,
            onPressed: fold,
          ),
          badge,
        ],
      ),
      onTap: able.isEmpty ? null : choose,
    );
  }

  /// What a row says about [u]: the unit with its place, and what it is doing.
  (String, String) _textOf(AppLocalizations l, PlayerView view, Unit u) {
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
    return (
      [l.unitName(u.type), ?l.place(view, u.pos)].join(' '),
      details.join(' · '),
    );
  }

  Widget _row(AppLocalizations l, PlayerView view, Unit u, List<Unit>? chosen) {
    final (name, details) = _textOf(l, view, u);
    final title = Text(name);
    if (chosen != null) {
      return CheckboxListTile(
        controlAffinity: ListTileControlAffinity.leading,
        secondary: UnitBadge(u.type, colorOf(u.owner)),
        title: title,
        subtitle: Text(details),
        value: chosen.contains(u),
        onChanged: !widget.controller.canPick(u)
            ? null
            : (on) => setState(
                () => on! ? _chosen!.add(u.id) : _chosen!.remove(u.id),
              ),
      );
    }
    return ListTile(
      leading: UnitBadge(u.type, colorOf(u.owner)),
      title: title,
      subtitle: Text(details),
      selected: u.id == widget.controller.selected?.id,
      onTap: () {
        Navigator.pop(context);
        widget.controller.show(u.pos, unit: u.id);
      },
    );
  }
}

/// Units that one row stands for.
class _Group {
  const _Group(this.key, this.title, this.details, this.units);
  final String key, title, details;
  final List<Unit> units;
}
