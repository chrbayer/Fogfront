import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../session/game_session.dart';
import '../session/map_code.dart';
import '../session/new_session.dart';
import '../session/workshop.dart';
import 'draft_view.dart';
import '../map/glyphs.dart';
import '../settings.dart';
import 'efficiency_form.dart';
import 'manual_screen.dart';
import 'map_form.dart';
import 'map_share.dart';
import 'opponent.dart';
import 'rules_form.dart';
import '../texts.dart';
import '../online/link_screen.dart';

class NewGameScreen extends StatefulWidget {
  const NewGameScreen({super.key, this.map, this.own, this.onStart});

  /// A map from somebody else to begin with.
  final GameConfig? map;

  /// A map made by a player, instead of a rolled one.
  final Draft? own;

  /// What to do with the new game; without it, the page returns the game.
  final void Function(LocalSession session)? onStart;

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

  /// The map that was agreed on with others. Everything it includes can no
  /// longer be chosen.
  GameConfig? _shared;

  @override
  void initState() {
    super.initState();
    if (widget.map == null && widget.own == null) _recall();
    if (widget.map case final map?) _use(map);
    if (widget.own case final own?) {
      _players = own.players;
      _map = _map.copyWith(rules: own.rules);
    }
  }

  /// Most want the same again, perhaps with one change.
  void _recall() {
    final text = settings.lastGame;
    if (text == null || text.isEmpty) return;
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      final map = MapOptions.fromJson(j['map'] as Map<String, dynamic>);
      final seats = [
        for (final s in (j['seats'] as List).cast<Map<String, dynamic>>())
          (
            name: s['name'] as String,
            who: Opponent.values.byName(s['who'] as String),
            efficiency: Efficiency.fromJson(
              s['efficiency'] as Map<String, dynamic>,
            ),
          ),
      ];
      final players = j['players'] as int;
      if (players < 2 ||
          players > GameState.maxPlayers ||
          seats.length != GameState.maxPlayers ||
          seats.any((s) => !s.efficiency.isValid)) {
        return;
      }
      _map = map;
      _players = players;
      for (final (i, s) in seats.indexed) {
        _names[i].text = s.name;
        _opponents[i] = s.who;
        _efficiencies[i] = s.efficiency;
      }
    } on Object catch (e) {
      // From another version: then it begins as the first time.
      debugPrint('Last game not readable: $e');
    }
  }

  void _keep() => settings.lastGame = jsonEncode({
    'map': _map.toJson(),
    'players': _players,
    'seats': [
      for (var i = 0; i < GameState.maxPlayers; i++)
        {
          'name': _names[i].text.trim(),
          'who': _opponents[i].name,
          'efficiency': _efficiencies[i].toJson(),
        },
    ],
  });

  void _use(GameConfig map) {
    _shared = map;
    _players = map.players;
    _map = _map.copyWith(rules: map.rules);
    for (var i = 0; i < GameState.maxPlayers; i++) {
      final e = map.efficiencies.elementAtOrNull(i) ?? const Efficiency();
      _efficiencies[i] = e;
      _opponents[i] = _opponents[i].withEfficiency(e);
    }
  }

  void _drop() => setState(() {
    _shared = null;
    _efficiencies.fillRange(0, _efficiencies.length, const Efficiency());
    for (final (i, o) in _opponents.indexed) {
      _opponents[i] = o.withEfficiency(const Efficiency());
    }
  });

  Future<void> _enterMap() async {
    final map = await askForMap(context);
    if (map != null && mounted) setState(() => _use(map));
  }

  Future<void> _rollMap() async {
    setState(() => _busy = true);
    final map = await rollMap(_config);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (map != null) _use(map);
    });
    if (map == null) {
      return showMessage(context, AppLocalizations.of(context).mapFailed);
    }
    await shareMap(context, map);
  }

  /// What the form says, without a map.
  GameConfig get _config => GameConfig(
    seed: 0,
    players: _players,
    width: _map.size.width,
    height: _map.size.height,
    landPercent: _map.land,
    skipIdle: _map.skipIdle,
    sight: _map.sight,
    rules: _map.rules,
    efficiencies: _efficiencies.take(_players).toList(),
  );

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
    final names = [for (var i = 0; i < _players; i++) _name(l, i)];
    final computers = [for (final o in _opponents.take(_players)) o.level];
    final session = switch (widget.own) {
      // Later changes shall not reach into the game.
      final own? => startOwnMap(
        own.copy(),
        names: names,
        computers: computers,
        efficiencies: _efficiencies.take(_players).toList(),
      ),
      null => await startGame(
        _shared ?? _config,
        sameMap: _shared != null,
        names: names,
        computers: computers,
      ),
    };
    if (!mounted) return session?.dispose();
    if (session == null) {
      setState(() => _busy = false);
      return showMessage(context, l.mapFailed);
    }
    // The map of somebody else says nothing about the next game.
    if (_shared == null && widget.own == null) _keep();
    if (widget.onStart case final start?) {
      setState(() => _busy = false);
      return start(session);
    }
    Navigator.pop(context, session);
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
              // On a map from others, the efficiency is fixed.
              if (_shared == null || o.withEfficiency(_efficiencies[i]) == o)
                DropdownMenuItem(
                  value: o,
                  child: Text(o.label(l), overflow: TextOverflow.ellipsis),
                ),
          ],
          onChanged: (next) => setState(() {
            if (_shared == null) {
              _efficiencies[i] = _opponents[i].efficiencyFor(
                next!,
                _efficiencies[i],
              );
            }
            _opponents[i] = next!;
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
                if (widget.map case final map?)
                  OpenInApp.map(MapCode.write(map)),
                if (widget.own case final own?)
                  OwnMapCard(own)
                else if (_shared case final map?)
                  _SharedMap(
                    map,
                    onShare: () => shareMap(context, map),
                    onDrop: _busy ? null : _drop,
                  )
                else ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _busy ? null : _enterMap,
                      icon: const Icon(Icons.qr_code),
                      label: Text(l.enterMap),
                    ),
                  ),
                  FormHeading(l.rules),
                  RulesChoice(
                    _map.rules,
                    onChanged: (r) =>
                        setState(() => _map = _map.copyWith(rules: r)),
                  ),
                ],
                FormHeading(l.players),
                if (_shared == null && widget.own == null)
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 2, label: Text('2')),
                      ButtonSegment(value: 3, label: Text('3')),
                      ButtonSegment(value: 4, label: Text('4')),
                    ],
                    selected: {_players},
                    onSelectionChanged: (s) =>
                        setState(() => _players = s.first),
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
                if (_shared == null)
                  EfficiencyForm(
                    names: [for (var i = 0; i < _players; i++) _name(l, i)],
                    values: _efficiencies,
                    onChanged: (i, value) => setState(() {
                      _efficiencies[i] = value;
                      _opponents[i] = _opponents[i].withEfficiency(value);
                    }),
                  ),
                if (_shared == null && widget.own == null) ...[
                  MapForm(
                    options: _map,
                    onChanged: (map) => setState(() => _map = map),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _rollMap,
                    icon: const Icon(Icons.ios_share),
                    label: Text(l.shareNewMap),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.shareNewMapHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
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

/// What a map from somebody else brings along.
class _SharedMap extends StatelessWidget {
  const _SharedMap(this.map, {required this.onShare, required this.onDrop});

  final GameConfig map;
  final VoidCallback onShare;
  final VoidCallback? onDrop;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              l.sharedMap(MapCode.write(map)),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l.rulesTitle(map.rules)),
            Text(
              '${l.playersN(map.players)} · '
              '${l.openMap(map.width, map.height, map.landPercent)}',
            ),
            Text('${l.sight}: ${l.sightName(map.sight)}'),
            for (final (i, e) in map.efficiencies.indexed)
              if (!e.isNormal)
                Text(
                  '${l.playerN(i + 1)}: '
                  '${l.efficiencyOf(e.production, e.combat)}',
                ),
            Text(l.sharedMapHint, style: Theme.of(context).textTheme.bodySmall),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: onShare,
                  icon: const Icon(Icons.ios_share),
                  label: Text(l.shareMap),
                ),
                TextButton.icon(
                  onPressed: onDrop,
                  icon: const Icon(Icons.close),
                  label: Text(l.dropMap),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
