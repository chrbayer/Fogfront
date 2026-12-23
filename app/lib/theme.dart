import 'package:material_ui/material_ui.dart';

/// One colour per player, distinguishable with common colour blindness.
const playerColors = [
  Color(0xFF2B6FD6),
  Color(0xFFD9541E),
  Color(0xFFB8860B),
  Color(0xFF8E3FA8),
];

const neutralColor = Color(0xFF6B7280);

Color colorOf(int? player) =>
    player == null ? neutralColor : playerColors[player];

ThemeData appTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF2F6B8F),
    brightness: brightness,
  ),
);
