import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../city_names.dart';
import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import '../theme.dart';
import 'manual_screen.dart';

/// Production, rally point and garrison of an own city.
class CitySheet extends StatelessWidget {
  const CitySheet({super.key, required this.controller, required this.city});

  final GameController controller;
  final int city;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final view = controller.view;
      final c = view.ownCities[city];
      if (controller.session.locked || c == null) return const SizedBox();
      final l = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final color = colorOf(view.player);
      final units = [
        for (final u in view.units.values)
          if (u.pos == city) u,
      ];
      final coastal = view.isCoastal(city);
      Widget chip(Unit u) => ActionChip(
        avatar: UnitBadge(u.type, color, size: 24),
        label: Text(
          [
            l.unitName(u.type),
            if (u.order != null) l.orderName(u.order!),
          ].join(' · '),
        ),
        onPressed: () {
          Navigator.pop(context);
          controller.show(u.pos, unit: u.id);
        },
      );
      Widget chips(Iterable<Unit> units) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final u in units) chip(u)],
      );
      final cargo = {
        for (final u in units)
          if (controller.cargoOf(u) case final on when on.isNotEmpty) u: on,
      };
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(cityName(city), style: theme.textTheme.headlineSmall),
            if (view.capitals.containsKey(city)) Text(l.capitalYours),
            if (l.siegeInfo(view, city) case final siege?) Text(siege),
            if (view.rules.citiesDiffer) Text(l.cityQuality(c).join(' · ')),
            if (units.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.unitsHere, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final MapEntry(key: ship, value: on) in cargo.entries) ...[
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    chip(ship),
                    Text(
                      l.cargoOf(
                        controller.loadOf(ship),
                        view.rules.capacity(ship.type, ship.hp),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 0, 12),
                  child: chips(on),
                ),
              ],
              chips(
                units.where((u) => u.host == null && !cargo.containsKey(u)),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.production, style: theme.textTheme.titleMedium),
                TextButton.icon(
                  icon: const Icon(Icons.info_outline),
                  label: Text(l.units),
                  onPressed: () => ManualScreen.open(
                    context,
                    view: view,
                    unit: c.production ?? UnitType.army,
                  ),
                ),
              ],
            ),
            if (view.rules.citiesDiffer && view.drain > 100)
              Text(l.unitLimit(view)),
            if (c.progress > 0 && view.isMyTurn) Text(l.progressWarning),
            for (final (group, type) in _grouped(l, view.rules, coastal)) ...[
              if (group != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                  child: Text(group, style: theme.textTheme.labelLarge),
                ),
              if (view.turnsLeft(c, type) case final left)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  leading: UnitBadge(type, color),
                  title: Text(l.unitName(type)),
                  // Explains the shorter time, which would otherwise look like
                  // a turn already spent.
                  subtitle: c.repeats(type) || c.specialty == type
                      ? Text(
                          [
                            if (c.specialty == type) l.specialty,
                            if (c.repeats(type)) l.repeatBuild,
                          ].join(' · '),
                        )
                      : null,
                  selected: c.production == type,
                  trailing: Text(
                    c.production == type || c.former?.type == type
                        ? l.turnsLeft(left)
                        : l.turns(left),
                    style: theme.textTheme.bodyMedium,
                  ),
                  onTap: !view.isMyTurn
                      ? null
                      : () {
                          controller.send(SetProduction(city, type));
                          Navigator.pop(context);
                        },
                ),
            ],
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: SizedBox.square(
                dimension: 36,
                child: Icon(
                  view.rules.citiesDiffer
                      ? Icons.bedtime_outlined
                      : Icons.block,
                ),
              ),
              title: Text(view.rules.citiesDiffer ? l.rest : l.nothing),
              subtitle: view.rules.citiesDiffer
                  ? Text(
                      c.efficiency < RuleSet.fullCity
                          ? l.restHint(RuleSet.fullCity - c.efficiency)
                          : l.restMore(RuleSet.maxCity),
                    )
                  : null,
              selected:
                  c.production == null && !c.isIdle ||
                  c.production == null && !view.rules.citiesDiffer,
              onTap: !view.isMyTurn
                  ? null
                  : () {
                      controller.send(SetProduction(city, null));
                      Navigator.pop(context);
                    },
            ),
            if (view.rules.hasEconomy) ..._supplies(context, c),
            const SizedBox(height: 8),
            ..._newUnits(context, c),
            ..._destination(
              context,
              title: l.rallyPoint,
              icon: Icons.flag_outlined,
              set: l.setRallyPoint,
              clear: l.clearRallyPoint,
              target: c.rallyPoint,
              onSet: controller.chooseRallyPoint,
              onShow: controller.showRallyPoint,
              clearing: SetRallyPoint(city, null),
            ),
            if (view.ownCities.length > 1 &&
                view.rules.has(UnitType.fighter)) ...[
              const SizedBox(height: 16),
              ..._destination(
                context,
                title: l.airRoute,
                hint: l.airRouteHint,
                icon: Icons.flight_takeoff,
                set: l.setAirRoute,
                clear: l.clearAirRoute,
                target: c.airRoute,
                onSet: controller.chooseAirRoute,
                onShow: controller.showAirRoute,
                clearing: SetAirRoute(city, null),
              ),
            ],
          ],
        ),
      );
    },
  );

  /// What can be built here. If that is much, the first of each kind comes with
  /// a heading.
  static List<(String?, UnitType)> _grouped(
    AppLocalizations l,
    RuleSet rules,
    bool coastal,
  ) {
    final types = [
      for (final t in rules.buildable)
        if (coastal || rules[t].domain != Domain.sea) t,
    ];
    if (!rules.isExpert) return [for (final t in types) (null, t)];
    return [
      for (final (domain, name) in [
        (Domain.land, l.domainLand),
        (Domain.air, l.domainAir),
        (Domain.sea, l.domainSea),
        (Domain.orbit, l.domainOrbit),
      ])
        for (final (i, t)
            in types.where((t) => rules[t].domain == domain).indexed)
          (i == 0 ? name : null, t),
    ];
  }

  /// What is in store, and what it is used for.
  List<Widget> _supplies(BuildContext context, City c) {
    final l = AppLocalizations.of(context);
    final view = controller.view;
    final sends = c.supplyRoute != null;
    Widget choice(String label, bool selected, VoidCallback onTap) =>
        ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: view.isMyTurn ? (_) => onTap() : null,
        );
    return [
      const SizedBox(height: 8),
      Text(l.supply, style: Theme.of(context).textTheme.titleMedium),
      Text(l.supplyStatus(c, view)),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          choice(
            l.supplyBuild,
            !c.saves && !sends,
            () => controller.send(SetSupply(city)),
          ),
          choice(
            l.supplySave,
            c.saves,
            () => controller.send(SetSupply(city, saves: true)),
          ),
          if (view.ownCities.length > 1)
            choice(l.supplySend, sends, () {
              Navigator.pop(context);
              controller.chooseSupplyRoute(city);
            }),
        ],
      ),
      Text(
        sends
            ? l.supplySendHint
            : c.saves
            ? l.supplySaveHint
            : l.supplyBuildHint,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (sends)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.showSupplyRoute(city);
            },
            child: Text(l.show),
          ),
        ),
      const SizedBox(height: 8),
    ];
  }

  /// Whether new units join the others in a rally area.
  List<Widget> _newUnits(BuildContext context, City c) {
    final l = AppLocalizations.of(context);
    final view = controller.view;
    final own = c.rallyPoint != null;
    if (view.areas.isEmpty) return const [];
    Widget choice(String label, bool selected, bool keeps) => ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: view.isMyTurn
          ? (_) => controller.send(KeepUnits(city, keeps))
          : null,
    );
    return [
      Text(l.newUnits, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          choice(l.areaNearest, !c.keeps && !own, false),
          choice(l.areaStay, c.keeps && !own, true),
        ],
      ),
      if (own || c.keeps)
        Text(
          own ? l.areaOwnPoint : l.areaStayHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      const SizedBox(height: 16),
    ];
  }

  /// Where units of this city go by themselves, and how to change it.
  List<Widget> _destination(
    BuildContext context, {
    required String title,
    String? hint,
    required IconData icon,
    required String set,
    required String clear,
    required int? target,
    required void Function(int city) onSet,
    required void Function(int city) onShow,
    required Command clearing,
  }) {
    final mine = controller.view.isMyTurn;
    if (!mine && target == null) return const [];
    return [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      if (hint != null) Text(hint),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          if (mine)
            OutlinedButton.icon(
              icon: Icon(icon),
              label: Text(set),
              onPressed: () {
                Navigator.pop(context);
                onSet(city);
              },
            ),
          if (target != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onShow(city);
              },
              child: Text(AppLocalizations.of(context).show),
            ),
          if (target != null && mine)
            TextButton(
              onPressed: () => controller.send(clearing),
              child: Text(clear),
            ),
        ],
      ),
    ];
  }
}
