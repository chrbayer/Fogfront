import 'dart:math';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/game_session.dart';
import '../map/glyphs.dart';
import 'dialogs.dart';
import 'efficiency_form.dart';
import 'manual_screen.dart';
import 'map_form.dart';
import 'opponent.dart';
import 'rules_form.dart';

/// Returns null if no map fits the configuration.
GameState? _create(GameConfig config) {
  try {
    return newGame(config);
  } on ArgumentError {
    return null;
  }
}

class NewGameScreen extends StatefulWidget {
  const NewGameScreen({super.key});

  @override
  State<NewGameScreen> createState() => _NewGameScreenState();
}

class _NewGameScreenState extends State<NewGameScreen> {
  final _names = [
    for (var i = 0; i < GameState.maxPlayers; i++) TextEditingController(),
  ];

  final List<Opponent> _opponents = [
    Opponent.human,
    for (var i = 1; i < GameState.maxPlayers; i++) Opponent.normal,
  ];
  final List<Efficiency> _efficiencies = List.filled(
    GameState.maxPlayers,
    const Efficiency(),
  );
  int _players = 2;
  MapOptions _map = const MapOptions();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _names) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _start() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final state = await compute(
      _create,
      GameConfig(
        seed: Random().nextInt(0x7FFFFFFF),
        players: _players,
        width: _map.size.width,
        height: _map.size.height,
        landPercent: _map.land,
        skipIdle: _map.skipIdle,
        sight: _map.sight,
        rules: _map.rules,
        efficiencies: _efficiencies.take(_players).toList(),
      ),
    );
    if (!mounted) return;
    if (state == null) {
      setState(() => _busy = false);
      return showMessage(context, l.mapFailed);
    }
    Navigator.pop(
      context,
      LocalSession.start(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        names: [for (var i = 0; i < _players; i++) _name(l, i)],
        computers: [for (final o in _opponents.take(_players)) o.level],
        state: state,
      ),
    );
  }

  String _name(AppLocalizations l, int player) {
    final name = _names[player].text.trim();
    return name.isEmpty ? _defaultName(l, player) : name;
  }

  String _defaultName(AppLocalizations l, int player) =>
      _opponents[player] == Opponent.human
      ? l.playerN(player + 1)
      : l.computerN(player + 1);

  Widget _player(AppLocalizations l, int i) => Row(
    children: [
      Expanded(
        flex: 4,
        child: TextField(
          controller: _names[i],
          // The efficiencies further down show the name.
          onChanged: (_) => setState(() {}),
          maxLength: 20,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            counterText: '',
            border: const OutlineInputBorder(),
            hintText: _defaultName(l, i),
            prefixIcon: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: PlayerFlag(i),
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 3,
        child: DropdownButtonFormField<Opponent>(
          // Changing the efficiency may change the level.
          key: ValueKey(('kind', i, _opponents[i])),
          initialValue: _opponents[i],
          isExpanded: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: [
            for (final o in Opponent.values)
              DropdownMenuItem(
                value: o,
                child: Text(o.label(l), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (next) => setState(() {
            _efficiencies[i] = _opponents[i].efficiencyFor(
              next!,
              _efficiencies[i],
            );
            _opponents[i] = next;
          }),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasHuman = _opponents.take(_players).contains(Opponent.human);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.newGame),
        actions: [ManualButton(rules: _map.rules)],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                FormHeading(l.rules),
                RulesChoice(
                  _map.rules,
                  onChanged: (r) =>
                      setState(() => _map = _map.copyWith(rules: r)),
                ),
                FormHeading(l.players),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 2, label: Text('2')),
                    ButtonSegment(value: 3, label: Text('3')),
                    ButtonSegment(value: 4, label: Text('4')),
                  ],
                  selected: {_players},
                  onSelectionChanged: (s) => setState(() => _players = s.first),
                ),
                for (var i = 0; i < _players; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _player(l, i),
                  ),
                if (!hasHuman)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      l.needsHuman,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                VeryHardHint(_opponents.take(_players)),
                EfficiencyForm(
                  names: [for (var i = 0; i < _players; i++) _name(l, i)],
                  values: _efficiencies,
                  onChanged: (i, value) => setState(() {
                    _efficiencies[i] = value;
                    _opponents[i] = _opponents[i].withEfficiency(value);
                  }),
                ),
                MapForm(
                  options: _map,
                  onChanged: (map) => setState(() => _map = map),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy || !hasHuman ? null : _start,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : Text(l.startGame),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
