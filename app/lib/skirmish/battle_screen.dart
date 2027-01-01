import 'dart:async';

import 'package:empire_skirmish/empire_skirmish.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import 'battle_view.dart';
import 'game.dart';

extension SkirmishTexts on AppLocalizations {
  String troop(TroopType type) => switch (type) {
    TroopType.infantry => army,
    TroopType.antiTank => troopAntiTank,
    TroopType.scout => troopScout,
    TroopType.truck => truck,
    TroopType.tank => tank,
    TroopType.heavyTank => troopHeavyTank,
    TroopType.artillery => troopArtillery,
    TroopType.rockets => troopRockets,
  };

  String troopHint(TroopType type) => switch (type) {
    TroopType.infantry => troopInfantryHint,
    TroopType.antiTank => troopAntiTankHint,
    TroopType.scout => troopScoutHint,
    TroopType.truck => troopTruckHint,
    TroopType.tank => troopTankHint,
    TroopType.heavyTank => troopHeavyTankHint,
    TroopType.artillery => troopArtilleryHint,
    TroopType.rockets => troopRocketsHint,
  };

  String fieldName(Field field) => switch (field) {
    Field.plain => fieldPlain,
    Field.road => fieldRoad,
    Field.forest => fieldWoods,
    Field.hills => fieldHills,
    Field.mountain => fieldMountain,
    Field.river || Field.sea => fieldWater,
    Field.city => fieldCity,
    Field.barracks => fieldBarracks,
    Field.headquarters => fieldHeadquarters,
  };
}

/// All rules on one sheet, with everybody there is.
Future<void> showSkirmishRules(
  BuildContext context,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (context) {
    final l = AppLocalizations.of(context);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        Text(l.skirmishRules, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              for (final (i, part) in l.skirmishRulesText.split('**').indexed)
                TextSpan(
                  text: part,
                  style: i.isOdd
                      ? const TextStyle(fontWeight: FontWeight.bold)
                      : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final type in TroopType.values) _TroopTile(type, player: 0),
      ],
    );
  },
);

class _TroopTile extends StatelessWidget {
  const _TroopTile(this.type, {required this.player, this.onTap});
  final TroopType type;
  final int player;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: TroopBadge(type, player),
      title: Text(l.troop(type)),
      subtitle: Text(
        '${l.troopHint(type)}\n'
        '${l.skirmishStats(10, type.speed, type.sight)}',
      ),
      trailing: _Price(type.price),
      onTap: onTap,
    );
  }
}

class _Price extends StatelessWidget {
  const _Price(this.amount);
  final int amount;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      const Icon(Icons.inventory_2_outlined, size: 16),
      Text('$amount', style: Theme.of(context).textTheme.titleMedium),
    ],
  );
}

class BattleScreen extends StatefulWidget {
  const BattleScreen(this.game, {super.key});
  final SkirmishGame game;

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  SkirmishGame get _game => widget.game;
  Battle get _battle => _game.battle;

  @override
  void initState() {
    super.initState();
    _game
      ..onAmbush = _ambush
      ..addListener(_changed);
    // It was left while the computer was playing.
    if (_game.isFoesTurn) unawaited(_game.playFoe());
  }

