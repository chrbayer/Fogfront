import 'dart:math';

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
                ? l.playerN(i + 1)
                : _names[i].text.trim(),
        ],
        state: state,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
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
                    child: TextField(
                      controller: _names[i],
                      maxLength: 20,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        counterText: '',
                        border: const OutlineInputBorder(),
                        hintText: l.playerN(i + 1),
                        prefixIcon: Icon(Icons.flag, color: playerColors[i]),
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
                  onPressed: _busy ? null : _start,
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
