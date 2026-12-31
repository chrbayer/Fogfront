import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/campaign.dart';
import '../session/workshop.dart';
import '../texts.dart';
import 'campaign_screen.dart';
import 'map_form.dart';
import 'mission_scenery.dart';
import 'picture_form.dart';
import 'rules_form.dart';

/// Everything about a map or a mission that is not drawn: rules, goal, texts
/// and picture. Changes the draft at once.
class DraftForm extends StatefulWidget {
  const DraftForm(this.kind, this.draft, {super.key});
  final WorkKind kind;
  final Draft draft;

  static Future<void> open(BuildContext context, WorkKind kind, Draft draft) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => DraftForm(kind, draft)),
      );

  @override
  State<DraftForm> createState() => _DraftFormState();
}

class _DraftFormState extends State<DraftForm> {
  Draft get _d => widget.draft;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final isMission = widget.kind != WorkKind.map;
    return Scaffold(
      appBar: AppBar(
        title: Text(isMission ? l.missionSettings : l.mapSettings),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                TextBox(
                  label: l.nameLabel,
                  value: _d.name,
                  longest: Draft.maxName,
                  onChanged: (v) => _d.name = v.trim(),
                ),
                if (isMission) ...[
                  FormHeading(l.goalHeading),
                  _goal(l),
                  FormHeading(l.bonusHeading),
                  Text(l.bonusHint, style: text.bodySmall),
                  ..._bonuses(l),
                  FormHeading(l.timeHeading),
                  _time(l),
                  FormHeading(l.opponentHeading),
                  _opponent(l),
                  FormHeading(l.textsHeading),
                  TextBox(
                    label: l.textBefore,
                    value: _d.before,
                    longest: Draft.maxText,
                    lines: 4,
                    onChanged: (v) => _d.before = v.trim(),
                  ),
                  const SizedBox(height: 12),
                  TextBox(
                    label: l.textAfter,
                    value: _d.after,
                    longest: Draft.maxText,
                    lines: 3,
                    onChanged: (v) => _d.after = v.trim(),
                  ),
                  FormHeading(l.pictureHeading),
                  _picture(l),
                ],
                FormHeading(l.rules),
                RulesChoice(
                  _d.rules,
                  onChanged: (r) => setState(() {
                    // They bring along how the map is usually seen.
                    if (r.plain != _d.rules.plain) _d.sight = usualSight(r);
                    _d.rules = r;
                  }),
                ),
                if (_d.units.any((u) => !_d.rules.has(u.type)))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l.unitsWillGo,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (_d.rules.hasEconomy)
                  NumberRow(
                    label: l.supplyAtBegin,
                    value: _d.supply,
                    min: 0,
                    max: Draft.maxSupply,
                    onChanged: (v) => setState(() => _d.supply = v),
                  ),
                FormHeading(l.sight),
                SegmentedButton<Sight>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: Sight.fog, label: Text(l.sightFog)),
                    ButtonSegment(value: Sight.map, label: Text(l.sightMap)),
                    ButtonSegment(value: Sight.all, label: Text(l.sightAll)),
                  ],
                  selected: {_d.sight},
                  onSelectionChanged: (s) =>
                      setState(() => _d.sight = s.single),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ Goal