  @override
  void dispose() {
    _game
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _ambush() {
    if (mounted) {
      showMessage(context, AppLocalizations.of(context).skirmishAmbush);
    }
  }

  void _changed() => setState(() {});

  Future<void> _end() async {
    final l = AppLocalizations.of(context);
    final left = _game.ready.length;
    if (left > 0 &&
        !await confirm(
          context,
          text: l.skirmishEndQuestion(left),
          action: l.endTurn,
        )) {
      return;
    }
    if (mounted) await _game.send(const EndTurn());
  }

  Future<void> _giveUp() async {
    final l = AppLocalizations.of(context);
    if (await confirm(
          context,
          title: l.skirmishGiveUp,
          text: l.skirmishGiveUpQuestion,
          action: l.skirmishGiveUp,
        ) &&
        mounted) {
      await _game.send(const GiveUp());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final funds = _battle.funds[_game.viewer];
    final more = _battle.incomeOf(_game.viewer);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(l.turnN(_battle.turn)),
        actions: [
          if (!_game.isCovered)
            Tooltip(
              message: l.skirmishFunds(funds, more),
              child: Row(
                spacing: 4,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 18),
                  Text('$funds  (+$more)'),
                ],
              ),
            ),
          IconButton(
            tooltip: l.skirmishRules,
            onPressed: () => showSkirmishRules(context),
            icon: const Icon(Icons.help_outline),
          ),
          IconButton(
            tooltip: l.skirmishGiveUp,
            onPressed: _game.isMyTurn ? _giveUp : null,
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final isWide = box.maxWidth > box.maxHeight;
            final map = Expanded(child: BattleView(_game));
            final panel = Material(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: isWide
                  ? SizedBox(
                      width: 300,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: _panel(l),
                      ),
                    )
                  : ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: 148,
                        maxHeight: box.maxHeight * 0.5,
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: _panel(l),
                      ),
                    ),
            );
            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [map, panel],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [map, panel],
                  );
          },
        ),
      ),
    );
  }

  Widget _panel(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    if (_battle.winner case final winner?) {
      return _column([
        Text(
          _game.foe == SkirmishFoe.human
              ? l.skirmishPlayerWon(winner + 1)
              : winner == _game.viewer
              ? l.skirmishWon
              : l.defeat,
          style: text.headlineSmall,
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.skirmishAgain),
        ),
      ]);
    }
    if (_game.isCovered) {
      return _column([
        Text(l.skirmishHandOver(_battle.player + 1), style: text.headlineSmall),
        FilledButton(
          onPressed: _game.uncover,
          child: Text(FrameLocalizations.of(context).begin),
        ),
      ]);
    }
    if (_game.isFoesTurn) {
      return _column([
        Text(l.skirmishTheirTurn),
        const LinearProgressIndicator(),
      ]);
    }
    if (_game.selected case final t?) return _orders(l, t);
    if (_game.barracks case final pos?) return _shop(l, pos);
    if (_game.watched case final t?) {
      return _column([_about(l, t, t.pos), _endButtons(l)]);
    }
    return _column([Text(l.skirmishHint), _endButtons(l)]);
  }

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: children,
  );

  Widget _endButtons(AppLocalizations l) {
    final left = _game.ready.length;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: left > 0
              ? FilledButton(
                  onPressed: _game.isMyTurn ? _game.selectNext : null,
                  child: Text(l.skirmishNext(left)),
                )
              : FilledButton(
                  onPressed: _game.isMyTurn ? _end : null,
                  child: Text(l.endTurn),
                ),
        ),
        if (left > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: _game.isMyTurn ? _end : null,
              child: Text(l.endTurn),
            ),
          ),
      ],
    );
  }

  Widget _about(AppLocalizations l, Troop t, int pos, {Widget? trailing}) {
    final field = _battle.fields[pos];
    return Row(
      spacing: 12,
      children: [
        TroopBadge(t.type, t.owner),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.troop(t.type),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(l.skirmishStats(t.strength, t.type.speed, t.type.sight)),
              Text('${l.fieldName(field)} · ${l.skirmishCover(field.cover)}'),
              if (t.taken > 0) Text(l.skirmishTaking(t.taken)),
              if (_battle.passengerOf(t) case final guest?
                  when t.owner == _game.viewer)
                Text(l.skirmishPassenger(l.troop(guest.type))),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _orders(AppLocalizations l, Troop t) {
    final pos = _game.place!;
    final close = IconButton(
      tooltip: l.cancel,
      onPressed: _game.clear,
      icon: const Icon(Icons.close),
    );
    final target = _game.target;
    if (target != null) {
      final foe = _battle.at(target)!;
      return _column([
        _about(l, t, pos, trailing: close),
        _forecast(l, t, foe, pos),
        FilledButton.icon(
          onPressed: () => _game.act(Attack(target)),
          icon: const Icon(Icons.gps_fixed),
          label: Text(l.skirmishAttack),
        ),
      ]);
    }
    final joins = _battle.canJoinAt(t, pos);
    final canLetOff =
        !joins && _battle.around(pos).any((p) => _battle.canUnload(t, pos, p));
    return _column([
      _about(l, t, pos, trailing: close),
      if (_game.isUnloading)
        Text(l.skirmishUnloadWhere)
      else ...[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (joins)
              FilledButton(
                onPressed: () => _game.act(const Join()),
                child: Text(
                  _battle.at(pos)!.type == t.type
                      ? l.skirmishMerge
                      : l.skirmishBoard,
                ),
              ),
            if (!joins && _battle.canTake(t, pos))
              FilledButton.icon(
                onPressed: () => _game.act(const Take()),
                icon: const Icon(Icons.flag),
                label: Text(l.skirmishTake),
              ),
            if (canLetOff)
              FilledButton(
                onPressed: _game.letOff,
                child: Text(l.skirmishUnload),
              ),
            if (!joins)
              OutlinedButton(
                onPressed: () => _game.act(const Stay()),
                child: Text(l.skirmishStay),
              ),
          ],
        ),
        if (_game.to == null) Text(l.skirmishMoveHint),
      ],
    ]);
  }

  /// What is left of both, in the numbers shown on the map.
  Widget _forecast(AppLocalizations l, Troop t, Troop foe, int from) {
    final hit = _battle.damageOf(t, foe), back = _battle.returnOf(t, foe, from);
    String left(Troop who, Damage d) {
      int strength(int damage) => (who.health - damage + 9) ~/ 10;
      final low = strength(d.most), high = strength(d.least);
      return low == high ? '$low' : '$low–$high';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          l.skirmishForecast(l.troop(foe.type), foe.strength, left(foe, hit)),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          back.most == 0
              ? l.skirmishNoReturn
              : l.skirmishForecast(l.skirmishYou, t.strength, left(t, back)),
        ),
      ],
    );
  }

  Widget _shop(AppLocalizations l, int pos) {
    final funds = _battle.funds[_game.viewer];
    final colors = Theme.of(context).colorScheme;
    return _column([
      Row(
        children: [
          Expanded(
            child: Text(
              l.skirmishBuy,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          _Price(funds),
          IconButton(
            tooltip: l.cancel,
            onPressed: _game.clear,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      for (final type in TroopType.values)
        Opacity(
          opacity: _battle.canBuy(pos, type) ? 1 : 0.4,
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _TroopTile(
                type,
                player: _game.viewer,
                onTap: _battle.canBuy(pos, type)
                    ? () => unawaited(_game.send(Buy(pos, type)))
                    : null,
              ),
            ),
          ),
        ),
    ]);
  }
}
