import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../texts.dart';

/// Parts of the report, the most important first.
enum ReportGroup { important, halted, seen, built }

/// Where [event] belongs in the report of [viewer].
ReportGroup groupOf(GameEvent event, int viewer) => switch (event) {
  Combat(:final attackerOwner, :final defenderOwner) =>
    attackerOwner == viewer || defenderOwner == viewer
        ? ReportGroup.important
        : ReportGroup.seen,
  CityAttacked(:final attackerOwner, :final previousOwner) =>
    attackerOwner == viewer || previousOwner == viewer
        ? ReportGroup.important
        : ReportGroup.seen,
  Shelled(:final shooterOwner, :final targetOwner) =>
    shooterOwner == viewer || targetOwner == viewer
        ? ReportGroup.important
        : ReportGroup.seen,
  MineStruck(:final owner) =>
    owner == viewer ? ReportGroup.important : ReportGroup.seen,
  UnitLost() ||
  NuclearStrike() ||
  SurrenderOffered() ||
  PlayerEliminated() ||
  GameWon() ||
  TurnsSkipped() ||
  TurnStarted() ||
  SuppliesLost() ||
  CityRecovered() ||
  SiegeChanged() ||
  AreaReady() => ReportGroup.important,
  OrderHalted() => ReportGroup.halted,
  EnemySighted() || CityDiscovered() || UnitMoved() => ReportGroup.seen,
  UnitBuilt() || WorkDone() || SupplyUsed() => ReportGroup.built,
};

/// A line of the report; [built] tells which lines can be put together.
typedef ReportEntry = ({ReportGroup group, ReportLine line, UnitType? built});

/// What happened since the last turn, sorted by importance.
class ReportSheet extends StatefulWidget {
  const ReportSheet({
    super.key,
    required this.entries,
    required this.onShow,
    this.onReplay,
    this.placeOf,
  });

  final List<ReportEntry> entries;
  final void Function(ReportLine line) onShow;

  /// Near which city a line with a place belongs.
  final String? Function(ReportLine line)? placeOf;

  /// Null if there are no fights to look at.
  final VoidCallback? onReplay;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  /// The only group shown, null for all.
  ReportGroup? _only;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final groups = {
      for (final g in ReportGroup.values)
        if (widget.entries.where((e) => e.group == g).toList() case final list
            when list.isNotEmpty)
          g: list,
    };
    // A short report needs no headings.
    final long = groups.length > 1 && widget.entries.length > 5;
    String name(ReportGroup g) => switch (g) {
      ReportGroup.important => l.reportImportant,
      ReportGroup.halted => l.reportHalted,
      ReportGroup.seen => l.reportSeen,
      ReportGroup.built => l.reportBuilt,
    };
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(l.report, style: text.headlineSmall),
            trailing: widget.onReplay == null
                ? null
                : TextButton.icon(
                    icon: const Icon(Icons.replay),
                    label: Text(l.replayFights),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onReplay!();
                    },
                  ),
          ),
          if (groups.isEmpty) ListTile(title: Text(l.reportEmpty)),
          if (long)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 8,
                children: [
                  for (final MapEntry(key: g, value: list) in groups.entries)
                    FilterChip(
                      label: Text('${name(g)} ${list.length}'),
                      selected: _only == g,
                      onSelected: (on) => setState(() => _only = on ? g : null),
                    ),
                ],
              ),
            ),
          for (final MapEntry(key: g, value: list) in groups.entries)
            if (_only == null || _only == g) ...[
              if (long)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(name(g), style: text.titleSmall),
                ),
              ...g == ReportGroup.built
                  ? _built(l, list)
                  : list.map((e) => _row(e.line)),
            ],
        ],
      ),
    );
  }

  /// One line per type, which unfolds if there were several.
  Iterable<Widget> _built(AppLocalizations l, List<ReportEntry> list) sync* {
    for (final type in UnitType.values) {
      final same = list.where((e) => e.built == type).toList();
      if (same.length == 1) yield _row(same.single.line);
      if (same.length < 2) continue;
      yield ExpansionTile(
        key: PageStorageKey(type),
        title: Text(l.evBuiltMany(same.length, l.unitName(type))),
        shape: const Border(),
        childrenPadding: const EdgeInsets.only(left: 16),
        children: [for (final e in same) _row(e.line)],
      );
    }
  }

  Widget _row(ReportLine line) => ListTile(
    title: Text(line.text),
    subtitle: switch (line.pos == null ? null : widget.placeOf?.call(line)) {
      final place? => Text(place),
      null => null,
    },
    trailing: line.pos == null ? null : const Icon(Icons.my_location),
    onTap: line.pos == null
        ? null
        : () {
            Navigator.pop(context);
            widget.onShow(line);
          },
  );
}
