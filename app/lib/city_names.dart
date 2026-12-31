import 'package:empire_core/empire_core.dart';

/// Invented, so that they sound like places in any language.
const _first = [
  'Ald', 'Alm', 'Arn', 'Ash', 'Bal', 'Ber', 'Bor', 'Bran', 'Bren', 'Brom', //
  'Cald', 'Car', 'Cor', 'Crom', 'Dal', 'Dar', 'Dorn', 'Dun', 'Eber', 'Eid',
  'Elm', 'Er', 'Esk', 'Fal', 'Far', 'Fen', 'Fin', 'Fjor', 'Gal', 'Gar',
  'Glen', 'Gold', 'Gran', 'Grim', 'Hal', 'Har', 'Hel', 'Hoch', 'Holm', 'Horn',
  'Ild', 'Ing', 'Iver', 'Jar', 'Kal', 'Kar', 'Kern', 'Kir', 'Kol', 'Kron',
  'Lan', 'Lar', 'Lin', 'Lor', 'Lun', 'Mal', 'Mar', 'Mel', 'Mer', 'Mor',
  'Nar', 'Neu', 'Nor', 'Oder', 'Old', 'Orm', 'Osk', 'Pel', 'Per', 'Quel',
  'Ram', 'Rav', 'Rin', 'Rod', 'Ros', 'Run', 'Sal', 'San', 'Sel', 'Sil',
  'Sol', 'Sten', 'Sund', 'Tal', 'Tar', 'Tor', 'Tun', 'Ul', 'Ur', 'Val',
  'Var', 'Vel', 'Ver', 'Vin', 'Wal', 'War', 'Wer', 'Wil', 'Wol', 'Yor', //
];
const _last = [
  'au', 'bach', 'beck', 'berg', 'born', 'bridge', 'brück', 'burg', //
  'by', 'dale', 'dam', 'dorf', 'eck', 'feld', 'fels', 'ford',
  'furt', 'gard', 'gate', 'grund', 'hafen', 'ham', 'haven', 'heim',
  'hoek', 'hof', 'holt', 'kap', 'land', 'mark', 'minster', 'mond',
  'mont', 'mouth', 'mund', 'port', 'rock', 'see', 'stad', 'stein',
  'strand', 'thal', 'ton', 'vik', 'wald', 'wick', 'wig', 'worth', //
];

/// What cities are called on the map on screen, by field. Null if nobody has
/// given them names.
Map<int, String>? placeNames;

/// How the city at [pos] is called. Everybody who sees it knows the same name,
/// without the game having to tell: every field of a map has its own.
String cityName(int pos) {
  if (placeNames?[pos] case final name?) return name;
  return inventedName(pos);
}

String inventedName(int pos) {
  final all = _first.length * _last.length;
  // Without a common factor no two fields share a name, and neighbours differ.
  final n = (pos * 2971 + 1234) % all;
  return _first[n % _first.length] + _last[n ~/ _first.length];
}

/// The known city closest to [pos], unless there is none around.
int? cityNear(PlayerView view, int pos) {
  if (view.knownCities.containsKey(pos)) return pos;
  int? best;
  var far = 9;
  for (final city in view.knownCities.keys) {
    final d = view.grid.distance(pos, city);
    if (d < far) (best, far) = (city, d);
  }
  return best;
}
