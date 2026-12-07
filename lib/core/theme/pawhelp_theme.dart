import 'package:material_ui/material_ui.dart';

const sage = Color(0xFFE4ECDD);
const cream = Color(0xFFFAF6EE);
const terracotta = Color(0xFFD58B5B);
const forest = Color(0xFF303C34);
const primaryGreen = Color(0xFF55765C);
const deepGreen = Color(0xFF3C5C45);
const paper = Color(0xFFFFFCF7);
const pawLine = Color(0xFFDEDCCD);

final pawHelpTheme = _buildTheme();

ThemeData _buildTheme() {
  final theme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: cream,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      primary: deepGreen,
      onPrimary: Colors.white,
      primaryContainer: sage,
      onPrimaryContainer: forest,
      secondary: terracotta,
      onSecondary: forest,
      surface: paper,
      onSurface: forest,
      outline: const Color(0xFF7D877B),
      outlineVariant: pawLine,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: forest,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: forest,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: pawLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: pawLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: deepGreen, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        side: const BorderSide(color: pawLine),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: pawLine),
      ),
    ),
  );
  final text = theme.textTheme;
  TextStyle? heading(TextStyle? style) => style?.copyWith(
    fontFamily: 'Nunito',
    fontWeight: FontWeight.w800,
    color: forest,
  );
  return theme.copyWith(
    textTheme: text.copyWith(
      displayLarge: heading(text.displayLarge),
      displayMedium: heading(text.displayMedium),
      displaySmall: heading(text.displaySmall),
      headlineLarge: heading(text.headlineLarge),
      headlineMedium: heading(text.headlineMedium),
      headlineSmall: heading(text.headlineSmall),
      titleLarge: heading(text.titleLarge),
      titleMedium: heading(text.titleMedium),
    ),
  );
}
