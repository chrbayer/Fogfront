import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:empire_core/empire_core.dart';
import 'package:empire_skirmish/empire_skirmish.dart' show TroopType;
import 'package:material_ui/material_ui.dart';

import '../settings.dart';
import '../theme.dart';

/// A drawing on a 24 x 24 grid: the shape itself and lines that are cut into
/// it. Drawn in code, so it is sharp at every size and free of foreign art.
class _Glyph {
  _Glyph(String body, String lines) : body = _path(body), lines = _path(lines);
  final Path body;
  final Path lines;
}

/// Reads the commands M, L, H, V, Q, C and Z with absolute positions.
Path _path(String text) {
  final path = Path();
  var x = 0.0, y = 0.0;
  for (final m in RegExp('([MLHVQCZ])([^MLHVQCZ]*)').allMatches(text)) {
    final n = [
      for (final s in m[2]!.trim().split(RegExp(r'[\s,]+')))
        if (s.isNotEmpty) double.parse(s),
    ];
    switch (m[1]) {
      case 'M':
        path.moveTo(x = n[0], y = n[1]);
      case 'L':
        for (var i = 0; i < n.length; i += 2) {
          path.lineTo(x = n[i], y = n[i + 1]);
        }
      case 'H':
        path.lineTo(x = n[0], y);
      case 'V':
        path.lineTo(x, y = n[0]);
      case 'Q':
        path.quadraticBezierTo(n[0], n[1], x = n[2], y = n[3]);
      case 'C':
        path.cubicTo(n[0], n[1], n[2], n[3], x = n[4], y = n[5]);
      case 'Z':
        path.close();
    }
  }
  return path;
}

