import 'package:empire_core/empire_core.dart' hide Frame;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../online/scanner.dart';
import '../session/map_code.dart';

/// Shows the code of a map, for playing it on another device as well.
Future<void> shareMap(BuildContext context, GameConfig config) =>
    showDialog<void>(
      context: context,
      builder: (context) {
        final l = AppLocalizations.of(context);
        final code = MapCode.write(config);
        final link = MapCode.link(Frame.of(context).usualServer, config);
        Widget copy(IconData icon, String label, String text) =>
            OutlinedButton.icon(
              icon: Icon(icon),
              label: Text(label),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: text));
                if (context.mounted) showMessage(context, l.copied);
              },
            );
        return AlertDialog(
          scrollable: true,
          title: Text(l.shareMap),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              QrView(link),
              SelectableText(
                code,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(l.shareMapHint),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  copy(Icons.copy, l.copyCode, code),
                  copy(Icons.link, l.copyLink, link),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.close),
            ),
          ],
        );
      },
    );

/// Asks for the code of a map. Null if there is none.
Future<GameConfig?> askForMap(BuildContext context) => showDialog<GameConfig>(
  context: context,
  builder: (_) => const _MapDialog(),
);

class _MapDialog extends StatefulWidget {
  const _MapDialog();

  @override
  State<_MapDialog> createState() => _MapDialogState();
}

class _MapDialogState extends State<_MapDialog> {
  final _text = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _take(String text) {
    final config = MapCode.read(text);
    if (config != null) return Navigator.pop(context, config);
    setState(() => _wrong = true);
  }

  Future<void> _scan() async {
    final text = await scanText(
      context,
      prompt: AppLocalizations.of(context).scanPrompt,
    );
    if (text == null || !mounted) return;
    _text.text = text;
    _take(text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l.enterMap),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(l.enterMapHint),
          TextField(
            controller: _text,
            autofocus: true,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: _take,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: l.codeOrLink,
              errorText: _wrong ? l.mapCodeInvalid : null,
              errorMaxLines: 3,
            ),
          ),
          if (canScan) ScanButton(onPressed: _scan),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: () => _take(_text.text), child: Text(l.useMap)),
      ],
    );
  }
}
