import 'package:empire_protocol/client.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../screens/manual_screen.dart';
import 'link_screen.dart';
import 'online_game_screen.dart';
import 'online_store.dart';
import 'scanner.dart';

/// Joins a game by code or link. Also accepts links to a seat.
class JoinScreen extends StatefulWidget {
  const JoinScreen({
    super.key,
    required this.store,
    this.link,
    this.atOnce = false,
  });

  final OnlineStore store;
  final GameLink? link;

  /// Joins without another tap if the player has given a name before.
  final bool atOnce;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  late final _server = TextEditingController(
    text: '${widget.link?.server ?? ''}',
  );
  late final _code = TextEditingController(text: widget.link?.code);
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  bool _nameMissing = false;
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
    if (widget.atOnce && _name.text.isNotEmpty) await _join();
  }

  Future<void> _scan() async {
    final link = await scanLink(context);
    if (link == null || !mounted) return;
    if (link.ticket != null) {
      await Navigator.pushReplacement(
        context,
        linkRoute('$link', widget.store)!,
      );
      return;
    }
    if (link.server case final server?) _server.text = '$server';
    _code.text = link.code!;
    if (_name.text.trim().isNotEmpty) await _join();
  }

  @override
  void dispose() {
    _server.dispose();
    _code.dispose();
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final l = AppLocalizations.of(context);
    final link = GameLink.parse(_code.text);
    if (link == null) return showMessage(context, l.codeInvalid);
    final server = link.server ?? serverAddress(_server.text);
    if (server == null) return showMessage(context, l.serverInvalid);
    if (link.ticket case final ticket?) {
      return _open(OnlineTicket(server, ticket));
    }
    final name = _name.text.trim();
    setState(() => _nameMissing = name.isEmpty);
    if (_nameMissing) return askFor(_nameFocus);
    setState(() => _busy = true);
    await widget.store.remember(server, name);
    if (!mounted) return;
    final ticket = await request(
      context,
      server,
      (ServerApi api) => api.join(link.code!, name),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ticket != null) await _open(OnlineTicket(server, ticket));
  }

  Future<void> _open(OnlineTicket ticket) async {
    await widget.store.add(ticket);
    if (!mounted) return;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => OnlineGameScreen(ticket: ticket, store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OnlineForm(
      actions: const [ManualButton()],
      title: l.joinOnline,
      action: l.join,
      busy: _busy,
      onSubmit: _join,
      children: [
        if (widget.link case final link?) OpenInApp(link),
        if (canScan) ScanButton(onPressed: _busy ? null : _scan),
        ServerField(_server),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: TextField(
            controller: _code,
            autocorrect: false,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: l.codeOrLink,
            ),
          ),
        ),
        NameField(_name, focusNode: _nameFocus, isMissing: _nameMissing),
      ],
    );
  }
}