final Map<UnitType, _Glyph> _glyphs = {
  // Steel helmet with a chin strap.
  UnitType.army: _Glyph(
    'M4.2 13.6 C4.2 7.6 7.6 4.6 12 4.6 C16.4 4.6 19.8 7.6 19.8 13.6 '
        'L22 15.4 Q22.4 16.6 21 16.6 H3 Q1.6 16.6 2 15.4 Z '
        'M6.6 17.6 H8.2 Q8.8 20 12 20 Q15.2 20 15.8 17.6 H17.4 '
        'Q16.8 21.6 12 21.6 Q7.2 21.6 6.6 17.6 Z',
    'M4.4 12.9 Q12 11.1 19.6 12.9 L19.8 14.1 Q12 12.3 4.2 14.1 Z '
        'M12 6.2 L12.7 7.8 L14.4 7.9 L13.1 9 L13.5 10.7 L12 9.8 '
        'L10.5 10.7 L10.9 9 L9.6 7.9 L11.3 7.8 Z',
  ),
  // Propeller aircraft from above.
  UnitType.fighter: _Glyph(
    'M8.4 1.8 H15.6 V2.6 H12.9 L13.6 4.4 V8 L21.6 9.2 Q23.4 9.8 23 11.6 '
        'Q22.8 12.6 21.4 12.6 L13.6 13.2 L13 18.6 L16.2 19.6 '
        'Q17 20.2 16.6 21.4 L12.6 21.2 L12 22.6 L11.4 21.2 L7.4 21.4 '
        'Q7 20.2 7.8 19.6 L11 18.6 L10.4 13.2 L2.6 12.6 Q1.2 12.6 1 11.6 '
        'Q0.6 9.8 2.4 9.2 L10.4 8 V4.4 L11.1 2.6 H8.4 Z',
    'M11.2 8.6 Q12 7.2 12.8 8.6 V11.6 H11.2 Z '
        'M4.4 9.9 H6 V11.7 H4.4 Z M18 9.9 H19.6 V11.7 H18 Z',
  ),
  UnitType.destroyer: _Glyph(
    'M1.4 13.6 H16 L22.9 12.4 Q21.8 16.8 19.8 18 H4 Q2 17 1.4 13.6 Z '
        'M9.4 13.8 V10.6 H10.6 V8.4 H13.4 V10.6 H14.8 V13.8 Z '
        'M11.6 8.6 V3.6 H12.3 V8.6 Z M10.4 3.2 H13.5 V4 H10.4 Z '
        'M5.8 13.8 L6.2 9.8 H8.2 L8.6 13.8 Z '
        'M15.8 13.6 V11.6 H17.6 L21.2 10.2 L21.5 10.9 L18.2 12.4 V13.6 Z '
        'M2.4 13.8 V12.2 H5 V13.8 Z',
    'M3 15.2 L21.4 14.6 L21.1 15.4 L3.3 16 Z M10.9 9 H13.1 V9.7 H10.9 Z '
        'M6.1 10.6 H8.3 V11.3 H6.1 Z',
  ),
  UnitType.submarine: _Glyph(
    'M1.6 11.4 L3.6 13.4 Q5 12.2 8 12 L8.8 8.4 Q9 7.4 10 7.4 H13.4 '
        'Q14.4 7.4 14.6 8.4 L15.2 12 Q21 12.2 22.8 15 Q21 18.2 15 18.2 H7.4 '
        'Q4.6 18.2 3.6 16.8 L1.6 18.6 Z '
        'M11 7.6 V3.8 H13.6 V4.7 H11.9 V7.6 Z',
    'M5.4 14.9 H20.6 V15.6 H5.4 Z M10.4 9 H13 V9.8 H10.4 Z '
        'M17.4 13.2 H18.4 V14 H17.4 Z M15.4 13.2 H16.4 V14 H15.4 Z',
  ),
  // Freighter with cranes.
  UnitType.transport: _Glyph(
    'M1.6 13.4 H18.4 L22.6 11.8 Q22.2 16.8 20 18.6 H3.8 Q1.8 17 1.6 13.4 Z '
        'M3 13.6 V7.8 H4.2 V6 H7.2 V7.8 H8 V13.6 Z '
        'M9.2 13.6 V10 H12.8 V13.6 Z M13.6 13.6 V10 H17.2 V13.6 Z '
        'M12.8 10.2 V4 H13.6 V10.2 Z M9.4 7.8 L12.9 4.2 L13.4 4.8 L9.9 8.4 Z '
        'M17 7.8 L13.5 4.2 L13 4.8 L16.5 8.4 Z',
    'M2.6 15.4 H21.6 L21.2 16.2 H2.8 Z M4 8.8 H7 V9.6 H4 Z '
        'M4 10.8 H7 V11.6 H4 Z M10.7 10.6 H11.3 V13 H10.7 Z '
        'M15.1 10.6 H15.7 V13 H15.1 Z',
  ),
  UnitType.cruiser: _Glyph(
    'M1.2 13.4 H17 L23 12 Q22 17 20 18.4 H3.8 Q1.8 17.2 1.2 13.4 Z '
        'M8 13.6 V11 H9.4 V8.8 H11 V6.4 H13.8 V8.8 H15 V11 H16 V13.6 Z '
        'M12 6.6 V2.4 H12.8 V6.6 Z M10.7 2 H14.1 V2.8 H10.7 Z '
        'M5.6 13.6 L5.9 8.8 H7.9 L8.2 13.6 Z '
        'M16.4 13.4 V11.2 H18.6 L22.2 9.8 L22.5 10.5 L19.2 12 V13.4 Z '
        'M1.8 13.6 V11.6 H0.8 V10.9 H5 V13.6 Z',
    'M2.8 15 L21.7 14.4 L21.4 15.2 L3.1 15.8 Z '
        'M11.4 7.2 H13.4 V7.9 H11.4 Z M10 9.6 H14.4 V10.3 H10 Z '
        'M5.8 9.8 H8 V10.5 H5.8 Z',
  ),
  // Flat deck, island and aircraft.
  UnitType.carrier: _Glyph(
    'M0.8 11.6 H23.2 L22.4 13.6 H21.6 Q20.8 17.4 19 18.8 H5 '
        'Q3.2 17.2 2.8 13.6 H1.6 Z '
        'M13.6 11.8 V8 H14.8 V6 H17.4 V8 H18.6 V11.8 Z '
        'M15.7 6.2 V2.6 H16.4 V6.2 Z M14.5 2.2 H17.6 V3 H14.5 Z '
        'M3 11 L3.4 9.6 L5 10.2 H8.4 Q9.8 10.3 10 11 Z',
    'M3.6 13.8 H20.8 V14.5 H3.6 Z M15.2 6.9 H17 V7.6 H15.2 Z '
        'M6 15.8 H7.4 V16.8 H6 Z M9 15.8 H10.4 V16.8 H9 Z '
        'M12 15.8 H13.4 V16.8 H12 Z M15 15.8 H16.4 V16.8 H15 Z',
  ),
  // Tank from the side.
  UnitType.tank: _Glyph(
    'M3.4 13.2 H20.4 Q22.8 13.4 22.8 16 Q22.6 19.4 19.4 19.6 H5 '
        'Q1.6 19.4 1.4 16.2 Q1.4 13.6 3.4 13.2 Z '
        'M5 12.8 L6.2 10.6 H18.8 L20.4 12.8 Z '
        'M7.6 10.4 L8.4 6.8 Q8.7 5.8 9.8 5.8 H14.4 Q15.5 5.8 15.8 6.8 '
        'L16.4 10.4 Z M15.6 7 H23.2 V8.5 H15.9 Z M10 5.6 V4.6 H13 V5.6 Z',
    'M3.6 14.6 H20.6 V15.2 H3.6 Z '
        'M4.6 16.4 H6.4 V18.2 H4.6 Z M8 16.4 H9.8 V18.2 H8 Z '
        'M11.3 16.4 H13.1 V18.2 H11.3 Z M14.6 16.4 H16.4 V18.2 H14.6 Z '
        'M18 16.4 H19.8 V18.2 H18 Z M9.4 7.6 H13.6 V8.3 H9.4 Z',
  ),
  // Long straight wings with four engines, from above.
  UnitType.bomber: _Glyph(
    'M12 0.8 Q13.7 1.6 13.7 4.4 V8 H22.8 Q23.8 8.6 23.4 10.4 L13.7 12.6 '
        'L13.2 18.6 L17.2 20.2 V21.8 L12.7 21.6 L12 23.2 L11.3 21.6 '
        'L6.8 21.8 V20.2 L10.8 18.6 L10.3 12.6 L0.6 10.4 Q0.2 8.6 1.2 8 '
        'H10.3 V4.4 Q10.3 1.6 12 0.8 Z '
        'M4 5.8 H5.8 V8.4 H4 Z M7.2 5.8 H9 V8.4 H7.2 Z '
        'M15 5.8 H16.8 V8.4 H15 Z M18.2 5.8 H20 V8.4 H18.2 Z',
    'M11.2 3 H12.8 V5.2 H11.2 Z M3.6 9.2 H9.2 V9.9 H3.6 Z '
        'M14.8 9.2 H20.4 V9.9 H14.8 Z M11.6 13 H12.4 V17.6 H11.6 Z',
  ),
  // Hangar with a wind sock, in front of it the runway.
  UnitType.airbase: _Glyph(
    'M2 15 V10.4 Q2.2 5.4 8 5.2 Q13.8 5.4 14 10.4 V15 Z '
        'M17.4 15 V3.4 H18.2 V15 Z M18.2 3.6 L23 4.8 V6.6 L18.2 7.8 Z '
        'M1.2 16.6 H22.8 L23.6 20.8 H0.4 Z',
    'M4.4 15 V11.4 Q4.6 8.4 8 8.2 Q11.4 8.4 11.6 11.4 V15 Z '
        'M3.4 18.3 H7 V19.1 H3.4 Z M10.2 18.3 H13.8 V19.1 H10.2 Z '
        'M17 18.3 H20.6 V19.1 H17 Z',
  ),
  // Field gun on wheels with a long trail.
  UnitType.lightArtillery: _Glyph(
    'M7.4 10.6 L21.6 4.4 L22.6 6.6 L9 12.8 Z '
        'M12.6 5.4 L14.4 4.6 L17 11.8 L15.2 12.6 Z '
        'M9.4 13.4 L1.4 19 L2.6 20.8 L11 16 Z '
        'M7.4 16.2 C7.4 13.66 9.46 11.6 12 11.6 C14.54 11.6 16.6 13.66 16.6 16.2 C16.6 18.74 14.54 20.8 12 20.8 C9.46 20.8 7.4 18.74 7.4 16.2 Z',
    'M10.7 16.2 C10.7 15.48 11.28 14.9 12 14.9 C12.72 14.9 13.3 15.48 13.3 16.2 C13.3 16.92 12.72 17.5 12 17.5 C11.28 17.5 10.7 16.92 10.7 16.2 Z '
        'M11.6 12.6 H12.4 V14.4 H11.6 Z M11.6 18 H12.4 V19.8 H11.6 Z '
        'M8.4 15.8 H10.2 V16.6 H8.4 Z M13.8 15.8 H15.6 V16.6 H13.8 Z',
  ),
  // Heavy howitzer on a fixed carriage.
  UnitType.heavyArtillery: _Glyph(
    'M5 11.4 L18.8 1.8 L22 5.6 L9.2 15.4 Z '
        'M4.4 9.8 L8.4 8.6 L11.6 13 L10 16.4 H5.4 L3.2 13 Z '
        'M2 17.2 H19.6 L22.4 21.4 H1 Z',
    'M17 4.6 L17.8 4 L20 6.6 L19.2 7.2 Z '
        'M4 18.8 H19.4 V19.6 H4 Z M6.4 11.8 H8.8 V13.4 H6.4 Z',
  ),
  // Two barrels pointing to the sky.
  UnitType.antiAir: _Glyph(
    'M8.6 13.4 L13.4 2 L15.4 2.8 L10.8 14.2 Z '
        'M12.4 14 L17.2 3.8 L19.2 4.8 L14.6 15 Z '
        'M5.6 13.2 H16.4 Q18 13.4 17.6 15 L16.4 18 H7.4 L5 14.8 Z '
        'M3 19 H21 L22.6 21.6 H1.4 Z',
    'M7.6 15 H15.4 V15.8 H7.6 Z M4.6 20 H19.4 V20.7 H4.6 Z',
  ),
  // Canvas top, cab and two wheels.
  UnitType.truck: _Glyph(
    'M1.4 16.2 V8.4 Q1.6 6 4 5.8 H12 Q14.2 6 14.4 8.4 V16.2 Z '
        'M15.2 16.2 V8.8 H18.4 Q19.4 8.8 20 9.8 L21.4 12.2 Q22.8 12.6 22.8 14 '
        'V16.2 Z '
        'M3.4 17.4 C3.4 14.2 8.6 14.2 8.6 17.4 C8.6 20.6 3.4 20.6 3.4 17.4 Z '
        'M15.4 17.4 C15.4 14.2 20.6 14.2 20.6 17.4 C20.6 20.6 15.4 20.6 '
        '15.4 17.4 Z',
    'M4.8 6.8 H5.5 V13.6 H4.8 Z M7.7 6.8 H8.4 V13.6 H7.7 Z '
        'M10.6 6.8 H11.3 V13.6 H10.6 Z M16.4 10 H18.4 L19.8 12.4 H16.4 Z '
        'M5.2 17 H6.8 V17.8 H5.2 Z M17.2 17 H18.8 V17.8 H17.2 Z',
  ),
  UnitType.helicopter: _Glyph(
    'M4.4 4 H22 V5.1 H4.4 Z M12.6 4.8 H14 V7.6 H12.6 Z '
        'M8 11.4 Q8.4 7.2 13.2 7.2 H15 Q20.8 7.6 21.6 12.8 '
        'Q21.2 16.6 17 16.6 H12.4 Q9.4 16.4 8.2 13.6 L2.6 11.8 L1.6 7.4 H3.4 '
        'L4.6 10.2 Z '
        'M9.4 18.6 H20 Q21.4 18.6 21.8 17.4 L22.8 17.8 Q22.2 19.8 20.2 19.8 '
        'H9.4 Z M12 16.2 H13 V19 H12 Z M17.4 16.2 H18.4 V19 H17.4 Z',
    'M15.6 8.8 Q19.2 9.2 20 12.2 H15.6 Z M11 10 H13.8 V12.6 H11 Z',
  ),
  // Broad freighter with four engines, from above.
  UnitType.airTransport: _Glyph(
    'M9.6 5 Q9.6 1.4 12 1 Q14.4 1.4 14.4 5 V8.2 L23.4 10.6 V13 L14.4 13.4 '
        'V18 L18 20.2 V22 L12 21.2 L6 22 V20.2 L9.6 18 V13.4 L0.6 13 V10.6 '
        'L9.6 8.2 Z '
        'M3.2 7.6 H4.8 V12 H3.2 Z M6.6 6.8 H8.2 V12 H6.6 Z '
        'M15.8 6.8 H17.4 V12 H15.8 Z M19.2 7.6 H20.8 V12 H19.2 Z',
    'M10.8 3.6 Q12 2.8 13.2 3.6 L13 4.8 H11 Z M10.8 9 H13.2 V9.8 H10.8 Z '
        'M10.8 11.4 H13.2 V12.2 H10.8 Z M10.8 13.8 H13.2 V14.6 H10.8 Z '
        'M10.8 16.2 H13.2 V17 H10.8 Z',
  ),
  // Small and open, with a flag and one gun.
  UnitType.patrolBoat: _Glyph(
    'M2.4 13.6 H16 L22.6 11.8 Q21.6 16.8 19.4 18.4 H5.2 Q2.8 17.2 2.4 13.6 Z '
        'M6.8 13.8 V9.8 H8.6 V7.8 H12.6 V9.8 H13.6 V13.8 Z '
        'M9.8 8 V2.8 H10.6 V8 Z M10.4 3 L14.6 4.4 L10.4 5.8 Z '
        'M15 13.8 V11.6 H17 L21 10.2 V11 L17.8 12.4 V13.8 Z',
    'M3.8 15.2 H20.8 L20.4 16 H4 Z M9.6 8.8 H11.8 V9.6 H9.6 Z '
        'M8 11.2 H12.4 V11.9 H8 Z',
  ),
  // The three depths: above the waves, at periscope depth, below the waves.
  UnitType.surfacedSub: _Glyph(
    'M1.2 12.2 L20 12 Q22.8 12.2 23 13.2 Q21.6 16.4 17 16.6 H6.4 '
        'Q3 16.4 1.2 12.2 Z M8.2 12.4 L8.8 7.6 H13.6 L14.2 12.4 Z '
        'M10.6 7.8 V3.8 H11.4 V7.8 Z M12.4 7.8 V5.2 H13.2 V7.8 Z '
        'M16 12.4 V10.4 H17.2 L20.6 9.2 V10 L18 11.2 V12.4 Z '
        'M1 19.2 Q3.8 17.4 6.6 19.2 Q9.4 21 12.2 19.2 Q15 17.4 17.8 19.2 '
        'Q20.4 20.8 23 19.2 V20.6 Q20.4 22.2 17.8 20.6 Q15 18.8 12.2 20.6 '
        'Q9.4 22.4 6.6 20.6 Q3.8 18.8 1 20.6 Z',
    'M4.4 13.8 H20.4 V14.5 H4.4 Z M10 9.2 H12.6 V10 H10 Z',
  ),
  UnitType.deepSub: _Glyph(
    'M1 3.8 Q3.8 2 6.6 3.8 Q9.4 5.6 12.2 3.8 Q15 2 17.8 3.8 '
        'Q20.4 5.4 23 3.8 V5.2 Q20.4 6.8 17.8 5.2 Q15 3.4 12.2 5.2 '
        'Q9.4 7 6.6 5.2 Q3.8 3.4 1 5.2 Z '
        'M1.6 13.4 L3.6 15.2 Q5 14.2 8 14 L8.8 11 Q9 10.2 10 10.2 H13.4 '
        'Q14.4 10.2 14.6 11 L15.2 14 Q21 14.2 22.8 16.8 Q21 20 15 20 H7.4 '
        'Q4.6 20 3.6 18.6 L1.6 20.4 Z',
    'M5.4 16.7 H20.6 V17.4 H5.4 Z M10.4 11.8 H13 V12.6 H10.4 Z '
        'M17.4 15 H18.4 V15.8 H17.4 Z M15.4 15 H16.4 V15.8 H15.4 Z',
  ),
  // Helmet above a crossed spade and pickaxe.
  UnitType.engineer: _Glyph(
    'M6.4 7.6 Q6.6 1.8 12 1.6 Q17.4 1.8 17.6 7.6 H19.6 V9.2 H4.4 V7.6 Z '
        'M4 11.4 L5.6 10.6 L17.4 19.6 L16.4 20.8 Z '
        'M16.8 18.2 Q21.4 18 22.4 22.6 Q17.6 23 15.4 19.8 Z '
        'M19.8 11.4 L18.4 10.6 L6.8 19.4 L7.8 20.8 Z '
        'M2 17 Q5 16.8 8 19.2 Q9.6 20.8 9.8 23.4 Q7.4 20.8 5.6 20 '
        'Q4 18.6 2 17 Z',
    'M7.6 7.6 H16.4 V6.6 H7.6 Z M11.4 2.4 H12.6 V6 H11.4 Z',
  ),
  // Landing barge with a crane.
  UnitType.seaBee: _Glyph(
    'M1.2 13.2 H20 L22.8 10.6 V13.4 Q21.8 17.4 19.4 18.6 H4.6 '
        'Q2 17.4 1.2 13.2 Z '
        'M3.2 13.4 V8.2 H8 V13.4 Z M10.4 13.4 V3 H12 V13.4 Z '
        'M10.8 3 L20.4 5.4 V6.8 L11 5 Z M18.6 6 H19.4 V9 H18.6 Z '
        'M17.4 9 H20.6 V11.4 H17.4 Z '
        'M7.6 3.4 L10.8 2.4 V5 L7.6 5.6 Z',
    'M2.8 15 H21 L20.6 15.8 H3.2 Z M4.4 9.4 H6.8 V11 H4.4 Z',
  ),
  // Anchor above a quay.
  UnitType.port: _Glyph(
    'M9.4 3.8 C9.4 0.4 14.6 0.4 14.6 3.8 C14.6 5.2 13.8 6 13 6.3 V7.6 H16.4 '
        'V9.4 H13 V14.6 Q16.2 14.2 17 11.6 L15.4 11.8 L18.6 8.6 L20.6 12.6 '
        'L18.9 12.1 Q17.6 16.6 12 16.8 Q6.4 16.6 5.1 12.1 L3.4 12.6 '
        'L5.4 8.6 L8.6 11.8 L7 11.6 Q7.8 14.2 11 14.6 V9.4 H7.6 V7.6 H11 '
        'V6.3 Q9.4 5.6 9.4 3.8 Z '
        'M1 18.2 H23 V20.2 H21 V23 H18.4 V20.2 H13.3 V23 H10.7 V20.2 H5.6 '
        'V23 H3 V20.2 H1 Z',
    'M11 3.8 C11 2.5 13 2.5 13 3.8 C13 5.1 11 5.1 11 3.8 Z',
  ),
  // Battlements with two towers and a gate.
  UnitType.fort: _Glyph(
    'M1.6 21.4 V5.6 H3.4 V7.4 H4.8 V5.6 H6.6 V7.4 H8 V5.6 H9.4 V11.4 H10.6 '
        'V9.8 H13.4 V11.4 H14.6 V5.6 H16 V7.4 H17.4 V5.6 H19.2 V7.4 H20.6 '
        'V5.6 H22.4 V21.4 H14.4 V17.4 Q14.2 15 12 15 Q9.8 15 9.6 17.4 '
        'V21.4 Z M11.6 9.8 V2 H12.2 L16 3.2 L12.4 4.6 V9.8 Z',
    'M4.8 10 H6.2 V13.2 H4.8 Z M17.8 10 H19.2 V13.2 H17.8 Z '
        'M2.4 16.4 H8 V17.1 H2.4 Z M16 16.4 H21.6 V17.1 H16 Z',
  ),
  // Seen from the side: two solar panels and a dish towards the ground.
  UnitType.scoutSatellite: _Glyph(
    'M0.8 8.6 H7.4 V15.4 H0.8 Z M16.6 8.6 H23.2 V15.4 H16.6 Z '
        'M7.4 11.2 H9 V12.8 H7.4 Z M15 11.2 H16.6 V12.8 H15 Z '
        'M9 7.4 H15 V16.6 H9 Z M11.4 4.6 H12.6 V7.4 H11.4 Z '
        'M9.6 3.4 L12 1 L14.4 3.4 L12 5.2 Z '
        'M10.6 16.6 H13.4 L16.4 21.6 Q12 23.6 7.6 21.6 Z',
    'M1.6 11.7 H6.6 V12.3 H1.6 Z M17.4 11.7 H22.4 V12.3 H17.4 Z '
        'M3.8 9.4 H4.4 V14.6 H3.8 Z M19.6 9.4 H20.2 V14.6 H19.6 Z '
        'M10.4 9 H13.6 V11 H10.4 Z M9.2 20.6 H14.8 V21.2 H9.2 Z',
  ),
  // Three barrels instead of the dish.
  UnitType.armedSatellite: _Glyph(
    'M0.8 3.6 H7.4 V9.6 H0.8 Z M16.6 3.6 H23.2 V9.6 H16.6 Z '
        'M7.4 5.8 H9 V7.4 H7.4 Z M15 5.8 H16.6 V7.4 H15 Z '
        'M9 2.4 H15 V12 H9 Z M10 12 H14 V14.4 H10 Z '
        'M11 14.4 H13 V20.8 H11 Z M10.2 20.8 H13.8 V23 H10.2 Z '
        'M9 10.4 L5.6 13.4 V19.4 H7.2 V14.2 L9 12.6 Z '
        'M15 10.4 L18.4 13.4 V19.4 H16.8 V14.2 L15 12.6 Z',
    'M1.6 6.3 H6.6 V6.9 H1.6 Z M17.4 6.3 H22.4 V6.9 H17.4 Z '
        'M3.8 4.4 H4.4 V8.8 H3.8 Z M19.6 4.4 H20.2 V8.8 H19.6 Z '
        'M10.4 4.2 H13.6 V6.2 H10.4 Z',
  ),
  // A short stout rocket.
  UnitType.shortMissile: _Glyph(
    'M12 3 Q15.2 6 15.2 9.8 V17 H8.8 V9.8 Q8.8 6 12 3 Z '
        'M8.8 12.4 L5 17 V20.6 L8.8 18 Z M15.2 12.4 L19 17 V20.6 L15.2 18 Z '
        'M10 18 H14 L12.9 22 H11.1 Z',
    'M8.8 9 H15.2 V9.8 H8.8 Z M11.4 11.6 H12.6 V15.6 H11.4 Z',
  ),
  // Slender, with two stages.
  UnitType.longMissile: _Glyph(
    'M12 0.6 Q14 3 14 6 V9.6 L15 10.8 V19 H9 V10.8 L10 9.6 V6 Q10 3 12 0.6 Z '
        'M9 14.4 L5.6 18.4 V21.4 L9 19.2 Z '
        'M15 14.4 L18.4 18.4 V21.4 L15 19.2 Z M10 19.8 H14 L13 23.4 H11 Z',
    'M10 5.6 H14 V6.3 H10 Z M9 11.4 H15 V12.1 H9 Z '
        'M9 16.6 H15 V17.3 H9 Z',
  ),
  // The same two beside the sign for radiation.
  UnitType.shortNuke: _Glyph(
    'M7.4 3 Q10.6 6 10.6 9.8 V17 H4.2 V9.8 Q4.2 6 7.4 3 Z '
        'M4.2 12.4 L0.4 17 V20.6 L4.2 18 Z '
        'M10.6 12.4 L14.4 17 V20.6 L10.6 18 Z M5.4 18 H9.4 L8.3 22 H6.5 Z '
        'M17.14 5.9 L15.3 2.72 Q18 1.16 20.7 2.72 L18.86 5.9 Z '
        'M19.73 7.4 L23.4 7.4 Q23.4 10.52 20.7 12.08 L18.86 8.9 Z '
        'M17.14 8.9 L15.3 12.08 Q12.6 10.52 12.6 7.4 L16.27 7.4 Z '
        'M16.92 7.4 L18 6.32 L19.08 7.4 L18 8.48 Z',
    'M4.2 9 H10.6 V9.8 H4.2 Z M6.8 11.6 H8 V15.6 H6.8 Z',
  ),
  UnitType.longNuke: _Glyph(
    'M6.8 0.6 Q8.8 3 8.8 6 V9.6 L9.8 10.8 V19 H3.8 V10.8 L4.8 9.6 V6 Q4.8 3 6.8 0.6 Z '
        'M3.8 14.4 L0.4 18.4 V21.4 L3.8 19.2 Z '
        'M9.8 14.4 L13.2 18.4 V21.4 L9.8 19.2 Z '
        'M4.8 19.8 H8.8 L7.8 23.4 H5.8 Z '
        'M16.67 5.79 L14.7 2.38 Q17.6 0.7 20.5 2.38 L18.53 5.79 Z '
        'M19.46 7.4 L23.4 7.4 Q23.4 10.75 20.5 12.42 L18.53 9.01 Z '
        'M16.67 9.01 L14.7 12.42 Q11.8 10.75 11.8 7.4 L15.74 7.4 Z '
        'M16.44 7.4 L17.6 6.24 L18.76 7.4 L17.6 8.56 Z',
    'M4.8 5.6 H8.8 V6.3 H4.8 Z M3.8 11.4 H9.8 V12.1 H3.8 Z '
        'M3.8 16.6 H9.8 V17.3 H3.8 Z',
  ),
  // A derrick with a drop.
  UnitType.oilfield: _Glyph(
    'M9.2 1.8 H14 V4.2 H9.2 Z M9.4 4 H11.4 L7.6 20 H5.2 Z '
        'M11.8 4 H13.8 L18 20 H15.6 Z M8.8 8.4 H14.4 V9.9 H8.8 Z '
        'M7.6 13.6 H15.6 V15.1 H7.6 Z M2.4 19.6 H21.6 V22.4 H2.4 Z '
        'M20 7.4 Q22.8 11 22.8 13 C22.8 16.2 17.2 16.2 17.2 13 '
        'Q17.2 11 20 7.4 Z',
    'M3.4 20.7 H20.6 V21.3 H3.4 Z M10.2 2.7 H13 V3.3 H10.2 Z '
        'M18.4 13 Q18.6 14.5 20 14.5 L20 13.9 Q19.1 13.8 18.9 13 Z',
  ),
  // Three crates.
  UnitType.supply: _Glyph(
    'M2 12.4 H11.4 V21.6 H2 Z M6.8 2.4 H17.2 V11.6 H6.8 Z '
        'M12.4 12.4 H22 V21.6 H12.4 Z',
    'M3.2 14.4 H10.2 V15 H3.2 Z M3.2 19 H10.2 V19.6 H3.2 Z '
        'M8 4.4 H16 V5 H8 Z M8 9 H16 V9.6 H8 Z '
        'M13.6 14.4 H20.8 V15 H13.6 Z M13.6 19 H20.8 V19.6 H13.6 Z',
  ),
  // Heavy, with two large towers ahead and one behind.
  UnitType.battleship: _Glyph(
    'M0.6 13 H17.6 L23.4 11.8 Q22.6 17.4 20.4 19 H3.6 Q1.2 17.4 0.6 13 Z '
        'M8.2 13.2 V10.2 H9.4 V7.6 H10.6 V4.8 H13.6 V7.6 H14.4 V10.2 H15 V13.2 Z '
        'M11.7 5 V1.4 H12.5 V5 Z M10 1 H14.2 V1.9 H10 Z M10.8 3.4 H13.4 V4 H10.8 Z '
        'M5.8 13.2 L6 7.8 H8 L8.2 13.2 Z '
        'M15.2 13 V11 H17.8 L22.6 9.6 V10.4 L18.4 11.8 V13 Z '
        'M14.6 10.4 V8.4 H17 L21.2 7 V7.8 L17.6 9.2 V10.4 Z '
        'M1.4 13.2 V11.2 L0.4 10.6 V9.8 L2.4 10.6 H5.2 V13.2 Z',
    'M2.2 14.8 L22.2 14.2 L21.9 15 L2.5 15.6 Z M3 16.8 L21 16.4 L20.6 17.1 '
        'L3.5 17.5 Z M11.1 5.8 H13.1 V6.5 H11.1 Z M9.9 8.6 H14 V9.3 H9.9 Z '
        'M5.9 9 H8.1 V9.7 H5.9 Z',
  ),
};

