import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import '../theme.dart';

/// All own cities. Several can be told to build the same at once.
class CityList extends StatefulWidget {
  const CityList(this.controller, {super.key});
  final GameController controller;

  @override
  State<CityList> createState() => _CityListState();
}

class _CityListState extends State<CityList> {
  bool _byType = false;

  /// The cities chosen for a common order, null while a tap opens one.
  Set<int>? _chosen;

  int _turnsLeft(PlayerView view, City c) => c.turnsLeft(
    view.rules,
    c.production!,
    efficiency: view.efficiency.production,
  );

  /// Idle cities always come first.
  int _compare(PlayerView view, City a, City b) {
    if (a.production == null || b.production == null) {
      final idle =
          (a.production == null ? 0 : 1) - (b.production == null ? 0 : 1);
      return idle != 0 ? idle : a.pos - b.pos;
    }
    final type = a.production!.index - b.production!.index;
    final time = _turnsLeft(view, a) - _turnsLeft(view, b);
    for (final order in _byType ? [type, time] : [time, type]) {
      if (order != 0) return order;
    }
    return a.pos - b.pos;
  }

  Future<void> _change(PlayerView view, Set<int> chosen) async {
    final cities = [for (final pos in chosen) ?view.ownCities[pos]];
    final answer = await showDialog<(UnitType?,)>(
      context: context,
      builder: (_) => _ProductionDialog(view: view, cities: cities),
    );
    if (answer == null || !mounted) return;
    setState(() => _chosen = null);
    for (final c in cities) {
      if (c.production == answer.$1) continue;
      if (!await widget.controller.send(SetProduction(c.pos, answer.$1))) {
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      if (widget.controller.session.locked) return const SizedBox();
      final l = AppLocalizations.of(context);
      final view = widget.controller.view;
      final cities = view.ownCities.values.toList()
        ..sort((a, b) => _compare(view, a, b));
      // Cities can be lost while the list is open.
      final chosen = view.isMyTurn
          ? _chosen?.intersection(view.ownCities.keys.toSet())
          : null;
      // Scrolls along, as small screens have no room to spare.
      final head = [
        ListTile(
          title: Text(
            '${l.cities} (${cities.length})',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        if (cities.length > 1)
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
                for (final (byType, text) in [
                  (false, l.sortByTime),
                  (true, l.sortByType),
                ])
                  ChoiceChip(
                    label: Text(text),
                    selected: _byType == byType,
                    onSelected: (_) => setState(() => _byType = byType),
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
                : chosen.length == cities.length
                ? true
                : null,
            onChanged: (_) => setState(
              () => _chosen = chosen.length == cities.length
                  ? {}
                  : {for (final c in cities) c.pos},
            ),
          ),
      ];
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ListView.builder(
                shrinkWrap: cities.length < 30,
                itemCount: head.length + cities.length,
                itemBuilder: (context, i) => i < head.length
                    ? head[i]
                    : _row(l, view, cities[i - head.length], chosen),
              ),
            ),
            if (chosen != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: chosen.isEmpty
                      ? null
                      : () => _change(view, chosen),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(l.changeProduction(chosen.length)),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _row(AppLocalizations l, PlayerView view, City c, Set<int>? chosen) {
    final type = c.production;
    final badge = type == null
        ? const SizedBox.square(dimension: 36, child: Icon(Icons.error_outline))
        : UnitBadge(type, colorOf(view.player));
    final title = Text(type == null ? l.nothing : l.unitName(type));
    final details = [
      if (type != null) l.buildStatus(c, type, view),
      if (view.isCoastal(c.pos)) l.coastal,
    ];
    final subtitle = details.isEmpty ? null : Text(details.join(' · '));
    if (chosen != null) {
      return CheckboxListTile(
        controlAffinity: ListTileControlAffinity.leading,
        secondary: badge,
        title: title,
        subtitle: subtitle,
        value: chosen.contains(c.pos),
        onChanged: (on) => setState(
          () => _chosen = on! ? {...chosen, c.pos} : chosen.difference({c.pos}),
        ),
      );
    }
    return ListTile(
      leading: badge,
      title: title,
      subtitle: subtitle,
      onTap: () {
        Navigator.pop(context);
        widget.controller.show(c.pos);
        widget.controller.onOpenCity?.call(c.pos);
      },
    );
  }
}

/// What all of [cities] are to build. Answers with a record, as null means
/// that nothing was chosen.
class _ProductionDialog extends StatelessWidget {
  const _ProductionDialog({required this.view, required this.cities});

  final PlayerView view;
  final List<City> cities;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final coastal = cities.every((c) => view.isCoastal(c.pos));
    Widget note(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Text(text),
    );
    return SimpleDialog(
      title: Text(l.changeProduction(cities.length)),
      children: [
        if (cities.any((c) => c.progress > 0)) note(l.progressWarning),
        if (!coastal) note(l.shipsNeedCoast),
        for (final type in view.rules.buildable)
          if (coastal || view.rules[type].domain != Domain.sea)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: UnitBadge(type, colorOf(view.player)),
              title: Text(l.unitName(type)),
              onTap: () => Navigator.pop<(UnitType?,)>(context, (type,)),
            ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          leading: const SizedBox.square(
            dimension: 36,
            child: Icon(Icons.block),
          ),
          title: Text(l.nothing),
          onTap: () => Navigator.pop<(UnitType?,)>(context, (null,)),
        ),
      ],
    );
  }
}
