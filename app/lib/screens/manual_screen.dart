import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../map/figure.dart';
import '../sound/music.dart';
import '../texts.dart';
import '../map/glyphs.dart';
import '../theme.dart';
import 'rules_form.dart';
import 'unit_details.dart';

/// Everything worth knowing about the game, by chapter. Tells only what is
/// true for the chosen rules.
class ManualScreen extends StatefulWidget {
  const ManualScreen({
    super.key,
    this.rules = RuleSet.standard,
    this.view,
    this.unit,
    this.option,
  });

  /// Those of the current game, if there is one.
  final RuleSet rules;

  /// Of the player who is asking, if there is a game.
  final PlayerView? view;

  /// The unit to begin with, for opening the manual right there.
  final UnitType? unit;

  /// The option to begin with.
  final RuleOption? option;

  static Future<void> open(
    BuildContext context, {
    RuleSet? rules,
    PlayerView? view,
    UnitType? unit,
    RuleOption? option,
  }) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ManualScreen(
        rules: view?.rules ?? rules ?? RuleSet.standard,
        view: view,
        unit: unit,
        option: option,
      ),
    ),
  );

  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  /// Without options: what they add is told in chapters of their own.
  late RuleSet _rules = widget.rules.plain;

  static bool get _hasKeyboard =>
      kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS;

  final _first = GlobalKey();

  @override
  void initState() {
    super.initState();
    music.beginReading();
    if (widget.unit == null && widget.option == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_first.currentContext case final context? when mounted) {
        Scrollable.ensureVisible(context, alignment: 0.05);
      }
    });
  }

  @override
  void dispose() {
    music.endReading();
    super.dispose();
  }

  Widget _unit(UnitType type, RuleSet rules) => KeyedSubtree(
    key: type == widget.unit ? _first : ValueKey(type),
    child: UnitDetails(
      type,
      rules: rules,
      color: widget.view == null ? null : colorOf(widget.view!.player),
      production: widget.view?.efficiency.production ?? Efficiency.normal,
      unfolded: type == widget.unit,
    ),
  );

  Widget _picture(Widget figure) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: figure,
    ),
  );

  /// Everything an option adds, whether it is switched on or not.
  Widget _option(AppLocalizations l, RuleOption option) {
    final rules = _rules.withOptions({option, ?option.needs});
    final (icon, parts) = switch (option) {
      RuleOption.airborne => (
        Icons.paragliding,
        [
          (
            const MapFigure(
              ['0##...##', '###...#f', '##m...#1'],
              usesGround: true,
              marks: [
                UnitMark(4, 0, UnitType.airTransport),
                ArrowMark(0, 0, 4, 0, dashed: true),
                UnitMark(7, 0, UnitType.army),
                ArrowMark(4, 0, 6, 0, dashed: true),
                UnitMark(4, 2, UnitType.helicopter),
                ArrowMark(1, 1, 4, 2, dashed: true),
              ],
            ),
            [l.manualAirborneText, l.manualLift, l.manualHelicopter],
          ),
        ],
      ),
      RuleOption.deepSea => (
        Icons.waves,
        [
          (
            const MapFigure(
              ['##..~~~~', '0rr.~~~~', '##..~~~~'],
              usesGround: true,
              marks: [
                UnitMark(2, 1, UnitType.patrolBoat),
                UnitMark(3, 0, UnitType.surfacedSub),
                ArrowMark(3, 0, 5, 1, dashed: true),
                UnitMark(5, 1, UnitType.submarine),
                ArrowMark(5, 1, 7, 2, dashed: true),
                UnitMark(7, 2, UnitType.deepSub),
              ],
            ),
            [l.manualDeepSeaText, l.manualDepthsText, l.manualBoats],
          ),
        ],
      ),
      RuleOption.building => (
        Icons.construction,
        [
          (
            const MapFigure(
              ['0###f##', '##sssm#', '####s#1'],
              usesGround: true,
              roads: [(1, 0), (2, 1), (3, 1), (4, 1), (5, 1)],
              mines: [(1, 1)],
              marks: [
                UnitMark(5, 1, UnitType.engineer),
                UnitMark(3, 1, UnitType.tank),
                UnitMark(3, 2, UnitType.army, player: 1),
                ArrowMark(3, 2, 1, 1, dashed: true),
              ],
            ),
            [l.manualBuildingText, l.manualRoadsText, l.manualMinesText],
          ),
          (
            const MapFigure(
              ['...#####', '...##f#.', '..0####.'],
              usesGround: true,
              marks: [
                UnitMark(3, 1, UnitType.port),
                UnitMark(1, 1, UnitType.cruiser),
                ArrowMark(1, 1, 3, 1),
                UnitMark(6, 0, UnitType.fort),
                UnitMark(7, 0, UnitType.army, player: 1),
                UnitMark(6, 1, UnitType.army, player: 1),
              ],
            ),
            [l.manualFortsText],
          ),
        ],
      ),
      RuleOption.missiles => (
        Icons.satellite_alt,
        [
          (
            const MapFigure(
              ['0#f..##1', '###...##', '##m..f##'],
              usesGround: true,
              marks: [
                UnitMark(3, 0, UnitType.scoutSatellite, flight: Flight.orbit),
                ArrowMark(0, 0, 3, 0, dashed: true),
                UnitMark(
                  6,
                  2,
                  UnitType.armedSatellite,
                  player: 1,
                  flight: Flight.orbit,
                ),
                UnitMark(1, 1, UnitType.army),
              ],
            ),
            [l.manualOrbitText, l.manualSatellitesText],
          ),
          (
            const MapFigure(
              ['0##..#1#', '#f#...##', '###..#h#'],
              usesGround: true,
              marks: [
                UnitMark(2, 0, UnitType.shortMissile, flight: Flight.orbit),
                ArrowMark(0, 0, 2, 0),
                ArrowMark(2, 0, 4, 1, dashed: true),
                UnitMark(4, 1, UnitType.shortMissile, flight: Flight.reentry),
                ArrowMark(4, 1, 6, 0),
                UnitMark(6, 1, UnitType.antiAir, player: 1),
              ],
            ),
            [l.manualMissilesText, l.manualStrikeText],
          ),
        ],
      ),
      RuleOption.nukes => (
        Icons.warning_amber,
        [
          (
            const MapFigure(
              ['0#...##.', '##..#x#.', '#f.o.##1'],
              usesGround: true,
              marks: [
                UnitMark(3, 0, UnitType.longNuke, flight: Flight.reentry),
                ArrowMark(3, 0, 5, 1),
              ],
            ),
            [l.manualNukesText],
          ),
        ],
      ),
      RuleOption.economy => (
        Icons.oil_barrel_outlined,
        [
          (
            const MapFigure(
              ['0##f...', '##h#.#0', '#f###..'],
              usesGround: true,
              resources: [(2, 2), (4, 0)],
              marks: [
                UnitMark(1, 0, UnitType.engineer),
                ArrowMark(1, 0, 2, 2, dashed: true),
                UnitMark(4, 0, UnitType.oilfield),
              ],
            ),
            [l.manualEconomyText, l.manualOilText],
          ),
          (
            const MapFigure(
              ['0###f##', '##d##0#', 'f##.###'],
              usesGround: true,
              resources: [(2, 1)],
              marks: [
                UnitMark(2, 1, UnitType.oilfield),
                ArrowMark(2, 1, 0, 0),
                ArrowMark(0, 0, 5, 1, dashed: true),
              ],
            ),
            [l.manualSupplyText, l.manualScrapText],
          ),
        ],
      ),
      RuleOption.capital => (
        Icons.stars,
        [
          (
            const MapFigure(
              ['0##..##*', '##...###', '*#..##1#'],
              capitals: [(0, 0), (6, 2)],
              marks: [
                UnitMark(1, 0, UnitType.army),
                UnitMark(3, 1, UnitType.transport),
                UnitMark(5, 1, UnitType.army),
                ArrowMark(3, 1, 5, 1, dashed: true),
                ArrowMark(5, 1, 6, 2),
              ],
            ),
            [l.manualCapitalText],
          ),
        ],
      ),
      RuleOption.highGround => (
        Icons.visibility_outlined,
        [
          (
            const MapFigure(
              ['#####f##', '##h#####', '#f####m#'],
              usesGround: true,
              marks: [
                UnitMark(2, 1, UnitType.army),
                UnitMark(4, 1, UnitType.army, player: 1),
                ArrowMark(2, 1, 4, 1, dashed: true),
              ],
            ),
            [l.manualHighGroundText],
          ),
        ],
      ),
      RuleOption.woodland => (
        Icons.forest_outlined,
        [
          (
            const MapFigure(
              ['##f##f##', '#fff####', '0#ff###1'],
              usesGround: true,
              marks: [
                UnitMark(3, 1, UnitType.army),
                UnitMark(5, 1, UnitType.tank, player: 1),
                ArrowMark(5, 1, 4, 1, dashed: true),
              ],
            ),
            [l.manualWoodlandText],
          ),
        ],
      ),
      RuleOption.siege => (
        Icons.fort_outlined,
        [
          (
            const MapFigure(
              ['########', '##1###1#', '########'],
              capitals: [(2, 1), (6, 1)],
              marks: [
                UnitMark(2, 0, UnitType.army),
                UnitMark(1, 2, UnitType.army),
                UnitMark(3, 2, UnitType.army),
                UnitMark(5, 0, UnitType.army),
                UnitMark(5, 1, UnitType.army),
                UnitMark(5, 2, UnitType.army),
              ],
              blocked: [
                (1, 0), (2, 0), (3, 0), (1, 1), (3, 1), //
                (1, 2), (2, 2), (3, 2), (5, 0), (6, 0), //
                (5, 1), (5, 2), (6, 2),
              ],
              open: [(7, 0), (7, 1), (7, 2)],
            ),
            [l.manualSiegeText, l.manualSiegeBreakText],
          ),
        ],
      ),
    };
    final open = option == widget.option || option.units.contains(widget.unit);
    final theme = Theme.of(context).textTheme;
    final isOn = widget.view?.rules.options.contains(option);
    return KeyedSubtree(
      key: option == widget.option ? _first : ValueKey(option),
      child: ExpansionTile(
        initiallyExpanded: open,
        leading: Icon(icon),
        title: Text(l.optionName(option)),
        subtitle: Text(switch (isOn) {
          null => l.optionHint(option),
          true => l.optionOn,
          false => l.optionOff,
        }),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (figure, texts) in parts) ...[
            Align(alignment: Alignment.centerLeft, child: _picture(figure)),
            Text(texts.join('\n\n')),
            const SizedBox(height: 16),
          ],
          if (option.units.isNotEmpty) Text(l.units, style: theme.titleMedium),
          for (final type in rules.types)
            if (option.units.contains(type)) _unit(type, rules),
        ],
      ),
    );
  }

  /// All units one below the other, each to be unfolded.
  Widget _units(AppLocalizations l) {
    return ExpansionTile(
      key: ValueKey(l.units),
      initiallyExpanded: widget.unit != null && _rules.has(widget.unit!),
      leading: const UnitsIcon(),
      title: Text(l.units),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final type in _rules.types) _unit(type, _rules)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final air = _rules.has(UnitType.fighter);
    final sample = RuleSet.standard;
    String chance(UnitType a, UnitType d) =>
        l.percent(winChance(sample, a, sample[a].hp, d));
    final chapters = [
      (
        Icons.flag_outlined,
        l.manualGoal,
        const MapFigure(
          ['0###..1#', '##*#..##', '.##...*#'],
          marks: [UnitMark(1, 0, UnitType.army), ArrowMark(1, 0, 2, 1)],
        ),
        [l.manualGoalText],
      ),
      (
        Icons.location_city,
        l.manualCities,
        const MapFigure(
          ['##..###', '#0..#0#', '###..##'],
          marks: [
            UnitMark(2, 1, UnitType.destroyer),
            UnitMark(4, 0, UnitType.army),
            ArrowMark(5, 1, 4, 0),
          ],
        ),
        [l.manualCitiesText, if (_rules.fasterRepeats) l.manualRepeat],
      ),
      if (_rules.citiesDiffer)
        (
          Icons.speed,
          l.manualCityWork,
          const MapFigure(
            ['##f##m#', '#0##0##', '###f#0#'],
            usesGround: true,
            marks: [
              LabelMark(1, 1, '110 %'),
              LabelMark(4, 1, '64 %'),
              LabelMark(5, 2, '90 %'),
            ],
          ),
          [l.manualAdvancedCities],
        ),
      (
        Icons.route,
        l.helpOrders,
        const MapFigure(
          ['0######', '##..###', '#######'],
          marks: [
            UnitMark(1, 1, UnitType.army),
            ArrowMark(1, 1, 2, 2),
            ArrowMark(2, 2, 5, 2, dashed: true),
          ],
        ),
        [l.helpOrdersText, if (air) l.manualHome],
      ),
      (
        Icons.gps_fixed,
        l.manualFights,
        MapFigure(
          const ['###*##.', '#######', '######.'],
          marks: [
            const UnitMark(2, 1, UnitType.army),
            const ArrowMark(2, 1, 3, 0),
            LabelMark(3, 0, l.percent(sample.captureChance / 100)),
            const UnitMark(3, 2, UnitType.army, player: 1),
            const ArrowMark(2, 1, 3, 2),
            LabelMark(3, 2, chance(UnitType.army, UnitType.army)),
            const UnitMark(6, 2, UnitType.cruiser),
            const UnitMark(5, 1, UnitType.army, player: 1),
            const ArrowMark(6, 2, 5, 1),
            LabelMark(5, 1, chance(UnitType.cruiser, UnitType.army)),
          ],
        ),
        [l.manualFightsText, if (_rules.damageWeakens) l.manualAdvancedDamage],
      ),
      if (_rules.types.any((t) => _rules[t].fireRange > 0))
        (
          Icons.adjust,
          l.manualFire,
          MapFigure(
            const ['0##f##..', '######..', '###f###.'],
            usesGround: true,
            marks: [
              const UnitMark(1, 1, UnitType.lightArtillery),
              const UnitMark(3, 0, UnitType.army, player: 1),
              const ArrowMark(1, 1, 3, 0),
              LabelMark(3, 0, l.percent(_rules.coverHitChance / 100)),
              const UnitMark(3, 1, UnitType.army, player: 1),
              const ArrowMark(1, 1, 3, 1),
              LabelMark(3, 1, l.percent(_rules.hitChance / 100)),
              const UnitMark(7, 0, UnitType.cruiser),
              const UnitMark(5, 1, UnitType.tank, player: 1),
              const ArrowMark(7, 0, 5, 1),
            ],
          ),
          [l.manualFireText, l.manualFlak],
        ),
      if (_rules.digsIn)
        (
          Icons.fort_outlined,
          l.manualDigIn,
          const MapFigure(
            ['###f##', '0#####', '######'],
            usesGround: true,
            marks: [
              UnitMark(2, 1, UnitType.army, dugIn: true),
              UnitMark(4, 1, UnitType.army, player: 1),
              ArrowMark(4, 1, 2, 1),
              LabelMark(4, 1, '33 %'),
            ],
          ),
          [l.manualDigInText, if (_rules.tires) l.manualTired],
        ),
      (
        Icons.directions_boat_outlined,
        l.helpShips,
        const MapFigure(
          ['##.....#', '#0....##', '##...##*'],
          marks: [
            UnitMark(5, 0, UnitType.transport),
            LabelMark(5, 0, '6/6'),
            ArrowMark(1, 1, 5, 0, dashed: true),
            ArrowMark(5, 0, 6, 1),
          ],
        ),
        [
          l.helpShipsText,
          if (_rules.has(UnitType.submarine)) l.manualSubmarines,
        ],
      ),
      if (_rules.has(UnitType.truck))
        (
          Icons.local_shipping_outlined,
          l.manualCarriers,
          const MapFigure(
            ['0####f##', '####m###', 'f####s#1'],
            usesGround: true,
            marks: [
              UnitMark(1, 1, UnitType.truck),
              ArrowMark(0, 0, 1, 1, dashed: true),
              ArrowMark(1, 1, 3, 1),
              UnitMark(5, 1, UnitType.heavyArtillery),
              ArrowMark(5, 1, 7, 2),
            ],
          ),
          [l.manualTruck],
        ),
      if (air)
        (
          Icons.flight,
          l.helpFighters,
          const MapFigure(
            ['##....##', '0#....#1', '##....##'],
            marks: [
              UnitMark(4, 0, UnitType.fighter),
              ArrowMark(0, 1, 4, 0, dashed: true),
              ArrowMark(4, 0, 7, 1),
              UnitMark(3, 2, UnitType.carrier),
              ArrowMark(7, 1, 3, 2, dashed: true),
            ],
          ),
          [l.helpFightersText],
        ),
      if (_rules.has(UnitType.airbase))
        (
          Icons.connecting_airports,
          l.manualAirBases,
          const MapFigure(
            ['0f....##', '##...f#1', '#.....##'],
            usesGround: true,
            marks: [
              UnitMark(6, 0, UnitType.airbase),
              UnitMark(3, 0, UnitType.bomber),
              ArrowMark(0, 0, 3, 0, dashed: true),
              ArrowMark(3, 0, 6, 0),
              ArrowMark(6, 0, 7, 1),
            ],
          ),
          [l.manualAdvancedAir],
        ),
      (
        Icons.visibility_outlined,
        l.sight,
        const MapFigure(
          ['##..????', '0##.????', '###..???'],
          marks: [
            UnitMark(2, 1, UnitType.army),
            UnitMark(3, 0, UnitType.transport, player: 1, faint: true),
          ],
        ),
        [l.manualSightText, if (_rules.citySight > 1) l.manualFarSight],
      ),
      (
        Icons.map_outlined,
        l.helpMap,
        null,
        [l.helpMapText, if (air) l.manualReach],
      ),
      (
        Icons.smart_toy_outlined,
        l.manualComputers,
        null,
        [l.manualComputersText],
      ),
      (Icons.flag_outlined, l.missions, null, [l.manualCampaignText]),
      (Icons.brush_outlined, l.manualWorkshop, null, [l.manualWorkshopText]),
      (Icons.group_outlined, l.manualOthers, null, [l.manualOthersText]),
      (Icons.history, l.manualAfter, null, [l.manualAfterText]),
      if (_hasKeyboard)
        (Icons.keyboard_outlined, l.manualKeys, null, [l.manualKeysText]),
    ];
    return ManualPage(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: RulesChoice(
            _rules,
            withOptions: false,
            onChanged: (r) => setState(() => _rules = r),
          ),
        ),
        for (final (icon, title, figure, texts) in chapters) ...[
          ManualChapter(
            key: ValueKey(title),
            icon: icon,
            title: title,
            picture: figure,
            text: texts.join('\n\n'),
          ),
          // Right after the cities, which build them.
          if (title == l.manualCities) _units(l),
          if (title == l.helpOrders && _rules.usesGround)
            _GroundChapter(_rules),
        ],
        if (_rules.possible.isNotEmpty) ...[
          ListTile(
            title: Text(
              l.manualOptions,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            subtitle: Text(l.manualOptionsHint),
          ),
          for (final o in _rules.possible) _option(l, o),
        ],
      ],
    );
  }
}