/// Those of a skirmish that look different from everybody else.
final Map<TroopType, _Glyph> _troops = {
  // A tube on the shoulder with its rocket.
  TroopType.antiTank: _Glyph(
    'M1.6 16.4 L15.6 6.4 L17.6 9.2 L3.6 19.2 Z M16.2 5.2 L22.8 2.2 L19.8 9.4 '
        'Z M8.6 15.6 L11.2 13.8 L14 18.6 L11.6 20.2 Z M4 12.6 L7 10.4 L8.4 12.2 '
        'L5.4 14.4 Z',
    'M5 15.6 L13.6 9.4 L14.2 10.2 L5.6 16.4 Z',
  ),
  // An armored car.
  TroopType.scout: _Glyph(
    'M1.6 15.8 L3.6 10.4 H8 L8.8 7 H14.4 L15.2 10.4 H18.6 L22.6 13.4 V15.8 Z '
        'M14.6 7.6 H21 V8.9 H14.8 Z M10.2 6.6 V2.6 H10.9 V6.6 Z '
        'M3.4 17.4 C3.4 14.2 8.6 14.2 8.6 17.4 C8.6 20.6 3.4 20.6 3.4 17.4 Z M15.4 17.4 C15.4 14.2 20.6 14.2 20.6 17.4 C20.6 20.6 15.4 20.6 15.4 17.4 Z',
    'M4.6 11.8 H7.4 V13 H4.6 Z M16.2 11.6 H18.4 L20 12.9 H16.2 Z '
        'M5.2 17 H6.8 V17.8 H5.2 Z M17.2 17 H18.8 V17.8 H17.2 Z',
  ),
  // Wide, tall and with two barrels.
  TroopType.heavyTank: _Glyph(
    'M2.4 12.8 H21.4 Q23.6 13 23.6 16.4 Q23.2 21 20.2 21.2 H3.8 '
        'Q0.8 21 0.4 16.4 Q0.4 13 2.4 12.8 Z M2.8 12.2 L4 9.6 H19.6 L21 12.2 Z '
        'M4.8 9.2 L5.6 4.4 Q5.9 3.2 7.2 3.2 H13.4 Q14.6 3.2 15 4.4 L15.8 9.2 Z '
        'M14.9 4.2 H23.6 V5.6 H15.1 Z M15.2 6.8 H23.6 V8.2 H15.5 Z',
    'M2.6 14.2 H21.4 V14.9 H2.6 Z M3.4 16.4 H5.8 V19 H3.4 Z '
        'M7.4 16.4 H9.8 V19 H7.4 Z M11.2 16.4 H13.6 V19 H11.2 Z '
        'M15 16.4 H17.4 V19 H15 Z M18.8 16.4 H20.8 V19 H18.8 Z '
        'M7 5.2 H12.8 V6 H7 Z',
  ),
  // A rack of tubes on a truck.
  TroopType.rockets: _Glyph(
    'M1.6 11.2 L13.4 2.8 L17 8 L5.2 16.2 Z '
        'M15.4 16.2 V9.8 H18.6 L21.4 12.6 Q22.8 13 22.8 14.2 V16.2 Z '
        'M1.8 16.6 H22.8 V17.6 H1.8 Z '
        'M3.4 17.4 C3.4 14.2 8.6 14.2 8.6 17.4 C8.6 20.6 3.4 20.6 3.4 17.4 Z M15.4 17.4 C15.4 14.2 20.6 14.2 20.6 17.4 C20.6 20.6 15.4 20.6 15.4 17.4 Z',
    'M3.4 11.8 L13 5 L13.5 5.7 L3.9 12.5 Z M4.6 13.6 L14.2 6.8 L14.7 7.5 '
        'L5.1 14.3 Z M16.6 11 H18.2 L19.8 12.8 H16.6 Z',
  ),
};

