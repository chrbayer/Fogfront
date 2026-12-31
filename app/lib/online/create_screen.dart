import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/client.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../screens/dialogs.dart';
import '../screens/efficiency_form.dart';
import '../screens/map_form.dart';
import '../screens/opponent.dart';
import '../screens/rules_form.dart';
import '../texts.dart';
import '../map/glyphs.dart';
import 'form.dart';
import 'online_game_screen.dart';
import 'online_store.dart';
import 'request.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key, required this.store, this.visible = false});
  final OnlineStore store;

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
  int _players = 2;
  int? _limit = 24 * 3600;
  MapOptions _map = const MapOptions();
  bool _askPassword = false;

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
    setState(() => _busy = true);
    await widget.store.remember(server, name);
    if (!mounted) return;
    final ticket = await request(context, server, (api) async {
      // Ask before the attempt, as wrong passwords are counted.
      if (!_askPassword && await api.needsPassword()) {
        if (mounted) setState(() => _askPassword = true);
        return null;
      }
      return api.create(
        GameRequest(
          name: name,
          others: [for (var i = 0; i < _players - 1; i++) _seatOf(i)],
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
      rules: _map.rules,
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
        FormHeading(l.rules),
        RulesChoice(
          _map.rules,
          onChanged: (r) => setState(() => _map = _map.copyWith(rules: r)),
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
        MapForm(options: _map, onChanged: (map) => setState(() => _map = map)),
      ],
    );
  }
}
