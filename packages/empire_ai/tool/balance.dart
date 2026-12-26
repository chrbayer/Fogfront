// Prints who beats whom and what that costs, from the rules alone.
// dart run tool/balance.dart [advanced]
import 'dart:io';

import 'package:empire_core/empire_core.dart';

late final RuleSet _r;

String _cell(Object? v) => '${v ?? '-'}'.padLeft(8);

void _table(String title, Object? Function(UnitType a, UnitType d) value) {
  stdout.writeln('\n$title (rows attack)');
  stdout.writeln(
    ' ' * 11 +
        [
          for (final d in _r.types)
            _cell(d.name.padRight(7).substring(0, 7).trim()),
        ].join(),
  );
  for (final a in _r.types) {
    stdout.writeln(
      a.name.padRight(11) +
          [for (final d in _r.types) _cell(value(a, d))].join(),
    );
  }
}

void main(List<String> args) {
  _r = args.contains('advanced') ? RuleSet.advanced : RuleSet.standard;
  double? win(UnitType a, UnitType d) =>
      _r.canAttack(a, d) ? winChance(_r, a, _r[a].hp, d) : null;
  int cost(UnitType t) => _r.buildTime(t, repeat: true);
  _table('Chance to win in percent', (a, d) {
    final p = win(a, d);
    return p == null ? null : (p * 100).round();
  });
  // Above 100 the attacker comes out ahead.
  _table('Cost destroyed for every 100 lost', (a, d) {
    final p = win(a, d);
    if (p == null) return null;
    if (p > 0.9999) return 'inf';
    return (100 * p * cost(d) / ((1 - p) * cost(a))).round();
  });
  stdout.writeln(
    '\nIn series: cost, hit points and moves for 100 turns of work',
  );
  for (final t in _r.types) {
    final s = _r[t];
    String per(num v) => (100 * v / cost(t)).toStringAsFixed(1).padLeft(7);
    stdout.writeln(
      '${t.name.padRight(11)} cost ${'${cost(t)}'.padLeft(3)}  hp ${per(s.hp)}'
      '  hp x damage ${per(s.hp * s.damage)}  speed ${s.speed}',
    );
  }
}