final _factory = _Glyph(
  'M3 20.6 V9.4 L8.6 12.6 V9.4 L14.2 12.6 V9.4 L18 11.6 V4.4 H21 V20.6 Z',
  'M5.4 14.6 H8 V17 H5.4 Z M10.4 14.6 H13 V17 H10.4 Z '
      'M15.4 14.6 H18 V20.6 H15.4 Z',
);

_Glyph _glyphOf(TroopType type) =>
    _troops[type] ??
    _glyphs[switch (type) {
      TroopType.truck => UnitType.truck,
      TroopType.tank => UnitType.tank,
      TroopType.artillery => UnitType.lightArtillery,
      _ => UnitType.army,
    }]!;

/// Somebody in a skirmish.
void paintTroopBadge(
  Canvas canvas,
  TroopType type,
  Color color,
  Rect area, {
  double opacity = 1,
  int? player,
}) => _paintBadge(canvas, _glyphOf(type), color, area, opacity, player);

/// Where troops are bought in a skirmish.
void paintBarracks(Canvas canvas, Color color, Rect field, {int? player}) {
  _paintTown(canvas, color, field);
  _paintGlyph(
    canvas,
    _factory,
    field.deflate(field.width * 0.1),
    paper,
    lines: _darker(color, 0.45),
  );
  _cornerSign(canvas, player, field.deflate(field.width * 0.05));
}

