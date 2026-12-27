import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../online/online_session.dart';
import '../online/waiting_panel.dart';
import '../sound/sounds.dart';
import '../texts.dart';
import '../theme.dart';
import 'dialogs.dart';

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
  });

  final GameController controller;
  final VoidCallback onEndTurn;

  /// Ends the turn and lets standing orders go on until something happens.
  final VoidCallback onFastForward;

  /// Whether there is room for several rows of actions.
  final bool wide;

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
      if (controller.session.busy) {
        return Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.computerThinking, textAlign: TextAlign.center),
          ),
        );
      }
      if (controller.session case final OnlineSession online
          when !controller.view.isMyTurn) {
        return WaitingPanel(online, onMessages: onMessages, onReview: onReview);
      }
      final unit = controller.selected;
      final waiting = controller.openIssues;
      return Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.mode != TapMode.normal)
                _Hint(controller)
              else if (unit != null) ...[
                _Info(controller, unit),
                const SizedBox(height: 8),
                if (controller.preview != null)
                  _Preview(controller)
                else
                  _Actions(controller, unit, wide: wide),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: waiting > 0
                        ? OutlinedButton(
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
                        ? FilledButton.tonal(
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

class _Hint extends StatelessWidget {
  const _Hint(this.controller);
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(switch (controller.mode) {
            TapMode.patrol => l.choosePatrol,
            TapMode.escort => l.chooseEscorted,
            TapMode.fire => l.chooseTarget,
            TapMode.road => l.chooseRoad,
            TapMode.strike => l.chooseStrike,
            TapMode.supply => l.chooseSupplyRoute,
            TapMode.airRoute => l.chooseAirRoute(
              controller.view.rules[UnitType.fighter].range!,
            ),
            _ => l.chooseRally,
          }),
        ),
        TextButton(onPressed: controller.cancelMode, child: Text(l.cancel)),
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
      if (unit.order != null) l.orderName(unit.order!),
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
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.controller);
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final preview = controller.preview!;
    final view = controller.view;
    return Row(
      children: [
        Expanded(
          child: Text(
            preview.path == null
                ? l.noRoute
                : preview.turns == 0
                ? l.arrivesNow
                : l.routeTurns(preview.turns),
          ),
        ),
        if (view.ownCities.containsKey(preview.target))
          TextButton(
            onPressed: () => controller.open(preview.target),
            child: Text(l.open),
          ),
        if (preview.path != null)
          FilledButton(onPressed: controller.go, child: Text(l.go))
        else
          TextButton(onPressed: controller.cancelMode, child: Text(l.cancel)),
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
    Widget action(IconData icon, String label, VoidCallback onPressed) =>
        ActionChip(
          avatar: Icon(icon),
          label: Text(label),
          onPressed: onPressed,
        );
    final actions = [
      if (unit.order != null)
        action(
          Icons.close,
          unit.isDugIn ? l.leaveTrench : l.cancelOrder,
          () => controller.order(null),
        ),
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
      if (controller.canGoHome)
        action(
          Icons.home_outlined,
          l.goHome,
          () => controller.order(const GoHome()),
        ),
      if (controller.canBuildRoads)
        action(Icons.construction, l.build, () => _build(context)),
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
      if (controller.canDigIn)
        action(
          Icons.fort_outlined,
          l.digIn,
          () => controller.order(const DigIn()),
        ),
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
      if (moves && !stats.explodes)
        action(Icons.sync_alt, l.patrol, controller.choosePatrol),
      if (controller.canEscort)
        action(Icons.group_outlined, l.escort, controller.chooseEscorted),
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
    return wide
        ? Wrap(spacing: 8, children: actions)
        : SingleChildScrollView(
            // Every unit begins with its most important action.
            key: ValueKey(unit.id),
            scrollDirection: Axis.horizontal,
            child: Row(spacing: 8, children: actions),
          );
  }
}
