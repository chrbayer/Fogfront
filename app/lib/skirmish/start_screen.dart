import 'package:empire_skirmish/empire_skirmish.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../session/save_store.dart';
import 'battle_screen.dart';
import 'game.dart';

/// Where a skirmish is set up, or goes on.
class SkirmishStart extends StatefulWidget {
  const SkirmishStart(this.store, {super.key});
  final SaveStore store;

  static Future<void> open(BuildContext context, SaveStore store) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => SkirmishStart(store)),
      );

  @override
  State<SkirmishStart> createState() => _SkirmishStartState();
}

class _SkirmishStartState extends State<SkirmishStart> {
  BattleSize _size = BattleSize.small;
  SkirmishFoe _foe = SkirmishFoe.easy;
  bool _fog = true;
  SkirmishGame? _saved;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _saved?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final text = await widget.store.skirmish();
    if (!mounted) return;
    setState(() {
      _saved?.dispose();
      _saved = text == null ? null : SkirmishGame.fromText(text, widget.store);
    });
  }

  Future<void> _play(SkirmishGame game) async {
    _saved = null;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => BattleScreen(game)),
    );
    if (mounted) await _load();
  }

  Future<void> _start() async {
    final l = AppLocalizations.of(context);
    if (_saved != null &&
        !await confirm(
          context,
          title: l.skirmishStart,
          text: l.skirmishReplace,
          action: l.skirmishStart,
        )) {
      return;
    }
    _saved?.dispose();
    await _play(
      SkirmishGame(
        newBattle(
          DateTime.now().millisecondsSinceEpoch,
          size: _size,
          fog: _fog,
        ),
        _foe,
        widget.store,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget choice<T extends Object>(
      String title,
      Map<T, String> names,
      T value,
      ValueChanged<T> onChanged,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: text.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<T>(
          showSelectedIcon: false,
          segments: [
            for (final MapEntry(:key, :value) in names.entries)
              ButtonSegment(value: key, label: Text(value)),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
        const SizedBox(height: 20),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.skirmish),
        actions: [
          IconButton(
            tooltip: l.skirmishRules,
            onPressed: () => showSkirmishRules(context),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l.skirmishAbout),
                const SizedBox(height: 20),
                if (_saved case final saved?) ...[
                  FilledButton.icon(
                    onPressed: () => _play(saved),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l.skirmishContinue(saved.battle.turn)),
                  ),
                  const SizedBox(height: 24),
                ],
                choice(
                  l.skirmishFoe,
                  {
                    SkirmishFoe.easy: l.computerEasy,
                    SkirmishFoe.hard: l.computerNormal,
                    SkirmishFoe.human: l.human,
                  },
                  _foe,
                  (v) => setState(() => _foe = v),
                ),
                choice(
                  l.skirmishSize,
                  {
                    BattleSize.small: l.skirmishSmall,
                    BattleSize.medium: l.skirmishMedium,
                  },
                  _size,
                  (v) => setState(() => _size = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.skirmishFog),
                  subtitle: Text(l.skirmishFogHint),
                  value: _fog,
                  onChanged: (v) => setState(() => _fog = v),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _start,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: Text(l.skirmishStart),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => showSkirmishRules(context),
                  child: Text(l.skirmishRules),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
