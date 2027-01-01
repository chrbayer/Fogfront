import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/client.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../screens/draft_view.dart';
import '../screens/efficiency_form.dart';
import '../screens/manual_screen.dart';
import '../screens/map_form.dart';
import '../screens/opponent.dart';
import '../screens/rules_form.dart';
import '../session/workshop.dart';
import '../texts.dart';
import '../map/glyphs.dart';
import 'online_game_screen.dart';
import 'online_store.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({
    super.key,
    required this.store,
    this.visible = false,
    this.own,
  });
  final OnlineStore store;

  /// A map made by the player to begin with.
  final Draft? own;

  /// Whether to begin with a game that everybody can see.
  final bool visible;

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  static const _limits = [null, 5 * 60, 3600, 24 * 3600, 3 * 86400, 7 * 86400];

  final _server = TextEditingController();
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  bool _nameMissing = false;
  final _password = TextEditingController();
  final List<Opponent> _others = List.filled(3, Opponent.human);
  final List<Efficiency> _efficiencies = List.filled(
    GameState.maxPlayers,
    const Efficiency(),
  );
  int _rolledPlayers = 2;
  int get _players => _played?.players ?? _rolledPlayers;
  int? _limit = 24 * 3600;
  MapOptions _map = const MapOptions();
  bool _askPassword = false;

  /// Whether to play on a map of one's own, and on which one. Null if there
  /// is none.
  late bool _isDrawn = widget.own != null;
  late Draft? _own = widget.own;

  /// All that can be played on.
  List<Draft> _drawn = const [];

  Draft? get _played => _isDrawn ? _own : null;
  RuleSet get _rules => _played?.rules ?? _map.rules;

  /// Whether the game is in the list of open games.
  late bool _visible = widget.visible;

  /// Seats in it that are kept for friends all the same.
  final Set<int> _invited = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  Future<void> _fill() async {
    final server = await widget.store.lastServer();
    final name = await widget.store.lastName();
    if (!mounted) return;
    if (_server.text.isEmpty) _server.text = server;
    if (_name.text.isEmpty) _name.text = name;
    final works = await widget.store.saves.workshop.list();
    if (!mounted) return;
    setState(() {
      _drawn = [
        for (final w in works)
          if (w.kind == WorkKind.map && w.draft.problems(WorkKind.map).isEmpty)
            w.draft,
      ];
      // The one that was asked for, as it is in the list.
      _own =
          _drawn.where((d) => d.id == _own?.id).firstOrNull ??
          _own ??
          _drawn.firstOrNull;
    });
  }

  @override
  void dispose() {
    _server.dispose();
    _name.dispose();
    _nameFocus.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final server = serverAddress(_server.text);
    if (server == null) return showMessage(context, l.serverInvalid);
    final name = _name.text.trim();
    setState(() => _nameMissing = name.isEmpty);
    if (_nameMissing) return askFor(_nameFocus);
    if (_isDrawn && _own == null) return showMessage(context, l.noOwnMaps);
    final map = _played?.toStart();
    if (map != null && map.isTooFull) {
      return showMessage(
        context,
        l.mapTooFull(StartMap.maxCities, StartMap.maxUnits),
      );
    }
    setState(() => _busy = true);
    await widget.store.remember(server, name);
    if (!mounted) return;
    final ticket = await request(context, server, (ServerApi api) async {
      // Ask before the attempt, as wrong passwords are counted.
      if (!_askPassword && await api.needsPassword()) {
        if (mounted) setState(() => _askPassword = true);
        return null;
      }
      final others = [for (var i = 0; i < _players - 1; i++) _seatOf(i)];
      if (map != null) {
        return api.create(
          GameRequest.on(
            map,
            name: name,
            others: others,
            skipIdle: _map.skipIdle,
            limitSeconds: _limit,
            efficiencies: _efficiencies.take(_players).toList(),
            password: _password.text,
          ),
        );
      }
      return api.create(
        GameRequest(
          name: name,
          others: others,
          width: _map.size.width,
          height: _map.size.height,
          landPercent: _map.land,
          skipIdle: _map.skipIdle,
          sight: _map.sight,
          rules: _map.rules,
          limitSeconds: _limit,
          efficiencies: _efficiencies.take(_players).toList(),
          password: _password.text,
        ),
      );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ticket == null) return;
    final entry = OnlineTicket(server, ticket, names: [name]);
    await widget.store.add(entry);
    if (!mounted) return;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => OnlineGameScreen(ticket: entry, store: widget.store),
      ),
    );
  }

  /// Whether anybody may join on the seat of [_others] number [i].
  bool _isForAll(int i) =>
      _visible && _others[i] == Opponent.human && !_invited.contains(i);

  SeatKind _seatOf(int i) => _isForAll(i) ? SeatKind.forAll : _others[i].seat;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final others = [for (var i = 0; i < _players - 1; i++) i];
    return OnlineForm(
      title: l.createOnline,
      action: l.createGame,
      busy: _busy,
      onSubmit: _create,
      actions: [ManualButton(rules: _rules)],
      children: [
        ServerField(_server),
        if (_askPassword)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextField(
              controller: _password,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: l.serverPassword,
              ),
            ),
          ),
        NameField(_name, focusNode: _nameFocus, isMissing: _nameMissing),
        FormHeading(l.mapHeading),
        SegmentedButton<bool>(
          key: const ValueKey('drawn'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(l.mapRolled)),
            ButtonSegment(value: true, label: Text(l.mapOwn)),
          ],
          selected: {_isDrawn},
          onSelectionChanged: (s) => setState(() => _isDrawn = s.first),
        ),
        if (_isDrawn) ..._ownMap(l, small),
        if (!_isDrawn) ...[
          FormHeading(l.rules),
          RulesChoice(
            _map.rules,
            onChanged: (r) => setState(() => _map = _map.copyWith(rules: r)),
          ),
        ],
        FormHeading(l.players),
        if (_played == null)
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 2, label: Text('2')),
              ButtonSegment(value: 3, label: Text('3')),
              ButtonSegment(value: 4, label: Text('4')),
            ],
            selected: {_players},
            onSelectionChanged: (s) => setState(() => _rolledPlayers = s.first),
          ),
        for (final i in others) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: DropdownButtonFormField<Opponent>(
              // Changing the efficiency may change the level.
              key: ValueKey(('seat', i, _others[i])),
              initialValue: _others[i],
              isExpanded: true,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                prefixIcon: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: PlayerFlag(i + 1),
                ),
              ),
              items: [
                for (final o in Opponent.values)
                  DropdownMenuItem(
                    value: o,
                    child: Text(
                      o == Opponent.human
                          ? l.seatOpen
                          : '${l.computerN(i + 2)} · ${o.label(l)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (next) => setState(() {
                _efficiencies[i + 1] = _others[i].efficiencyFor(
                  next!,
                  _efficiencies[i + 1],
                );
                _others[i] = next;
              }),
            ),
          ),
          if (_visible && _others[i] == Opponent.human)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<bool>(
                key: ValueKey(('forAll', i)),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: true, label: Text(l.seatForAll)),
                  ButtonSegment(value: false, label: Text(l.seatInvited)),
                ],
                selected: {_isForAll(i)},
                onSelectionChanged: (s) => setState(
                  () => s.first ? _invited.remove(i) : _invited.add(i),
                ),
              ),
            ),
        ],
        if (others.any((i) => _others[i] == Opponent.human)) ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.visibleToAll),
            subtitle: Text(l.visibleToAllHint),
            value: _visible,
            onChanged: (on) => setState(() => _visible = on),
          ),
          if (_visible && !others.any(_isForAll))
            Text(l.visibleNeedsSeat, style: small),
        ],
        VeryHardHint(_others.take(_players - 1)),
        EfficiencyForm(
          names: [
            _name.text.trim().isEmpty ? l.seatYou : _name.text.trim(),
            for (var i = 1; i < _players; i++)
              _others[i - 1] == Opponent.human
                  ? l.playerN(i + 1)
                  : l.computerN(i + 1),
          ],
          values: _efficiencies,
          onChanged: (i, value) => setState(() {
            _efficiencies[i] = value;
            if (i > 0) _others[i - 1] = _others[i - 1].withEfficiency(value);
          }),
        ),
        FormHeading(l.timeForTurn),
        DropdownButtonFormField<int?>(
          key: const ValueKey('limit'),
          initialValue: _limit,
          isExpanded: true,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            helperText: l.limitHint,
            helperMaxLines: 6,
          ),
          items: [
            for (final s in _limits)
              DropdownMenuItem(value: s, child: Text(l.limit(s))),
          ],
          onChanged: (s) => setState(() => _limit = s),
        ),
        if (_limit == null && others.any(_isForAll))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.visibleNeedsLimit, style: small),
          ),
        if (_isDrawn)
          SkipIdleSwitch(
            _map.skipIdle,
            onChanged: (on) =>
                setState(() => _map = _map.copyWith(skipIdle: on)),
          )
        else
          MapForm(
            options: _map,
            onChanged: (map) => setState(() => _map = map),
          ),
      ],
    );
  }

  List<Widget> _ownMap(AppLocalizations l, TextStyle? small) {
    final own = _own;
    if (own == null) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(l.noOwnMaps),
        ),
      ];
    }
    return [
      if (_drawn.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: DropdownButtonFormField<Draft>(
            key: ValueKey(('own', _drawn.length)),
            initialValue: _drawn.contains(own) ? own : null,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              for (final d in _drawn)
                DropdownMenuItem(
                  value: d,
                  child: Text(
                    d.name.isEmpty ? l.unnamed : d.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (d) => setState(() => _own = d),
          ),
        ),
      OwnMapCard(own),
      const SizedBox(height: 8),
      Text(l.ownMapOnline, style: small),
      if (_visible) ...[
        const SizedBox(height: 4),
        Text(l.ownMapVisible, style: small),
      ],
    ];
  }
}
