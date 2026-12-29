import 'event.dart';
import 'ruleset.dart';

/// How often something went well or badly.
typedef Score = ({int won, int lost});

/// The fights of one kind of own units, by who began them.
typedef Fights = ({Score attack, Score defense});

/// What one player achieved in fights. Never changes; [after] makes a new one.
///
/// Counts only what the player was told about, so it gives nothing away.
class FightRecord {
  const FightRecord({
    this.since = 1,
    this.units = const {},
    this.fire = _none,
    this.captured = 0,
    this.bombed = 0,
    this.failed = 0,
    this.cityLost = 0,
    this.held = 0,
  });

  factory FightRecord.fromJson(Map<String, dynamic> j) {
    final [captured, bombed, failed, lost, held] = (j['cities'] as List)
        .cast<int>();
    final [hits, victims] = (j['fire'] as List).cast<int>();
    return FightRecord(
      since: j['since'] as int,
      units: {
        for (final [String type, ...counts]
            in (j['units'] as List).cast<List<dynamic>>())
          UnitType.values.byName(type): _fightsOf(counts.cast<int>()),
      },
      fire: (won: hits, lost: victims),
      captured: captured,
      bombed: bombed,
      failed: failed,
      cityLost: lost,
      held: held,
    );
  }

  static Fights _fightsOf(List<int> counts) {
    final [won, lost, repelled, beaten] = counts;
    return (
      attack: (won: won, lost: lost),
      defense: (won: repelled, lost: beaten),
    );
  }

  static const Score _none = (won: 0, lost: 0);

  /// The turn from which on everything is counted.
  final int since;

  /// Fights between units, by the type of the own one.
  final Map<UnitType, Fights> units;

  /// Units destroyed from a distance: those of others and own ones.
  final Score fire;

  /// Attacks on cities: captured, hit by bombs or shells, and those in which
  /// the attacker was lost.
  final int captured;
  final int bombed;
  final int failed;

  /// Own cities that were captured, and attackers they fought off.
  final int cityLost;
  final int held;

  Score get attack => _sum((f) => f.attack);
  Score get defense => _sum((f) => f.defense);
  Score get total => _add(attack, defense);

  static Score totalOf(Fights f) => _add(f.attack, f.defense);

  Score _sum(Score Function(Fights) of) =>
      units.values.fold(_none, (sum, f) => _add(sum, of(f)));

  static Score _add(Score a, Score b) =>
      (won: a.won + b.won, lost: a.lost + b.lost);

  static Score _count(Score s, bool won) =>
      _add(s, won ? (won: 1, lost: 0) : (won: 0, lost: 1));

  /// The record after [player], whose it is, was told about [event].
  FightRecord after(GameEvent event, int player) {
    switch (event) {
      case Combat(:final attackerOwner, :final defenderOwner):
        final attacks = attackerOwner == player;
        if (!attacks && defenderOwner != player) return this;
        final type = attacks ? event.attacker : event.defender;
        final won = event.attackerWon == attacks;
        final old = units[type] ?? (attack: _none, defense: _none);
        return _with(
          units: {
            ...units,
            type: attacks
                ? (attack: _count(old.attack, won), defense: old.defense)
                : (attack: old.attack, defense: _count(old.defense, won)),
          },
        );
      case Shelled(:final shooterOwner, :final targetOwner)
          when event.destroyed:
        if (shooterOwner != player && targetOwner != player) return this;
        return _with(fire: _count(fire, shooterOwner == player));
      case CityAttacked(:final attackerOwner, :final previousOwner):
        if (attackerOwner == player) {
          return switch (event.result) {
            CityAttackResult.captured => _with(captured: captured + 1),
            CityAttackResult.repelled => _with(failed: failed + 1),
            CityAttackResult.unitDestroyed ||
            CityAttackResult.productionReset => _with(bombed: bombed + 1),
            CityAttackResult.missed => this,
          };
        }
        if (previousOwner != player) return this;
        return switch (event.result) {
          CityAttackResult.captured => _with(cityLost: cityLost + 1),
          CityAttackResult.repelled => _with(held: held + 1),
          _ => this,
        };
      default:
        return this;
    }
  }

  FightRecord _with({
    Map<UnitType, Fights>? units,
    Score? fire,
    int? captured,
    int? bombed,
    int? failed,
    int? cityLost,
    int? held,
  }) => FightRecord(
    since: since,
    units: units ?? this.units,
    fire: fire ?? this.fire,
    captured: captured ?? this.captured,
    bombed: bombed ?? this.bombed,
    failed: failed ?? this.failed,
    cityLost: cityLost ?? this.cityLost,
    held: held ?? this.held,
  );

  Map<String, dynamic> toJson() => {
    'since': since,
    'units': [
      for (final MapEntry(key: type, value: f) in units.entries)
        [type.name, f.attack.won, f.attack.lost, f.defense.won, f.defense.lost],
    ],
    'fire': [fire.won, fire.lost],
    'cities': [captured, bombed, failed, cityLost, held],
  };
}
