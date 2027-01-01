import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../session/campaign.dart';
import '../session/workshop.dart';
import '../texts.dart';
import 'draft_form.dart';
import 'draft_view.dart';

/// The city and the units on one field of a map that is being made.
class FieldSheet extends StatefulWidget {
  const FieldSheet({
    super.key,
    required this.draftOf,
    required this.field,
    required this.kind,
    required this.change,
  });

  final Draft Function() draftOf;
  final Field field;
  final WorkKind kind;

  /// Runs something that changes the draft.
  final void Function(VoidCallback) change;

  @override
  State<FieldSheet> createState() => _FieldSheetState();
}

class _FieldSheetState extends State<FieldSheet> {
  late final _name = TextEditingController(text: _draft.names[widget.field]);

  Draft get _draft => widget.draftOf();
  Field get _field => widget.field;
  bool get _isMap => widget.kind == WorkKind.map;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) {
    widget.change(change);
    setState(() {});
    // Nothing is left to be shown.
    if (!_draft.isCity(_field) && !_draft.units.any((u) => u.field == _field)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = _draft;
    // Whoever goes back without leaving the field has typed the name as well.
    return PopScope(
      onPopInvokedWithResult: (_, _) => _rename(_name.text),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            if (d.isCity(_field)) ..._city(l, d),
            for (final (i, u) in d.units.indexed.toList())
              if (u.field == _field) _unit(l, d, i, u),
          ],
        ),
      ),
    );
  }

  List<Widget> _city(AppLocalizations l, Draft d) {
    final text = Theme.of(context).textTheme;
    final isGoal = goalFields(d).contains(_field);
    return [
      Text(l.toolCity, style: text.titleLarge),
      const SizedBox(height: 12),
      TextField(
        controller: _name,
        maxLength: Draft.maxName,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          counterText: '',
          border: const OutlineInputBorder(),
          labelText: l.nameOfCity,
          hintText: d.nameOf(_field),
        ),
        // Not with every letter, or undoing would take ages.
        onSubmitted: _rename,
        onTapOutside: (_) {
          FocusScope.of(context).unfocus();
          _rename(_name.text);
        },
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          for (final owner in [
            null,
            for (var i = 0; i < (_isMap ? GameState.maxPlayers : 2); i++) i,
          ])
            ChoiceChip(
              avatar: owner == null ? null : PlayerFlag(owner),
              showCheckmark: false,
              label: Text(
                owner == null
                    ? l.sideNobody
                    : _isMap
                    ? l.playerN(owner + 1)
                    : owner == 0
                    ? l.sideYou
                    : l.sideOpponent,
              ),
              selected: d.ownerOf(_field) == owner,
              onSelected: (_) => _change(
                () => d.paint(_field, owner == null ? '*' : '$owner'),
              ),
            ),
        ],
      ),
      if (d.rules.citiesDiffer) ...[
        NumberRow(
          label: l.cityPercent,
          value: d.quality[_field] ?? RuleSet.fullCity,
          min: RuleSet.minCity,
          max: RuleSet.maxCity,
          step: 10,
          onChanged: (v) => _change(
            () => v == RuleSet.fullCity
                ? d.quality.remove(_field)
                : d.quality[_field] = v,
          ),
        ),
        DropdownButtonFormField<UnitType?>(
          initialValue: d.specialties[_field],
          isExpanded: true,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: l.specialty,
          ),
          items: [
            DropdownMenuItem(child: Text(l.none)),
            for (final t in d.rules.buildable)
              DropdownMenuItem(value: t, child: Text(l.unitName(t))),
          ],
          onChanged: (t) => _change(
            () => t == null
                ? d.specialties.remove(_field)
                : d.specialties[_field] = t,
          ),
        ),
      ],
      if (d.rules.hasCapitals && d.ownerOf(_field) != null)
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.stars),
          title: Text(l.optionCapital),
          subtitle: Text(l.editorCapitalHint),
          value: d.capitals.contains(_field),
          onChanged: (on) => _change(() {
            final owner = d.ownerOf(_field);
            d.capitals.removeWhere((f) => d.ownerOf(f) == owner);
            if (on) d.capitals.add(_field);
          }),
        ),
      if (!_isMap && _canBeGoal(d))
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.flag),
          title: Text(l.cityIsGoal),
          subtitle: Text(l.goalKindName(d.goal)),
          value: isGoal,
          onChanged: (on) => _change(() => d.goal = _goalWith(d.goal, on)),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _change(() => d.paint(_field, Draft.land)),
          icon: const Icon(Icons.delete_outline),
          label: Text(l.removeCity),
        ),
      ),
      const Divider(),
    ];
  }

  void _rename(String name) {
    final d = _draft, to = name.trim();
    if (!d.isCity(_field) || to == (d.names[_field] ?? '')) return;
    _change(() => to.isEmpty ? d.names.remove(_field) : d.names[_field] = to);
  }

  bool _canBeGoal(Draft d) => switch (d.goal) {
    Conquer() || Defend() || Ashore() || Raze() => true,
    Sink() || Have() || Own() => false,
  };

  Goal _goalWith(Goal goal, bool on) => switch (goal) {
    Conquer(:final cities, :final secret) => Conquer([
      for (final f in cities)
        if (f != _field) f,
      if (on) _field,
    ], secret: secret),
    // There is always one of these; another one can take its place.
    Defend() => on ? Defend(_field) : goal,
    Ashore(:final count) => on ? Ashore(_field, count) : goal,
    Raze() => on ? Raze(_field) : goal,
    _ => goal,
  };

  Widget _unit(AppLocalizations l, Draft d, int i, Setup u) {
    final stats = d.rules[u.type];
    void put(Setup next) => _change(() => d.units[i] = next);
    final cargo = [
      for (final t in d.rules.types)
        if (d.roomFor(u.type, t, u.hp) > 0) t,
    ];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 8,
              children: [
                PlayerFlag(u.owner),
                Expanded(
                  child: Text(
                    l.unitName(u.type),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l.removeUnit,
                  onPressed: () => _change(() => d.units.removeAt(i)),
                ),
              ],
            ),
            if (stats.hp > 1)
              NumberRow(
                label: l.hitPoints,
                value: u.hp ?? stats.hp,
                min: 1,
                max: stats.hp,
                onChanged: (v) =>
                    put(u.copyWith(hp: () => v == stats.hp ? null : v)),
              ),
            if (!_isMap)
              _tags(l, u.owner, u.tag, (t) => put(u.copyWith(tag: () => t))),
            if (cargo.isNotEmpty) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<UnitType?>(
                key: ValueKey((i, u.cargo)),
                initialValue: u.cargo,
                isExpanded: true,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: l.onBoard,
                ),
                items: [
                  DropdownMenuItem(child: Text(l.none)),
                  for (final t in cargo)
                    DropdownMenuItem(value: t, child: Text(l.unitName(t))),
                ],
                onChanged: (t) => put(
                  u.copyWith(
                    cargo: () => t,
                    count: t == null ? 0 : 1,
                    cargoTag: () => null,
                  ),
                ),
              ),
              if (u.cargo case final type?) ...[
                NumberRow(
                  label: l.howMany,
                  value: u.count,
                  min: 1,
                  max: d.roomFor(u.type, type, u.hp),
                  onChanged: (v) => put(u.copyWith(count: v)),
                ),
                if (!_isMap)
                  _tags(
                    l,
                    u.owner,
                    u.cargoTag,
                    (t) => put(u.copyWith(cargoTag: () => t)),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// One protects one's own and hunts the others.
  Widget _tags(
    AppLocalizations l,
    int owner,
    Tag? tag,
    ValueChanged<Tag?> onChanged,
  ) => Wrap(
    spacing: 8,
    children: [
      for (final t in Tag.values)
        if (t == tag || (t == Tag.keep) == (owner == 0))
          FilterChip(
            avatar: Icon(tagIcon(t), color: tagColor(t), size: 18),
            label: Text(l.tagName(t)),
            showCheckmark: false,
            selected: tag == t,
            onSelected: (on) => onChanged(on ? t : null),
          ),
    ],
  );
}