void paintGlyph(
  Canvas canvas,
  UnitType type,
  Rect area,
  Color color, {
  Color? lines,
}) => _paintGlyph(canvas, _glyphs[type]!, area, color, lines: lines);

void _paintGlyph(
  Canvas canvas,
  _Glyph glyph,
  Rect area,
  Color color, {
  Color? lines,
}) {
  final scale = math.min(area.width, area.height) / 24;
  canvas
    ..save()
    ..translate(area.center.dx - 12 * scale, area.center.dy - 12 * scale)
    ..scale(scale)
    ..drawPath(glyph.body, Paint()..color = color);
  // Too fine to be seen on a small drawing.
  if (lines != null && scale > 0.8) {
    canvas.drawPath(glyph.lines, Paint()..color = lines);
  }
  canvas.restore();
}

Color _lighter(Color c, double by) => Color.lerp(c, Colors.white, by)!;
Color _darker(Color c, double by) => Color.lerp(c, Colors.black, by)!;

/// The token of a unit in the colour of its owner.
void paintUnitBadge(
  Canvas canvas,
  UnitType type,
  Color color,
  Rect area, {
  double opacity = 1,
  int? player,
}) => _paintBadge(canvas, _glyphs[type]!, color, area, opacity, player);

void _paintBadge(
  Canvas canvas,
  _Glyph glyph,
  Color color,
  Rect area,
  double opacity,
  int? player,
) {
  final w = area.width;
  final radius = Radius.circular(w * 0.2);
  final shape = RRect.fromRectAndRadius(area, radius);
  final faint = opacity < 1;
  if (faint) {
    canvas.saveLayer(
      area.inflate(w * 0.2),
      Paint()..color = Colors.black.withValues(alpha: opacity),
    );
  }
  if (w > 14) {
    canvas.drawRRect(
      shape.shift(Offset(w * 0.03, w * 0.07)),
      Paint()..color = const Color(0x66000000),
    );
  }
  canvas
    ..drawRRect(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, [
          _lighter(color, 0.22),
          _darker(color, 0.16),
        ]),
    )
    ..drawRRect(
      shape.deflate(w * 0.045),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.6, w * 0.03)
        ..color = const Color(0x59FFFFFF),
    )
    ..drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, w * 0.04)
        ..color = _darker(color, 0.62),
    );
  final inner = area.deflate(w * 0.1);
  if (w > 20) {
    _paintGlyph(
      canvas,
      glyph,
      inner.shift(Offset(w * 0.015, w * 0.035)),
      const Color(0x59000000),
    );
  }
  _paintGlyph(
    canvas,
    glyph,
    inner,
    onPlayer(color),
    lines: _darker(color, 0.25).withValues(alpha: 0.8),
  );
  _cornerSign(canvas, player, area);
  if (faint) canvas.restore();
}

