import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// The frame of both online forms: a title, fields and one button.
class OnlineForm extends StatelessWidget {
  const OnlineForm({
    super.key,
    required this.title,
    required this.action,
    required this.busy,
    required this.onSubmit,
    required this.children,
  });

  final String title;
  final String action;
  final bool busy;
  final VoidCallback onSubmit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              ...children,
              const SizedBox(height: 24),
              FilledButton(
                onPressed: busy ? null : onSubmit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                child: busy
                    ? const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : Text(action),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ServerField extends StatelessWidget {
  const ServerField(this.controller, {super.key});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.url,
        autocorrect: false,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: l.server,
          hintText: l.serverHint,
        ),
      ),
    );
  }
}

class NameField extends StatelessWidget {
  const NameField(this.controller, {super.key});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextField(
      controller: controller,
      maxLength: 20,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        counterText: '',
        border: const OutlineInputBorder(),
        labelText: AppLocalizations.of(context).yourName,
      ),
    ),
  );
}
