import 'dart:async';

import 'package:empire_protocol/client.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../screens/dialogs.dart';
import '../texts.dart';
import 'online_game_screen.dart';
import 'online_screen.dart';
import 'online_store.dart';
import 'turn_alerts.dart';

/// The start page from the online games that wait for the player down to the
/// other online games, with [menu] in between.
class OnlineGames extends StatefulWidget {
  const OnlineGames({
    super.key,
    required this.store,
    this.menu = const [],
    this.onReturn,
  });
  final OnlineStore store;
  final List<Widget> menu;

  /// Called when the player comes back from one of the pages behind this.
  final VoidCallback? onReturn;

  @override
  State<OnlineGames> createState() => _OnlineGamesState();
}

class _OnlineGamesState extends State<OnlineGames> {
  List<OnlineTicket> _tickets = const [];

  /// Null for games the server no longer knows.
  final Map<String, GameInfo?> _infos = {};
  final Set<Uri> _unreachable = {};
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _refresh();
        // The settings of Android may have changed.
        widget.store.alerts?.refresh();
      },
      onHide: () => _timer?.cancel(),
    );
    widget.store.addListener(_refresh);
    _refresh();
  }

  bool _wasCurrent = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pages above replace each other, so waiting for the first is not enough.
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (isCurrent && !_wasCurrent) {
      widget.onReturn?.call();
      _refresh();
    }
    _wasCurrent = isCurrent;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    widget.store.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    _timer?.cancel();
    final tickets = await widget.store.tickets();
    if (!mounted) return;
    setState(() => _tickets = tickets);
    await Future.wait([
      for (final server in {for (final t in tickets) t.server})
        _ask(server, [
          for (final t in tickets)
            if (t.server == server) t.ticket,
        ]),
    ]);
    if (!mounted || tickets.isEmpty) return;
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 30), () {
      // Not needed while a game covers the start page.
      if (ModalRoute.of(context)?.isCurrent ?? true) _refresh();
    });
  }

  Future<void> _ask(Uri server, List<String> tickets) async {
    final api = openApi(server);
    try {
      final infos = await api.status(tickets);
      if (!mounted) return;
      setState(() {
        _unreachable.remove(server);
        for (final (i, t) in tickets.indexed) {
          _infos[t] = infos[i];
        }
      });
    } on Object {
      if (mounted) setState(() => _unreachable.add(server));
    } finally {
      api.close();
    }
  }

  Future<void> _show(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Future<void> _remove(OnlineTicket ticket) async {
    final l = AppLocalizations.of(context);
    final gone =
        _infos.containsKey(ticket.ticket) &&
        (_infos[ticket.ticket]?.status ?? GameStatus.finished) ==
            GameStatus.finished;
    if (!gone) {
      final sure = await confirm(
        context,
        title: l.removeGame,
        text: l.removeGameQuestion,
        action: l.remove,
      );
      if (!sure) return;
    }
    await widget.store.remove(ticket.ticket);
  }

  String _status(AppLocalizations l, OnlineTicket ticket) {
    if (_unreachable.contains(ticket.server)) return l.unreachable;
    if (!_infos.containsKey(ticket.ticket)) return l.connecting;
    final info = _infos[ticket.ticket];
    return switch (info?.status) {
      null => l.statusGone,
      GameStatus.lobby => l.statusLobby,
      GameStatus.finished => l.finished,
      GameStatus.running => [
        if (info!.seats[info.seat].away)
          l.computerForYou
        else if (info.isMyTurn)
          l.statusYourTurn
        else
          l.statusTurnOf(info.names[info.currentPlayer]),
        l.turnN(info.turn),
        if (info.remainingSeconds case final s?)
          l.timeLeft(Duration(seconds: s)),
      ].join(' · '),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final waiting = [
      for (final t in _tickets)
        if (_infos[t.ticket]?.isMyTurn ?? false) t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Whoever keeps others waiting sees it first.
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in waiting) _card(l, t),
              if (waiting.isNotEmpty) const SizedBox(height: 12),
            ],
          ),
        ),
        ...widget.menu,
        OutlinedButton.icon(
          onPressed: () => _show(OnlineScreen(store: widget.store)),
          icon: const Icon(Icons.public),
          label: Text(l.playOnline),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
        if (_tickets.isNotEmpty) ...[
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: Text(l.online, style: theme.textTheme.titleMedium),
              ),
              IconButton(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                tooltip: l.refresh,
              ),
            ],
          ),
        ],
        if (widget.store.alerts case final alerts? when _tickets.isNotEmpty)
          _AlertSwitch(alerts),
        for (final t in _tickets)
          if (!waiting.contains(t)) _card(l, t),
      ],
    );
  }

  Widget _card(AppLocalizations l, OnlineTicket t) {
    final info = _infos[t.ticket];
    final mine = info?.isMyTurn ?? false;
    return Card(
      key: ValueKey(t.ticket),
      color: mine ? Theme.of(context).colorScheme.primaryContainer : null,
      child: ListTile(
        leading: mine ? const Icon(Icons.play_arrow) : null,
        title: Text(
          [
            for (final s in info?.seats ?? const <SeatInfo>[])
              s.kind.isFree ? l.seatOpen : s.name,
            if (info == null) ...t.names,
          ].join(', '),
        ),
        subtitle: Text(_status(l, t)),
        onTap: () => _show(OnlineGameScreen(ticket: t, store: widget.store)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: l.removeGame,
          onPressed: () => _remove(t),
        ),
      ),
    );
  }
}

class _AlertSwitch extends StatelessWidget {
  const _AlertSwitch(this.alerts);
  final TurnAlerts alerts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: alerts,
      builder: (_, _) => SwitchListTile(
        title: Text(l.alerts),
        subtitle: Text(
          [
            l.alertsWhat,
            if (alerts.enabled)
              !alerts.permitted
                  ? l.alertsBlocked
                  : alerts.service == null
                  ? l.alertsPolling
                  : l.alertsPush(alerts.service!),
          ].join(' '),
        ),
        value: alerts.active,
        onChanged: (on) => on ? alerts.enable() : alerts.disable(),
      ),
    );
  }
}