/// Where satellites and missiles above [field] are drawn: smaller and to one
/// side, so that everybody below can still be seen.
Rect skyRect(Rect field) {
  final w = field.width;
  return Rect.fromLTWH(field.left + w * 0.36, field.top, w * 0.62, w * 0.62);
}

/// A satellite or missile in orbit, or one coming down with a trail of fire.
void paintInSky(
  Canvas canvas,
  UnitType type,
  Color color,
  Rect field, {
  int? player,
  bool reentry = false,
}) {
  final w = field.width, area = skyRect(field);
  // Far below, there is its shadow.
  canvas.drawOval(
    Rect.fromCenter(
      center: field.bottomLeft + Offset(w * 0.4, -w * 0.12),
      width: w * 0.5,
      height: w * 0.16,
    ),
    Paint()..color = const Color(0x59000000),
  );
  if (reentry) {
    final tip = area.center, end = field.topRight + Offset(w * 0.1, -w * 0.34);
    final side = Offset(w * 0.2, w * 0.16);
    canvas.drawPath(
      Path()..addPolygon([tip - side, end, tip + side], true),
      Paint()
        ..shader = ui.Gradient.linear(
          tip,
          end,
          const [Color(0xFFFFE08A), Color(0xE6E5521B), Color(0x00E5521B)],
          const [0, 0.55, 1],
        ),
    );
  } else {
    canvas.drawArc(
      Rect.fromCenter(center: area.center, width: w * 0.98, height: w * 0.4),
      math.pi * 0.85,
      math.pi * 1.3,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, w * 0.035)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xD9FFFFFF),
    );
  }
  paintUnitBadge(canvas, type, color, area, player: player);
}

