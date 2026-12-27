import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../screens/manual_screen.dart';

/// The frame of both online forms: a title, fields and one button.
class OnlineForm extends StatelessWidget {
  const OnlineForm({
    super.key,
    required this.title,
    required this.action,
    required this.busy,
    required this.onSubmit,
    required this.children,
    this.rules,
  });

  final String title;
  final String action;
  final bool busy;
  final VoidCallback onSubmit;
  final List<Widget> children;

  /// Which the manual is opened with, if they are known.
  final RuleSet? rules;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [ManualButton(rules: rules)],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          // All fields stay alive, so a missing one can be scrolled to.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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

/// Leads to a field that still has to be filled in.
void askFor(FocusNode field) {
  field.requestFocus();
  if (field.context case final context?) {
    Scrollable.ensureVisible(
      context,
      alignment: 0.3,
      duration: const Duration(milliseconds: 250),
    );
  }
}

class NameField extends StatelessWidget {
  const NameField(
    this.controller, {
    super.key,
    required this.focusNode,
    required this.isMissing,
  });
  final TextEditingController controller;
  final FocusNode focusNode;

  /// Whether to ask for it.
  final bool isMissing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      maxLength: 20,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        counterText: '',
        border: const OutlineInputBorder(),
        labelText: AppLocalizations.of(context).yourName,
        errorText: isMissing ? AppLocalizations.of(context).nameMissing : null,
      ),
    ),
  );
}
