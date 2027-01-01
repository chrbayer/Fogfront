import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';

/// A map and everything else that a game begins with as a short code, for
/// playing the same one on another device.
///
/// The same version of the code always has to lead to the same map. Whenever
/// maps are made in another way, [_version] has to change.
abstract final class MapCode {
  static const _version = 1;

  /// The same with more options, and with all there are now.
  static const _wideVersion = 2, _widerVersion = 3;

  /// The options in the codes of the first version.
  static final _firstOptions = RuleOption.values.take(6).toList();

  /// Which options a version knows, in this order.
  static List<RuleOption>? _optionsOf(int version) => switch (version) {
    _version => _firstOptions,
    _wideVersion => RuleOption.values.take(9).toList(),
    _widerVersion => RuleOption.values.take(10).toList(),
    _ => null,
  };

  /// Five bits per character.
  static const _digits = codeAlphabet;
  static const _group = 4;

  static final _plain = RuleSet.all;

  static String write(GameConfig config) {
    // The oldest one that is enough, so that older apps understand it.
    final version = [_version, _wideVersion, _widerVersion].firstWhere(
      (v) => _optionsOf(v)!.toSet().containsAll(config.rules.options),
    );
    final bits = _Bits()
      ..add(version, 4)
      ..add(config.seed ~/ 0x10000, 15)
      ..add(config.seed % 0x10000, 16)
      ..add(config.players - 2, 2)
      ..add(config.width, 7)
      ..add(config.height, 7)
      ..add(config.landPercent, 6)
      ..add(_plain.indexOf(config.rules.plain), 2)
      ..add(config.sight.index, 2)
      ..add(config.skipIdle ? 1 : 0, 1);
    for (final o in _optionsOf(version)!) {
      bits.add(config.rules.options.contains(o) ? 1 : 0, 1);
    }
    bits.add(config.cities == null ? 0 : 1, 1);
    if (config.cities case final cities?) bits.add(cities, 8);
    final uneven = config.efficiencies.any((e) => !e.isNormal);
    bits.add(uneven ? 1 : 0, 1);
    if (uneven) {
      for (var i = 0; i < config.players; i++) {
        final e = config.efficiencies.elementAtOrNull(i) ?? const Efficiency();
        bits
          ..add(e.production, 7)
          ..add(e.combat, 7);
      }
    }
    final values = bits.fives();
    values.addAll(_check(values));
    final text = [for (final v in values) _digits[v]].join();
    return [
      for (var i = 0; i < text.length; i += _group)
        text.substring(i, i + _group < text.length ? i + _group : text.length),
    ].join('-');
  }

  /// Understands codes and links with one. Null for anything else.
  static GameConfig? read(String text) {
    var code = text.trim();
    if (RegExp(r'(?:^|[/#])map/([\w-]+)').firstMatch(code) case final found?) {
      code = found[1]!;
    }
    code = code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
    if (code.length < 14 || code.length > 40) return null;
    final values = [for (final c in code.split('')) _digits.indexOf(c)];
    if (values.contains(-1)) return null;
    final sum = values.sublist(values.length - 2);
    values.length -= 2;
    final expected = _check(values);
    if (sum[0] != expected[0] || sum[1] != expected[1]) return null;
    try {
      final bits = _Bits.of(values);
      final version = bits.take(4);
      final known = _optionsOf(version);
      if (known == null) return null;
      final seed = bits.take(15) * 0x10000 + bits.take(16);
      final players = bits.take(2) + 2;
      final width = bits.take(7), height = bits.take(7);
      final land = bits.take(6);
      final plain = _plain[bits.take(2)];
      final sight = Sight.values[bits.take(2)];
      final skipIdle = bits.take(1) == 1;
      final options = {
        for (final o in known)
          if (bits.take(1) == 1) o,
      };
      final cities = bits.take(1) == 1 ? bits.take(8) : null;
      final efficiencies = [
        if (bits.take(1) == 1)
          for (var i = 0; i < players; i++)
            Efficiency(production: bits.take(7), combat: bits.take(7)),
      ];
      if (width < 20 ||
          height < 20 ||
          land < 10 ||
          land > 60 ||
          efficiencies.any((e) => !e.isValid)) {
        return null;
      }
      return GameConfig(
        seed: seed,
        players: players,
        width: width,
        height: height,
        landPercent: land,
        cities: cities,
        rules: plain.withOptions(options),
        sight: sight,
        skipIdle: skipIdle,
        efficiencies: efficiencies,
      );
    } on Object {
      // From a newer version, or made up.
      return null;
    }
  }

  /// For browsers and the scanner of the app.
  static String link(Uri server, GameConfig config) =>
      '$server#/map/${write(config)}';

  /// Finds typing errors, including two characters that were swapped.
  static List<int> _check(List<int> values) {
    var sum = 7;
    for (final v in values) {
      sum = (sum * 33 + v + 1) % 1021;
    }
    return [sum ~/ 32, sum % 32];
  }
}

/// A row of bits, the highest of every number first.
class _Bits {
  _Bits() : _bits = [];
  _Bits.of(List<int> fives)
    : _bits = [
        for (final v in fives)
          for (var i = 4; i >= 0; i--) v >> i & 1,
      ];

  final List<int> _bits;
  int _at = 0;

  void add(int value, int count) {
    assert(value >= 0 && value < 1 << count, '$value in $count bits');
    for (var i = count - 1; i >= 0; i--) {
      _bits.add(value >> i & 1);
    }
  }

  int take(int count) {
    var value = 0;
    for (var i = 0; i < count; i++) {
      value = value * 2 + _bits[_at++];
    }
    return value;
  }

  List<int> fives() => [
    for (var i = 0; i < _bits.length; i += 5)
      [for (var j = i; j < i + 5; j++) j < _bits.length ? _bits[j] : 0]
          .fold(0, (v, bit) => v * 2 + bit),
  ];
}