/// Oil that comes to the surface: a dark pool with a drop above it.
void paintResource(Canvas canvas, Rect field) {
  final w = field.width;
  Offset at(double x, double y) => field.topLeft + Offset(x * w, y * w);
  final pool = Path()
    ..addOval(
      Rect.fromCenter(center: at(0.5, 0.72), width: w * 0.62, height: w * 0.22),
    )
    ..addOval(
      Rect.fromCenter(center: at(0.66, 0.79), width: w * 0.3, height: w * 0.14),
    );
  final top = at(0.5, 0.18), low = at(0.5, 0.62);
  final drop = Path()
    ..moveTo(top.dx, top.dy)
    ..quadraticBezierTo(
      at(0.66, 0.38).dx,
      at(0.66, 0.38).dy,
      at(0.66, 0.48).dx,
      at(0.66, 0.48).dy,
    )
    ..cubicTo(
      at(0.66, 0.58).dx,
      at(0.66, 0.58).dy,
      at(0.58, 0.62).dx,
      low.dy,
      low.dx,
      low.dy,
    )
    ..cubicTo(
      at(0.42, 0.62).dx,
      low.dy,
      at(0.34, 0.58).dx,
      at(0.34, 0.58).dy,
      at(0.34, 0.48).dx,
      at(0.34, 0.48).dy,
    )
    ..quadraticBezierTo(at(0.34, 0.38).dx, at(0.34, 0.38).dy, top.dx, top.dy)
    ..close();
  final rim = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1, w * 0.05)
    ..strokeJoin = StrokeJoin.round
    ..color = const Color(0xFFE9C46A);
  final oil = Paint()..color = const Color(0xFF1B1F24);
  canvas
    ..drawPath(pool, oil)
    ..drawPath(drop, rim)
    ..drawPath(drop, oil);
  if (w > 20) {
    canvas.drawOval(
      Rect.fromCenter(
        center: at(0.44, 0.47),
        width: w * 0.06,
        height: w * 0.13,
      ),
      Paint()..color = const Color(0xB3FFFFFF),
    );
  }
}

/// A mine, small enough to be seen beside whoever stands on it.
void paintMine(Canvas canvas, Rect field) {
  final w = field.width;
  final center = field.bottomRight - Offset(w * 0.24, w * 0.24);
  final radius = w * 0.13;
  final spikes = Path();
  for (var i = 0; i < 8; i++) {
    final way = Offset.fromDirection(i * math.pi / 4);
    final from = center + way * radius * 0.8, to = center + way * radius * 1.6;
    spikes
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  for (final (color, more) in [
    (const Color(0xCCFFFFFF), w * 0.05),
    (const Color(0xFF20262B), 0.0),
  ]) {
    canvas
      ..drawPath(
        spikes,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.05 + more
          ..color = color,
      )
      ..drawCircle(center, radius + more / 2, Paint()..color = color);
  }
  canvas.drawCircle(
    center - Offset(radius * 0.35, radius * 0.35),
    radius * 0.28,
    Paint()..color = const Color(0xFFD9534A),
  );
}

/// A walled town on ground in the colour of its owner.
/// How much a city gets done, as far as the player knows.
enum CitySize {
  small,
  normal,
  large;

  /// From the efficiency in percent. All start with 100.
  static CitySize of(int efficiency) => efficiency < 90
      ? small
      : efficiency < 105
      ? normal
      : large;
}

/// Left, top, right and depth of each house, those at the back first.
const _houses = {
  CitySize.small: [(5.6, 11.4, 10.2, 1.6), (12.6, 13.6, 16.6, 1.5)],
  CitySize.normal: [
    (8.6, 5.0, 13.4, 1.8),
    (15.2, 8.0, 19.0, 1.6),
    (3.4, 10.4, 7.6, 1.6),
    (11.8, 12.2, 16.4, 1.6),
  ],
  CitySize.large: [
    (7.2, 2.8, 11.2, 1.7),
    (12.8, 5.0, 16.4, 1.6),
    (17.2, 8.2, 20.2, 1.3),
    (2.6, 7.6, 6.0, 1.5),
    (9.4, 11.0, 13.4, 1.5),
    (4.4, 14.2, 8.4, 1.5),
    (15.0, 13.8, 18.8, 1.5),
  ],
};

/// The golden star of a capital, in the corner that nothing else needs.
void paintCapital(Canvas canvas, Rect field) {
  final w = field.width;
  final center = field.bottomLeft + Offset(w * 0.2, -w * 0.2);
  final star = Path();
  for (var i = 0; i < 10; i++) {
    final angle = -math.pi / 2 + i * math.pi / 5;
    final far = w * (i.isEven ? 0.21 : 0.095);
    final p = center + Offset(math.cos(angle), math.sin(angle)) * far;
    i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
  }
  star.close();
  canvas
    ..drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = math.max(1.5, w * 0.08)
        ..color = Colors.black87,
    )
    ..drawPath(star, Paint()..color = const Color(0xFFFFD166));
}

