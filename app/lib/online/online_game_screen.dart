import 'dart:async';

import 'package:empire_protocol/empire_protocol.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../screens/game_screen.dart';
import '../screens/manual_screen.dart';
import '../texts.dart';
import 'lobby.dart';
import 'online_session.dart';
import 'online_store.dart';

/// An online game from the waiting room to the end.
class OnlineGameScreen extends StatefulWidget {
  const OnlineGameScreen({
    super.key,
    required this.ticket,
    required this.store,
  });

  final OnlineTicket ticket;
  final OnlineStore store;

  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends State<OnlineGameScreen> {
  late final _session = OnlineSession(
    openConnection(widget.ticket.server, widget.ticket.ticket),
  )..addListener(_changed);
  late final AppLifecycleListener _lifecycle;
  String _names = '';

  @override
  void initState() {
    super.initState();
    _names = widget.ticket.names.join('\n');
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _session.check();
        _tellSeen();
      },
    );
    // Created here, not when first shown.
    _session;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _session.dispose();
    super.dispose();
  }

  /// While the app is in the background, nobody sees anything.
  void _tellSeen() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (_session.hasInfo &&
        _session.info.isMyTurn &&
        (state == null || state == AppLifecycleState.resumed)) {
      widget.store.alerts?.seen(_session.ticket, _session.info.turn);
    }
  }

  void _changed() {
    _tellSeen();
    if (_session.hasInfo) {
      final names = [
        for (final s in _session.info.seats)
          if (!s.kind.isFree) s.name,
      ];
      if (names.join('\n') != _names) {
        _names = names.join('\n');
        unawaited(widget.store.rename(_session.ticket, names));
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final error = _session.error;
    if (error != null) return _Problem(_session, error);
    if (_session.hasStarted) {
      return GameScreen(session: _session, saves: widget.store.saves);
    }
    if (_session.hasInfo) {
      return Lobby(session: _session, store: widget.store);
    }
    return _Connecting(online: _session.online);
  }
}

class _Connecting extends StatelessWidget {
  const _Connecting({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(actions: const [ManualButton()]),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).connecting),
        ],
      ),
    ),
  );
}

class _Problem extends StatelessWidget {
  const _Problem(this.session, this.error);
  final OnlineSession session;
  final ServerError error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [ManualButton()]),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.serverError(error), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: session.retry,
                child: Text(
                  error == ServerError.replaced ? l.reconnect : l.retry,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