/// All kinds of ground with a picture and what they do.
class _GroundChapter extends StatelessWidget {
  const _GroundChapter(this.rules);
  final RuleSet rules;

  static const _signs = {
    Ground.clear: '#',
    Ground.forest: 'f',
    Ground.hills: 'h',
    Ground.river: 'r',
    Ground.swamp: 's',
    Ground.desert: 'd',
    Ground.mountain: 'm',
    Ground.peak: '^',
    Ground.deep: '~',
    Ground.waste: 'x',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ManualChapter(
      icon: Icons.terrain,
      title: l.manualGround,
      text: l.manualGroundText,
      children: [
        for (final MapEntry(key: ground, value: sign) in _signs.entries)
          if (switch (ground) {
            Ground.deep => rules.depths,
            Ground.waste => rules.has(UnitType.shortNuke),
            _ => true,
          })
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 128,
                    child: MapFigure([sign * 2], usesGround: true),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.groundName(ground),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(l.groundEffect(ground, rules)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

/// Opens the manual from a title bar.
class ManualButton extends StatelessWidget {
  const ManualButton({super.key, this.rules, this.color});
  final RuleSet? rules;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.menu_book),
    color: color,
    tooltip: AppLocalizations.of(context).manual,
    onPressed: () => ManualScreen.open(context, rules: rules),
  );
}
