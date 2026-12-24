import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/game_session.dart';
import '../theme.dart';
import 'dialogs.dart';

enum _MapSize {
  small(30, 24),
  medium(60, 40),
  large(80, 60);

  const _MapSize(this.width, this.height);
  final int width;
  final int height;
}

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

  /// Null for a human.
  final List<ComputerLevel?> _computers = [
    null,
    for (var i = 1; i < GameState.maxPlayers; i++) ComputerLevel.normal,
  ];
  int _players = 2;
  _MapSize _size = _MapSize.medium;
  int _land = 35;
  bool _skipIdle = true;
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
        width: _size.width,
        height: _size.height,
        landPercent: _land,
        skipIdle: _skipIdle,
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
        names: [
          for (var i = 0; i < _players; i++)
            _names[i].text.trim().isEmpty
                ? _defaultName(l, i)
                : _names[i].text.trim(),
        ],
        computers: _computers.take(_players).toList(),
        state: state,
      ),
    );
  }

  String _defaultName(AppLocalizations l, int player) =>
      _computers[player] == null
      ? l.playerN(player + 1)
      : l.computerN(player + 1);

  Widget _player(AppLocalizations l, int i) => Row(
    children: [
      Expanded(
        flex: 3,
        child: TextField(
          controller: _names[i],
          maxLength: 20,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            counterText: '',
            border: const OutlineInputBorder(),
            hintText: _defaultName(l, i),
            prefixIcon: Icon(Icons.flag, color: playerColors[i]),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 2,
        child: DropdownButtonFormField<ComputerLevel?>(
          key: ValueKey('kind$i'),
          initialValue: _computers[i],
          isExpanded: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: [
            for (final (level, text) in [
              (null, l.human),
              (ComputerLevel.easy, l.computerEasy),
              (ComputerLevel.normal, l.computerNormal),
            ])
              DropdownMenuItem(
                value: level,
                child: Text(text, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (level) => setState(() => _computers[i] = level),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasHuman = _computers.take(_players).contains(null);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.newGame)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                heading(l.players),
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
                heading(l.mapSize),
                SegmentedButton<_MapSize>(
                  segments: [
                    ButtonSegment(
                      value: _MapSize.small,
                      label: Text(l.sizeSmall),
                    ),
                    ButtonSegment(
                      value: _MapSize.medium,
                      label: Text(l.sizeMedium),
                    ),
                    ButtonSegment(
                      value: _MapSize.large,
                      label: Text(l.sizeLarge),
                    ),
                  ],
                  selected: {_size},
                  onSelectionChanged: (s) => setState(() => _size = s.first),
                ),
                heading(l.landShare),
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 25, label: Text(l.landLow)),
                    ButtonSegment(value: 35, label: Text(l.landMedium)),
                    ButtonSegment(value: 50, label: Text(l.landHigh)),
                  ],
                  selected: {_land},
                  onSelectionChanged: (s) => setState(() => _land = s.first),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.skipIdle),
                  subtitle: Text(l.skipIdleHint),
                  value: _skipIdle,
                  onChanged: (v) => setState(() => _skipIdle = v),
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