void _paintTown(Canvas canvas, Color color, Rect field) {
  final w = field.width;
  final area = field.deflate(w * 0.05);
  final shape = RRect.fromRectAndRadius(area, Radius.circular(w * 0.14));
  if (w > 14) {
    canvas.drawRRect(
      shape.shift(Offset(w * 0.02, w * 0.05)),
      Paint()..color = const Color(0x66000000),
    );
  }
  canvas
    ..drawRRect(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, [
          _lighter(color, 0.16),
          _darker(color, 0.18),
        ]),
    )
    ..drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, w * 0.045)
        ..color = _darker(color, 0.62),
    );
}

void paintCity(
  Canvas canvas,
  Color color,
  Rect field, {
  int? player,
  CitySize size = CitySize.normal,
}) {
  final area = field.deflate(field.width * 0.05);
  _paintTown(canvas, color, field);

  final s = area.width / 24;
  canvas
    ..save()
    ..translate(area.left, area.top)
    ..scale(s);
  final front = Paint()..color = paper;
  final side = Paint()..color = const Color(0xFFC3B794);
  final roof = Paint()..color = _darker(color, 0.45);
  final window = Paint()..color = _darker(color, 0.35);
  for (final (l, t, r, d) in _houses[size]!) {
    const ground = 20.4;
    canvas
      ..drawRect(Rect.fromLTRB(l, t, r, ground), front)
      ..drawPath(
        Path()
          ..moveTo(r, t)
          ..lineTo(r + d, t - d * 0.7)
          ..lineTo(r + d, ground)
          ..lineTo(r, ground)
          ..close(),
        side,
      )
      ..drawPath(
        Path()
          ..moveTo(l - 0.3, t)
          ..lineTo(l + d, t - d * 0.7 - 0.4)
          ..lineTo(r + d + 0.3, t - d * 0.7 - 0.4)
          ..lineTo(r + 0.2, t + 0.3)
          ..lineTo(l - 0.3, t + 0.3)
          ..close(),
        roof,
      );
    if (s < 0.9) continue;
    for (var y = t + 1.4; y < ground - 1.6; y += 2.4) {
      for (var x = l + 0.8; x < r - 0.8; x += 1.6) {
        canvas.drawRect(Rect.fromLTWH(x, y, 0.8, 1.3), window);
      }
    }
  }
  canvas.restore();
  _cornerSign(canvas, player, area);
}

/// The sign of a player: circle, triangle, square or diamond.
void paintPlayerSign(Canvas canvas, int player, Rect area, Color color) {
  final path = switch (player % 4) {
    0 => Path()..addOval(area.deflate(area.width * 0.04)),
    1 =>
      Path()
        ..moveTo(area.center.dx, area.top)
        ..lineTo(area.right, area.bottom - area.height * 0.06)
        ..lineTo(area.left, area.bottom - area.height * 0.06)
        ..close(),
    2 => Path()..addRect(area.deflate(area.width * 0.09)),
    _ =>
      Path()
        ..moveTo(area.center.dx, area.top - area.height * 0.06)
        ..lineTo(area.right + area.width * 0.06, area.center.dy)
        ..lineTo(area.center.dx, area.bottom + area.height * 0.06)
        ..lineTo(area.left - area.width * 0.06, area.center.dy)
        ..close(),
  };
  canvas.drawPath(path, Paint()..color = color);
}

/// Marks a unit or city with the sign of its owner, if the player likes that.
void _cornerSign(Canvas canvas, int? player, Rect area) {
  if (player == null || !settings[Setting.signs] || area.width < 12) return;
  final w = area.width;
  final center = area.bottomLeft + Offset(w * 0.17, -w * 0.17);
  canvas
    ..drawCircle(center, w * 0.21, Paint()..color = Colors.black)
    ..drawCircle(center, w * 0.18, Paint()..color = Colors.white);
  paintPlayerSign(
    canvas,
    player,
    Rect.fromCircle(center: center, radius: w * 0.11),
    Colors.black,
  );
}

/// The flag of a player, or their sign if the player likes that.
class PlayerFlag extends StatelessWidget {
  const PlayerFlag(
    this.player, {
    super.key,
    this.size = 24,
    this.onDark = false,
  });

  final int player;
  final double size;

  /// Whether what is behind it is always dark.
  final bool onDark;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (_, _) {
      final color = colorOf(player);
      return settings[Setting.signs]
          ? CustomPaint(size: Size.square(size), painter: _SignPainter(player))
          : Icon(
              Icons.flag,
              size: size,
              color: onDark ? Color.lerp(color, Colors.white, 0.3) : color,
            );
    },
  );
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.player);
  final int player;

  @override
  void paint(Canvas canvas, Size size) {
    final area = (Offset.zero & size).deflate(size.width * 0.06);
    final shape = RRect.fromRectAndRadius(
      area,
      Radius.circular(size.width * 0.2),
    );
    final color = colorOf(player);
    canvas
      ..drawRRect(shape, Paint()..color = Colors.black)
      ..drawRRect(shape.deflate(size.width * 0.04), Paint()..color = paper)
      ..drawRRect(shape.deflate(size.width * 0.1), Paint()..color = color);
    paintPlayerSign(
      canvas,
      player,
      Rect.fromCircle(center: area.center, radius: size.width * 0.2),
      onPlayer(color),
    );
  }

  @override
  bool shouldRepaint(_SignPainter old) => old.player != player;
}

class UnitBadge extends StatelessWidget {
  const UnitBadge(
    this.type,
    this.color, {
    super.key,
    this.size = 36,
    this.player,
  });

  final UnitType type;
  final Color color;
  final double size;

  /// Whose sign to show, if it is not obvious.
  final int? player;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _BadgePainter(type, color, player),
  );
}

/// Stands for all units, in the colour of other icons.
class UnitsIcon extends StatelessWidget {
  const UnitsIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _GlyphPainter(UnitType.army, theme.color ?? Colors.black),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.type, this.color);
  final UnitType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      paintGlyph(canvas, type, Offset.zero & size, color);

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.type != type || old.color != color;
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter(this.type, this.color, this.player);
  final UnitType type;
  final Color color;
  final int? player;

  @override
  void paint(Canvas canvas, Size size) => paintUnitBadge(
    canvas,
    type,
    color,
    (Offset.zero & size).deflate(size.width * 0.05),
    player: player,
  );

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.type != type || old.color != color || old.player != player;
}

/// Sandbags in front of a unit.
void paintTrench(Canvas canvas, Rect area) {
  final w = area.width;
  void row(double top, int from, int bags) {
    for (var i = 0; i < bags; i++) {
      final bag = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          area.left + w * (0.06 + 0.11 * from + 0.22 * i),
          area.top + w * top,
          w * 0.21,
          w * 0.12,
        ),
        Radius.circular(w * 0.05),
      );
      canvas
        ..drawRRect(bag, Paint()..color = const Color(0xFFCBB07A))
        ..drawRRect(
          bag,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(0.6, w * 0.02)
            ..color = const Color(0xFF4A3B1E),
        );
    }
  }

  row(0.86, 0, 4);
  row(0.75, 1, 3);
}
