import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../map/map_painter.dart';
import '../online/online_session.dart';
import '../online/waiting_panel.dart';
import '../settings.dart';
import '../sound/sounds.dart';
import '../texts.dart';
import '../theme.dart';

/// The active unit with everything it can do, plus next unit and end of turn.
class UnitPanel extends StatelessWidget {
  const UnitPanel({
    super.key,
    required this.controller,
    required this.onEndTurn,
    required this.onFastForward,
    this.wide = false,
    this.onMessages,
    this.onReview,
    this.above,
  });

  final GameController controller;
  final VoidCallback onEndTurn;

  /// Ends the turn and lets standing orders go on until something happens.
  final VoidCallback onFastForward;

  /// Whether there is room for several rows of actions.
  final bool wide;

  /// Shown over everything else next to the map, only if [wide].
  final Widget? above;

  /// Null if there is nobody to talk to.
  final VoidCallback? onMessages;

  /// Null while the game goes on.
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      if (controller.session.locked) return const SizedBox();
      final l = AppLocalizations.of(context);
      Widget alone(Widget child) => wide
          ? SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [?above, child],
              ),
            )
          : child;
      if (controller.session.busy) {
        return alone(
          Material(
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l.computerThinking, textAlign: TextAlign.center),
            ),
          ),
        );
      }
      if (controller.session case final OnlineSession online
          when !controller.view.isMyTurn) {
        return alone(
          WaitingPanel(online, onMessages: onMessages, onReview: onReview),
        );
      }
      final unit = controller.selected;
      final waiting = controller.openIssues;
      final planning =
          controller.mode != TapMode.normal || controller.preview != null;
      final actions = planning || unit == null
          ? null
          : _Actions(controller, unit, wide: wide);
      return Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // With large text on a small phone, this part has to scroll. The
              // buttons always stay in sight.
              // Next to the map there is room for the hints, and the buttons
              // keep their place at the bottom whatever the unit can do.
              if (wide || planning || unit != null)
                Flexible(
                  fit: wide ? FlexFit.tight : FlexFit.loose,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wide) ?above,
                        if (planning)
                          // The plan takes the place of the unit. Both would
                          // be too much on a phone.
                          _Plan(controller)
                        else if (unit != null)
                          _Info(controller, unit),
                        if (settings[Setting.reach] &&
                            controller.preview == null &&
                            controller.reach?.oneWay.isNotEmpty == true)
                          const _ReachLegend(),
                        if (wide && actions != null) ...[
                          const SizedBox(height: 8),
                          actions,
                        ],
                      ],
                    ),
                  ),
                ),
              if (planning || unit != null) const SizedBox(height: 8),
              if (planning) _PlanButtons(controller) else if (!wide) ?actions,
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: waiting > 0
                        ? FilledButton(
                            onPressed: controller.next,
                            child: Text(l.nextUnit(waiting), maxLines: 1),
                          )
                        : Tooltip(
                            message: l.fastForwardHint,
                            child: OutlinedButton(
                              onPressed: controller.view.isMyTurn
                                  ? onFastForward
                                  : null,
                              child: Text(l.fastForward, maxLines: 1),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: waiting > 0
                        ? OutlinedButton(
                            onPressed: onEndTurn,
                            child: Text(l.endTurn, maxLines: 1),
                          )
                        : FilledButton(
                            onPressed: controller.view.isMyTurn
                                ? onEndTurn
                                : null,
                            child: Text(l.endTurn, maxLines: 1),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// What the frames around the reach of an aircraft mean.
class _ReachLegend extends StatelessWidget {
  const _ReachLegend();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget line(Color color, {bool dashed = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        for (var i = 0; i < (dashed ? 3 : 1); i++)
          Container(width: dashed ? 6 : 24, height: 3, color: color),
      ],
    );
    Widget entry(Widget line, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        line,
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 16,
        children: [
          entry(line(orderColor), l.reachReturn),
          entry(line(oneWayColor, dashed: true), l.reachOneWay),
        ],
      ),
    );
  }
}

/// What is being chosen on the map.
class _Plan extends StatelessWidget {
  const _Plan(this.controller);
  final GameController controller;

  String _hint(AppLocalizations l) => switch (controller.mode) {
    TapMode.patrol => l.choosePatrol,
    TapMode.escort => l.chooseEscorted,
    TapMode.fire => l.chooseTarget,
    TapMode.road => l.chooseRoad,
    TapMode.strike => l.chooseStrike,
    TapMode.supply => l.chooseSupplyRoute,
    TapMode.airRoute => l.chooseAirRoute(
      controller.view.rules[UnitType.fighter].range!,
    ),
    TapMode.area => l.areaChoose,
    TapMode.group => l.groupChoose(controller.groupSize),
    TapMode.pick when controller.picked.isNotEmpty =>
      '${l.pickedN(controller.picked.length)}: '
          '${l.unitCounts(controller.picked)}',
    TapMode.pick => l.pickHint,
    _ => l.chooseRally,
  };

  String _summary(AppLocalizations l, RoutePreview plan) {
    final view = controller.view, unit = controller.selected;
    if (controller.areaDraft case final area? when plan.kind == PlanKind.area) {
      return l.areaRoom(view.routes, area);
    }
    if (plan.path == null) return l.noRoute;
    String odds(String what, double chance) => '$what: ${percentage(chance)} %';
    final arrival = plan.turns == 0 ? l.arrivesNow : l.routeTurns(plan.turns);
    return switch (plan.kind) {
      PlanKind.journey => arrival,
      PlanKind.patrol => '${l.patrol}: $arrival',
      PlanKind.road => l.planRoad(plan.path!.length),
      PlanKind.rally => l.planRally,
      PlanKind.area => '',
      PlanKind.group => l.groupPlan(
        controller.groupPlan.length,
        controller.groupSize,
      ),
      PlanKind.step => switch (view.attackChance(unit!, plan.target)) {
        final chance? =>
          odds(l.planAttack, chance) +
              (view.capitals.containsKey(plan.target)
                  ? ' ${l.planIfEmpty}'
                  : ''),
        null when view.routes.hostAt(unit, plan.target) != null => l.planBoard,
        null => l.planStep,
      },
      PlanKind.fire => switch (view.fireChance(unit!, plan.target)) {
        final chance? => odds(l.fire, chance),
        null => l.planFireBlind,
      },
      PlanKind.strike => switch (view.strikeChance(unit!, plan.target)) {
        final chance? => odds(l.detonate, chance),
        null => l.planStrikeBlind,
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plan = controller.preview, unit = controller.selected;
    final colors = Theme.of(context).colorScheme;
    final risk = switch (plan?.risk) {
      null => null,
      FuelRisk.none => l.planReturns,
      FuelRisk.noReturn => l.planNoReturn,
      FuelRisk.lastChance => l.planLastChance,
      FuelRisk.tooFar => l.planTooFar,
      FuelRisk.noRefuel => l.planNoRefuel,
    };
    final others = switch (plan?.kind) {
      PlanKind.journey || PlanKind.step => controller.othersAt(plan!.target),
      _ => const <Unit>[],
    };
    final text = Row(
      spacing: 12,
      children: [
        if (unit != null) UnitBadge(unit.type, colorOf(unit.owner), size: 32),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(plan == null ? _hint(l) : _summary(l, plan)),
              if (risk != null)
                Text(
                  risk,
                  style: plan!.risk == FuelRisk.none
                      ? null
                      : TextStyle(color: colors.error),
                ),
            ],
          ),
        ),
      ],
    );
    if (controller.areaDraft case final area?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [text, _AreaForm(controller, area)],
      );
    }
    if (others.isEmpty) return text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        text,
        const SizedBox(height: 8),
        Text(l.pickInstead, style: Theme.of(context).textTheme.bodySmall),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final u in others)
                ActionChip(
                  avatar: UnitBadge(u.type, colorOf(u.owner), size: 24),
                  label: Text(
                    [
                      l.unitName(u.type),
                      ?l.orderOf(u, controller.view.routes),
                    ].join(' · '),
                  ),
                  onPressed: () => controller.select(u.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How to shape a rally area on the map, and when it tells the player.
class _AreaForm extends StatelessWidget {
  const _AreaForm(this.controller, this.area);
  final GameController controller;
  final RallyArea area;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final calls = area.calls ?? 0;
    Widget row(String text, VoidCallback? less, VoidCallback? more) => Row(
      children: [
        Expanded(child: Text(text)),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          tooltip: l.less,
          onPressed: less,
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          tooltip: l.more,
          onPressed: more,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.areaSize(2 * area.radius + 1)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final only in const [null, Domain.land, Domain.sea])
              ChoiceChip(
                label: Text(l.areaFor(only)),
                visualDensity: VisualDensity.compact,
                selected: area.only == only,
                onSelected: (_) => controller.limitArea(only),
              ),
          ],
        ),
        row(
          calls == 0 ? l.areaCallsNever : l.areaCallsWhen(calls),
          calls > 0 ? () => controller.adjustArea(calls: calls - 1) : null,
          calls < 81 ? () => controller.adjustArea(calls: calls + 1) : null,
        ),
        Text(l.areaCallsHint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// What several [units] can be told together. Calls [then] afterwards.
List<Widget> groupOrders(
  AppLocalizations l,
  GameController controller,
  List<Unit> units, {
  VoidCallback? then,
  VoidCallback? leave,
}) {
  final explorers = controller.explorers(units);
  return [
    OutlinedButton(
      onPressed: units.isEmpty
          ? null
          : () {
              controller.orderAll(units, const Sentry());
              then?.call();
            },
      child: Text(l.sentry),
    ),
    OutlinedButton(
      onPressed: explorers.isEmpty
          ? null
          : () {
              controller.orderAll(explorers, const Explore());
              then?.call();
            },
      child: Text(l.explore),
    ),
    FilledButton(
      onPressed: units.isEmpty
          ? null
          : () {
              leave?.call();
              controller.chooseGroupTarget(units);
            },
      child: Text(l.areaSend),
    ),
  ];
}

/// A way out of what is being chosen, and one to confirm it.
class _PlanButtons extends StatelessWidget {
  const _PlanButtons(this.controller);
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plan = controller.preview;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 4,
      children: [
        if (plan != null &&
            const [PlanKind.journey, PlanKind.step].contains(plan.kind) &&
            controller.view.ownCities.containsKey(plan.target))
          TextButton(
            onPressed: () => controller.open(plan.target),
            child: Text(l.open),
          ),
        OutlinedButton(onPressed: controller.cancelMode, child: Text(l.cancel)),
        if (controller.mode == TapMode.pick)
          ...groupOrders(l, controller, controller.picked),
        if (plan?.path != null)
          FilledButton(
            onPressed: controller.go,
            child: Text(plan!.kind == PlanKind.area ? l.save : l.go),
          ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.controller, this.unit);
  final GameController controller;
  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final view = controller.view;
    final stats = view.rules[unit.type];
    final cargo = controller.cargoOf(unit);
    final details = [
      if (stats.speed > 0)
        l.movesOf(unit.movesLeft, view.rules.speed(unit.type, unit.hp)),
      if (stats.hp > 1) l.hpOf(unit.hp, stats.hp),
      ?switch (unit.flight) {
        Flight.orbit => l.inOrbit,
        Flight.reentry => l.inReentry,
        null => null,
      },
      // On the ground it does not matter.
      if (unit.fuel != null &&
          (stats.domain != Domain.orbit || unit.flight != null))
        l.fuelOf(unit.fuel!),
      if (unit.type == UnitType.oilfield)
        l.oilfieldStatus(unit, view.rules)
      else if (stats.hosts.isNotEmpty)
        stats.capacity > 50
            ? l.guestsOf(cargo.length)
            : l.cargoOf(
                controller.loadOf(unit),
                view.rules.capacity(unit.type, unit.hp),
              ),
      ?l.orderOf(unit, view.routes),
      if (switch (unit.order) {
            Construct(:final work) => view.turnsForWork(unit, work),
            RoadTo() => view.turnsForWork(unit, Work.road),
            _ => null,
          }
          case final turns?)
        l.turnsLeft(turns),
      if (view.rules.tires && !stats.isBuilding && !stats.explodes) ...[
        l.readinessName(unit.readiness),
        l.experienceName(unit.xp),
      ],
      if (controller.planned case final plan?) ?l.arrival(plan),
    ];
    return Row(
      children: [
        Expanded(
          child: Tooltip(
            message: l.show,
            child: InkWell(
              // The keyboard belongs to the map.
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(8),
              onTap: controller.showSelected,
              child: Row(
                children: [
                  UnitBadge(unit.type, colorOf(unit.owner), size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.unitName(unit.type),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(details.join(' · ')),
                        if (controller.boardingOnDeparture(unit) case final n
                            when n > 0)
                          Text(l.willBoard(n)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (cargo.isNotEmpty)
          PopupMenuButton<int>(
            onSelected: controller.select,
            tooltip: l.onBoard,
            icon: UnitBadge(cargo.first.type, colorOf(unit.owner), size: 28),
            itemBuilder: (_) => [
              for (final u in cargo)
                PopupMenuItem(
                  value: u.id,
                  child: Text(
                    [
                      l.unitName(u.type),
                      if (u.order != null) l.orderName(u.order!),
                    ].join(' · '),
                  ),
                ),
            ],
          ),
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: l.deselect,
          onPressed: controller.deselect,
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.controller, this.unit, {required this.wide});
  final bool wide;
  final GameController controller;
  final Unit unit;

  /// Lets the player choose what an engineer builds.
  Future<void> _build(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final works = controller.works;
    IconData icon(Work work) => switch (work) {
      Work.road => Icons.add_road,
      Work.mine => Icons.brightness_high,
      Work.clearMine => Icons.cleaning_services_outlined,
      Work.airbase => Icons.connecting_airports,
      Work.port => Icons.anchor,
      Work.fort => Icons.fort_outlined,
      Work.oilfield => Icons.oil_barrel_outlined,
    };
    final choice = await showModalBottomSheet<VoidCallback>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l.buildWhat,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              subtitle: Text(l.buildHint),
            ),
            for (final MapEntry(key: work, value: turns) in works.entries)
              ListTile(
                leading: Icon(icon(work)),
                title: Text(l.workName(work)),
                trailing: Text(l.turns(turns)),
                onTap: () => Navigator.pop(
                  context,
                  () => controller.order(Construct(work)),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.route),
              title: Text(l.workRoadTo),
              subtitle: Text(l.workRoadToHint),
              onTap: () => Navigator.pop(context, controller.chooseRoad),
            ),
          ],
        ),
      ),
    );
    // Something else may have been selected in the meantime.
    if (controller.selected?.id == unit.id) choice?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cargo = controller.cargoOf(unit);
    final stats = controller.view.rules[unit.type];
    final moves = controller.canTravel;
    _Action action(IconData icon, String label, VoidCallback onPressed) =>
        (icon: icon, label: label, onPressed: onPressed);
    final actions = [
      if (unit.order != null)
        action(
          Icons.close,
          unit.isDugIn ? l.leaveTrench : l.cancelOrder,
          () => controller.order(null),
        )
      else if (controller.view.units.containsKey(unit.guards))
        action(Icons.close, l.escortEnd, () => controller.order(null)),
      for (final depth in controller.depths)
        action(
          depth == controller.view.rules.depthsOf(unit.type).up
              ? Icons.vertical_align_top
              : Icons.vertical_align_bottom,
          switch (depth) {
            UnitType.deepSub => l.diveDeep,
            UnitType.submarine when unit.type == UnitType.surfacedSub => l.dive,
            _ => l.rise,
          },
          () => controller.changeDepth(depth),
        ),
      if (unit.type == UnitType.oilfield && controller.view.isMyTurn) ...[
        if (controller.view.ownCities.length > 1)
          action(
            Icons.local_shipping_outlined,
            l.setOilRoute,
            controller.chooseSupplyRoute,
          ),
        if (unit.supplyRoute != null)
          action(
            Icons.near_me_outlined,
            l.clearOilRoute,
            () => controller.send(SetOilRoute(unit.id, null)),
          ),
      ],
      if (controller.canLaunch)
        action(Icons.rocket_launch, l.launch, () async {
          if (await controller.launch()) sounds.play(Sound.launch);
        }),
      if (controller.canStrike)
        action(Icons.gps_fixed, l.detonate, controller.chooseStrike),
      if (controller.canReenter)
        action(Icons.south, l.reenter, controller.reenter),
      if (controller.canFire)
        action(Icons.gps_fixed, l.fire, controller.chooseTarget),
      if (controller.view.canAct(unit) && unit.order == null)
        action(Icons.redo, l.skip, controller.skip),
      if (controller.loadable(unit).isNotEmpty)
        action(Icons.download, l.loadAll, controller.loadAll),
      if (controller.landable(unit).isNotEmpty)
        action(Icons.upload, l.unloadAll, controller.land),
      if (cargo.any(controller.canGetOut))
        action(Icons.upload, l.unloadAll, controller.unloadAll),
      if (controller.shipFor(unit) != null)
        action(Icons.login, l.goAboard, controller.board),
      if (controller.canGetOut(unit))
        action(
          Icons.logout,
          l.goAshore,
          () => controller.send(Unload(unit.id)),
        ),
      if (controller.canWaitForCargo)
        action(
          Icons.hourglass_empty,
          l.waitForCargo,
          () => controller.order(const Loading()),
        ),
      // From here on, what is needed every day comes before what is rare. Only
      // engineers begin with their trade.
      if (controller.canBuildRoads)
        action(Icons.construction, l.build, () => _build(context)),
      if (unit.order is! Sentry && !unit.isDugIn && !stats.isBuilding)
        action(
          Icons.shield_outlined,
          l.sentry,
          () => controller.order(const Sentry()),
        ),
      if (moves &&
          !stats.explodes &&
          unit.order is! Explore &&
          controller.view.terrain.contains(null))
        action(
          Icons.explore_outlined,
          l.explore,
          () => controller.order(const Explore()),
        ),
      if (controller.canGoHome)
        action(
          Icons.home_outlined,
          l.goHome,
          () => controller.order(const GoHome()),
        ),
      if (controller.canGather)
        action(Icons.select_all, l.orderGather, controller.gather),
      if (controller.canPatrol)
        action(Icons.sync_alt, l.patrol, controller.choosePatrol),
      if (controller.canEscort)
        action(Icons.group_outlined, l.escort, controller.chooseEscorted),
      if (controller.canDigIn)
        action(
          Icons.fort_outlined,
          l.digIn,
          () => controller.order(const DigIn()),
        ),
      if (controller.canSettle)
        action(Icons.connecting_airports, l.buildAirbase, () async {
          final sure = await confirm(
            context,
            title: l.buildAirbase,
            text: l.buildAirbaseQuestion,
            action: l.buildAirbase,
          );
          if (sure) await controller.settle();
        }),
      if (controller.canRaze)
        action(Icons.remove_road, l.razeRoad, () async {
          final sure = await confirm(
            context,
            title: l.razeRoad,
            text: l.razeRoadQuestion,
            action: l.razeRoad,
          );
          if (sure) await controller.raze();
        }),
      if (controller.canAbandon)
        action(Icons.hiking, l.abandonTank, () async {
          final sure = await confirm(
            context,
            title: l.abandonTank,
            text: l.abandonTankQuestion,
            action: l.abandonTank,
          );
          if (sure) await controller.changeDepth(UnitType.army);
        }),
      if (controller.canPick(unit) &&
          controller.view.units.values.where(controller.canPick).length > 1)
        action(
          Icons.library_add_check_outlined,
          l.pickMore,
          () => controller.pickUnits([unit]),
        ),
      action(Icons.delete_outline, l.disband, () async {
        final sure = await confirm(
          context,
          title: l.disbandQuestion,
          text: controller.scrap > 0 ? l.disbandScrap(controller.scrap) : null,
          action: l.disband,
        );
        if (sure) await controller.disband();
      }),
    ];
    final chips = [
      for (final a in actions)
        ActionChip(
          avatar: Icon(a.icon),
          label: Text(a.label),
          onPressed: a.onPressed,
        ),
    ];
    if (wide) return Wrap(spacing: 8, children: chips);
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            // Every unit begins with its most important action.
            key: ValueKey(unit.id),
            scrollDirection: Axis.horizontal,
            child: Row(spacing: 8, children: chips),
          ),
        ),
        if (actions.length > 3)
          IconButton(
            icon: const Icon(Icons.apps),
            tooltip: l.allActions,
            onPressed: () => _all(context, actions),
          ),
      ],
    );
  }

  /// All actions at once: in the row, most of them are out of sight.
  Future<void> _all(BuildContext context, List<_Action> actions) async {
    final choice = await showModalBottomSheet<VoidCallback>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final a in actions)
              ListTile(
                leading: Icon(a.icon),
                title: Text(a.label),
                onTap: () => Navigator.pop(context, a.onPressed),
              ),
          ],
        ),
      ),
    );
    if (controller.selected?.id == unit.id) choice?.call();
  }
}

typedef _Action = ({IconData icon, String label, VoidCallback onPressed});
