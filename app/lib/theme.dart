import 'package:material_ui/material_ui.dart';

/// One colour per player, distinguishable with common colour blindness.
const playerColors = [
  Color(0xFF2B6FD6),
  Color(0xFFD9541E),
  Color(0xFFB8860B),
  Color(0xFF8E3FA8),
];

const neutralColor = Color(0xFF6B7280);

/// The light tone of old charts, for drawings on coloured ground.
const paper = Color(0xFFF7F0DC);
const navy = Color(0xFF12293B);
const brass = Color(0xFFE2B04A);

Color colorOf(int? player) =>
    player == null ? neutralColor : playerColors[player];

/// How promising an attack is, always shown together with the number.
Color chanceColor(double chance, Brightness background) {
  final dark = background == Brightness.dark;
  if (chance >= 0.6) {
    return dark ? Colors.green.shade300 : Colors.green.shade800;
  }
  if (chance >= 0.4) return dark ? brass : const Color(0xFF8A5A00);
  return dark ? const Color(0xFFFF8A75) : const Color(0xFFB3261E);
}

/// Letters for titles and headings.
TextStyle display(TextStyle? base, {FontWeight weight = FontWeight.w500}) =>
    (base ?? const TextStyle()).copyWith(
      fontFamily: 'Oswald',
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
    );

ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final seeded = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1F5F86),
    brightness: brightness,
  );
  final colors = dark
      ? seeded.copyWith(
          surface: const Color(0xFF0F1C27),
          surfaceContainerLowest: const Color(0xFF0B151E),
          surfaceContainerLow: const Color(0xFF152633),
          surfaceContainer: const Color(0xFF182B3A),
          surfaceContainerHigh: const Color(0xFF1F3546),
          surfaceContainerHighest: const Color(0xFF284153),
        )
      : seeded.copyWith(
          surface: const Color(0xFFFAF6EA),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFF5EFDE),
          surfaceContainer: const Color(0xFFF1EAD6),
          surfaceContainerHigh: const Color(0xFFEBE3CC),
          surfaceContainerHighest: const Color(0xFFE4DBC1),
        );
  final base = ThemeData(colorScheme: colors);
  final text = base.textTheme;
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return base.copyWith(
    textTheme: text.copyWith(
      displayMedium: display(text.displayMedium),
      displaySmall: display(text.displaySmall),
      headlineSmall: display(text.headlineSmall),
      titleLarge: display(text.titleLarge),
      titleMedium: display(text.titleMedium)
          .copyWith(fontSize: 17, letterSpacing: 0.2),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: navy,
      foregroundColor: paper,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: display(text.titleLarge)
          .copyWith(color: paper, fontSize: 21),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: shape),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceContainer,
      shape: shape,
    ),
  );
}