  Widget _goal(AppLocalizations l) {
    final goal = _d.goal;
    final cities = _d.cities.toList();
    Field pick(int? owner) =>
        cities
            .where((f) => owner == null || _d.ownerOf(f) == owner)
            .firstOrNull ??
        cities.firstOrNull ??
        (0, 0);
    final kinds = <Goal>[
      goal is Conquer ? goal : const Conquer([]),
      goal is Defend ? goal : Defend(pick(0)),
      goal is Ashore ? goal : Ashore(pick(1), 3),
      goal is Raze ? goal : Raze(pick(1)),
      goal is Sink ? goal : const Sink(),
      goal is Have ? goal : Have(_d.rules.buildable.first, 5),
      goal is Own ? goal : Own((cities.length / 2).ceil().clamp(1, 9999)),
    ];
    void put(Goal next) => setState(() => _d.goal = next);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          key: ValueKey(goal.runtimeType),
          initialValue: kinds.indexOf(goal),
          isExpanded: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: [
            for (final (i, kind) in kinds.indexed)
              DropdownMenuItem(value: i, child: Text(l.goalKindName(kind))),
          ],
          onChanged: (i) => put(kinds[i!]),
        ),
        const SizedBox(height: 8),
        ...switch (goal) {
          Conquer(cities: final chosen, :final secret) => [
            _cityChips(l, cities, chosen, (f, on) {
              put(
                Conquer([
                  for (final c in chosen)
                    if (c != f) c,
                  if (on) f,
                ], secret: secret),
              );
            }),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.goalSecret),
              subtitle: Text(l.goalSecretHint),
              value: secret,
              onChanged: (v) => put(Conquer(chosen, secret: v)),
            ),
          ],
          Defend(:final city) => [
            _cityChips(l, cities, [city], (f, _) => put(Defend(f)), owner: 0),
          ],
          Raze(:final city) => [
            _cityChips(l, cities, [city], (f, _) => put(Raze(f)), owner: 1),
          ],
          Ashore(:final city, :final count) => [
            _cityChips(l, cities, [city], (f, _) => put(Ashore(f, count))),
            NumberRow(
              label: l.unitName(UnitType.army),
              value: count,
              min: 1,
              max: 30,
              onChanged: (v) => put(Ashore(city, v)),
            ),
          ],
          Sink() => [Text(l.goalSinkHint)],
          Have(:final type, :final count) => [
            DropdownButtonFormField<UnitType>(
              key: ValueKey(_d.rules.id),
              initialValue: _d.rules.has(type) ? type : null,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final t in _d.rules.types)
                  if (!_d.rules[t].goods)
                    DropdownMenuItem(value: t, child: Text(l.unitName(t))),
              ],
              onChanged: (t) => put(Have(t!, count)),
            ),
            NumberRow(
              label: l.howMany,
              value: count,
              min: 1,
              max: 50,
              onChanged: (v) => put(Have(type, v)),
            ),
          ],
          Own(:final count) => [
            NumberRow(
              label: l.howManyCities(cities.length),
              value: count,
              min: 1,
              max: cities.length < count ? count : cities.length,
              onChanged: (v) => put(Own(v)),
            ),
          ],
        },
        const SizedBox(height: 8),
        Text(
          l.goalText(_d),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  /// Which cities it is about; [owner] leaves out those of others.
  Widget _cityChips(
    AppLocalizations l,
    List<Field> cities,
    List<Field> chosen,
    void Function(Field, bool) onChanged, {
    int? owner,
  }) {
    final shown = [
      for (final f in cities)
        if (owner == null || _d.ownerOf(f) == owner || chosen.contains(f)) f,
    ];
    if (shown.isEmpty) return Text(l.noCityYet);
    return Wrap(
      spacing: 8,
      children: [
        for (final f in shown)
          FilterChip(
            label: Text(_d.nameOf(f)),
            selected: chosen.contains(f),
            onSelected: (on) => onChanged(f, on),
          ),
      ],
    );
  }

  List<Widget> _bonuses(AppLocalizations l) {
    final bonuses = _d.bonuses;
    final cities = _d.cities.toList();
    final more = [
      if (!bonuses.any((b) => b is Within))
        Within(((_d.rounds ?? 60) * 0.7).round().clamp(1, Draft.maxRounds)),
      if (!bonuses.any((b) => b is Keep)) const Keep(),
      if (!bonuses.any((b) => b is Hunt)) const Hunt(),
      if (!bonuses.any((b) => b is Owns) && cities.isNotEmpty)
        Owns(cities.first),
    ];
    return [
      for (final (i, b) in bonuses.indexed)
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    const Icon(Icons.star, color: starColor),
                    Expanded(child: Text(l.bonusText(b, _d))),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l.delete,
                      onPressed: () => setState(() => bonuses.removeAt(i)),
                    ),
                  ],
                ),
                ...switch (b) {
                  Within(:final turns) => [
                    Slider(
                      value: turns.toDouble().clamp(1, 200),
                      min: 1,
                      max: 200,
                      divisions: 199,
                      label: '$turns',
                      onChanged: (v) =>
                          setState(() => bonuses[i] = Within(v.round())),
                    ),
                  ],
                  Keep() || Hunt() => [
                    Text(
                      l.tagHint(l.tagName(b is Keep ? Tag.keep : Tag.hunt)),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  Owns(:final first, :final second, :final third) => [
                    _cityChips(l, cities, [first, ?second, ?third], (f, on) {
                      final chosen = [
                        for (final c in [first, ?second, ?third])
                          if (c != f) c,
                        if (on) f,
                      ];
                      // At least one, at most three.
                      if (chosen.isEmpty) return;
                      setState(
                        () => bonuses[i] = Draft.ownsAll(
                          chosen.length > 3 ? chosen.sublist(1) : chosen,
                          first,
                        ),
                      );
                    }),
                  ],
                },
              ],
            ),
          ),
        ),
      if (bonuses.length < Draft.maxBonuses)
        Align(
          alignment: Alignment.centerLeft,
          child: MenuAnchor(
            menuChildren: [
              for (final b in more)
                MenuItemButton(
                  onPressed: () => setState(() => bonuses.add(b)),
                  child: Text(switch (b) {
                    Within() => l.bonusKindWithin,
                    Keep() => l.bonusKindKeep,
                    Hunt() => l.bonusKindHunt,
                    Owns() => l.bonusKindOwns,
                  }),
                ),
            ],
            builder: (_, menu, _) => TextButton.icon(
              onPressed: menu.open,
              icon: const Icon(Icons.add),
              label: Text(l.addBonus),
            ),
          ),
        ),
    ];
  }

  Widget _time(AppLocalizations l) {
    final rounds = _d.rounds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.timeLimit),
          subtitle: Text(rounds == null ? l.noTimeLimit : l.timeHint),
          value: rounds != null,
          onChanged: (on) => setState(() => _d.rounds = on ? 60 : null),
        ),
        if (rounds != null) ...[
          Text(l.missionLimit(rounds)),
          Slider(
            value: rounds.toDouble().clamp(5, 200),
            min: 5,
            max: 200,
            divisions: 195,
            label: '$rounds',
            onChanged: (v) => setState(() => _d.rounds = v.round()),
          ),
        ],
      ],
    );
  }

  Widget _opponent(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SegmentedButton<ComputerLevel>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: ComputerLevel.easy, label: Text(l.computerEasy)),
          ButtonSegment(
            value: ComputerLevel.normal,
            label: Text(l.computerNormal),
          ),
          ButtonSegment(value: ComputerLevel.hard, label: Text(l.computerHard)),
        ],
        selected: {_d.level},
        onSelectionChanged: (s) => setState(() => _d.level = s.single),
      ),
      const SizedBox(height: 4),
      Text(l.opponentHint, style: Theme.of(context).textTheme.bodySmall),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.opponentSleeps),
        subtitle: Text(l.opponentSleepsHint),
        value: _d.isAlone,
        onChanged: (v) => setState(() => _d.isAlone = v),
      ),
      const SizedBox(height: 8),
      Row(
        spacing: 12,
        children: [
          for (final (i, label, usual) in [
            (0, l.sideYou, 'Halmar'),
            (1, l.sideOpponent, 'Varn'),
          ])
            Expanded(
              child: TextBox(
                label: label,
                hint: usual,
                value: _d.sides[i],
                longest: Draft.maxSide,
                onChanged: (v) => _d.sides[i] = v.trim(),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _picture(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(aspectRatio: 2.2, child: PictureView(_d.shown)),
      ),
      if (_d.picture == null)
        Text(l.pictureSuggested, style: Theme.of(context).textTheme.bodySmall),
      OutlinedButton.icon(
        onPressed: () async {
          await PictureForm.open(context, _d);
          if (mounted) setState(() {});
        },
        icon: const Icon(Icons.palette_outlined),
        label: Text(l.pictureChange),
      ),
    ],
  );
}

/// A text field that keeps what is typed while the page around it changes.
class TextBox extends StatefulWidget {
  const TextBox({
    super.key,
    required this.label,
    required this.value,
    required this.longest,
    required this.onChanged,
    this.hint,
    this.lines = 1,
  });
  final String label;
  final String? hint;
  final String value;
  final int longest;
  final int lines;
  final ValueChanged<String> onChanged;

  @override
  State<TextBox> createState() => _TextBoxState();
}

class _TextBoxState extends State<TextBox> {
  late final _text = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    maxLength: widget.longest,
    minLines: widget.lines,
    maxLines: widget.lines == 1 ? 1 : 12,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      counterText: '',
      border: const OutlineInputBorder(),
      labelText: widget.label,
      hintText: widget.hint,
      alignLabelWithHint: true,
      floatingLabelBehavior: widget.hint == null
          ? null
          : FloatingLabelBehavior.always,
    ),
    onChanged: widget.onChanged,
  );
}

/// A number with buttons for less and more.
class NumberRow extends StatelessWidget {
  const NumberRow({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.signed = false,
  });
  final String label;
  final int value, min, max, step;

  /// Whether to show that it comes on top of something.
  final bool signed;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          icon: const Icon(Icons.remove),
          tooltip: '$label: ${l.less}',
          onPressed: value <= min
              ? null
              : () => onChanged((value - step).clamp(min, max)),
        ),
        SizedBox(
          width: 44,
          child: Text(
            signed && value > 0 ? '+$value' : '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: '$label: ${l.more}',
          onPressed: value >= max
              ? null
              : () => onChanged((value + step).clamp(min, max)),
        ),
      ],
    );
  }
}
