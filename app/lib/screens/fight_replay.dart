import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../passages.dart';
import '../theme.dart';

/// Attacks of others on [player], in order.
List<GameEvent> attacksOn(int player, List<GameEvent> events) => [
  for (final e in events)
    if (switch (e) {
      Combat(:final attackerOwner, :final defenderOwner) =>
        defenderOwner == player && attackerOwner != player,
      CityAttacked(:final attackerOwner, :final previousOwner) =>
        previousOwner == player && attackerOwner != player,
      Shelled(:final targetOwner) => targetOwner == player,
      // Nobody can overlook that.
      NuclearStrike(:final owner) => owner != player,
      _ => false,
    })
      e,
];

/// Shows fights one after another until all were seen or the player has
/// enough of it.
class FightReplay extends ChangeNotifier {
  /// Until the map has moved to the place, and until the next fight.
  static const _before = Duration(milliseconds: 450);
  static const _after = Duration(milliseconds: 1500);
  static const _pause = Duration(milliseconds: 250);

  List<GameEvent> _fights = const [];
  int _index = 0;
  Timer? _timer;
  Completer<void>? _waiting;

  List<List<Passage>> _scenes = const [];

  /// Whether foreign units are shown moving. The fights come afterwards.
  bool get isMarching => _scenes.isNotEmpty;
  bool get isRunning => _fights.isNotEmpty || isMarching;
  GameEvent? get current => _fights.isEmpty ? null : _fights[_index];
  int get number => _index + 1;
  int get count => isMarching ? _scenes.length : _fights.length;

  /// Shows how foreign units moved. [aim] shows the place and tells whether
  /// the map has to go there first, [go] lets them move and tells how long it
  /// takes.
  Future<void> march(
    List<List<Passage>> scenes, {
    required bool Function(List<Passage>) aim,
    required Duration Function(List<Passage>) go,
  }) async {
    stop();
    if (scenes.isEmpty) return;
    _scenes = scenes;
    for (_index = 0; _index < scenes.length; _index++) {
      notifyListeners();
      await _wait(aim(scenes[_index]) ? _before : _pause);
      if (!identical(_scenes, scenes)) return;
      await _wait(go(scenes[_index]) + _pause);
      if (!identical(_scenes, scenes)) return;
    }
    stop();
  }

  /// [aim] shows the place, [strike] what happened there.
  Future<void> play(
    List<GameEvent> fights, {
    required void Function(GameEvent) aim,
    required void Function(GameEvent) strike,
  }) async {
    stop();
    if (fights.isEmpty) return;
    _fights = fights;
    for (_index = 0; identical(_fights, fights); _index++) {
      aim(fights[_index]);
      notifyListeners();
      await _wait(_before);
      if (!identical(_fights, fights)) return;
      strike(fights[_index]);
      await _wait(_after);
      if (!identical(_fights, fights)) return;
      if (_index == fights.length - 1) return stop();
    }
  }

  Future<void> _wait(Duration time) {
    final waiting = _waiting = Completer<void>();
    _timer = Timer(time, waiting.complete);
    return waiting.future;
  }

  void stop() {
    if (!isRunning) return;
    _fights = const [];
    _scenes = const [];
    _timer?.cancel();
    if (!(_waiting?.isCompleted ?? true)) _waiting!.complete();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Lies above the whole screen meanwhile: a tap anywhere ends the replay.
class ReplayOverlay extends StatelessWidget {
  const ReplayOverlay(this.replay, {super.key, required this.describe});
  final FightReplay replay;
  final String Function(GameEvent) describe;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: replay,
    builder: (context, _) {
      final fight = replay.current;
      if (fight == null && !replay.isMarching) return const SizedBox();
      final l = AppLocalizations.of(context);
      final text = Theme.of(context).textTheme;
      return Semantics(
        button: true,
        label: fight == null ? l.marchSkip : l.replaySkip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: replay.stop,
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                // Below the title bar.
                padding: const EdgeInsets.fromLTRB(8, 56, 8, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Material(
                    elevation: 6,
                    borderRadius: BorderRadius.circular(12),
                    color: navy,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (fight == null)
                            Text(
                              l.enemyMovesTitle,
                              style: text.bodyMedium?.copyWith(color: paper),
                            )
                          else
                            Row(
                              children: [
                                _sides(fight),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    describe(fight),
                                    style: text.bodyMedium?.copyWith(
                                      color: paper,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 8),
                          Text(
                            '${replay.number}/${replay.count} · '
                            '${fight == null ? l.marchSkip : l.replaySkip}',
                            style: text.labelMedium?.copyWith(color: brass),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _sides(GameEvent fight) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (fight
          case Combat(attacker: final type, attackerOwner: final owner) ||
              Shelled(shooter: final type, shooterOwner: final owner) ||
              CityAttacked(attacker: final type, attackerOwner: final owner))
        UnitBadge(type, colorOf(owner), size: 32, player: owner),
      if (fight case NuclearStrike(:final owner))
        UnitBadge(UnitType.shortNuke, colorOf(owner), size: 32, player: owner),
      const Icon(Icons.chevron_right, color: paper),
      switch (fight) {
        Combat(:final defender, :final defenderOwner) => UnitBadge(
          defender,
          colorOf(defenderOwner),
          size: 32,
          player: defenderOwner,
        ),
        Shelled(:final target?, :final targetOwner?) => UnitBadge(
          target,
          colorOf(targetOwner),
          size: 32,
          player: targetOwner,
        ),
        NuclearStrike(hadCity: false) => const Icon(
          Icons.warning_amber,
          color: paper,
          size: 32,
        ),
        _ => const Icon(Icons.location_city, color: paper, size: 32),
      },
    ],
  );
}
