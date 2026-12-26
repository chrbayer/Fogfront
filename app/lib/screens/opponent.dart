import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Who may play on a seat.
enum Opponent {
  /// A person: on this device, or whoever joins online.
  human(null, SeatKind.open),
  easy(ComputerLevel.easy, SeatKind.easy),
  normal(ComputerLevel.normal, SeatKind.normal),
  hard(ComputerLevel.hard, SeatKind.hard),

  /// Plays like [hard], but builds faster. No secret: the form shows it as
  /// the efficiency of that player.
  veryHard(ComputerLevel.hard, SeatKind.hard);

  const Opponent(this.level, this.seat);

  /// Null for a human.
  final ComputerLevel? level;
  final SeatKind seat;

  static const veryHardProduction = 60;

  /// What [efficiency] becomes when [next] takes the seat of this one.
  Efficiency efficiencyFor(Opponent next, Efficiency efficiency) {
    final int production;
    if (next == veryHard) {
      production = veryHardProduction;
    } else if (this == veryHard) {
      production = Efficiency.normal;
    } else {
      return efficiency;
    }
    return Efficiency(production: production, combat: efficiency.combat);
  }

  /// Who it is once the player has changed the efficiency by hand.
  Opponent withEfficiency(Efficiency efficiency) =>
      this == veryHard && efficiency.production != veryHardProduction
      ? hard
      : this;

  String label(AppLocalizations l) => switch (this) {
    human => l.human,
    easy => l.computerEasy,
    normal => l.computerNormal,
    hard => l.computerHard,
    veryHard => l.computerVeryHard,
  };
}

/// How well the computer on a seat plays. A human who is out of the game
/// counts as a normal one.
ComputerLevel levelOf(SeatKind kind) =>
    Opponent.values
        .where((o) => o.level != null && o.seat == kind)
        .firstOrNull
        ?.level ??
    ComputerLevel.normal;

/// Explains the advantage of [Opponent.veryHard] where one is chosen.
class VeryHardHint extends StatelessWidget {
  const VeryHardHint(this.opponents, {super.key});
  final Iterable<Opponent> opponents;

  @override
  Widget build(BuildContext context) => opponents.contains(Opponent.veryHard)
      ? Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(AppLocalizations.of(context).computerVeryHardHint),
        )
      : const SizedBox();
}
