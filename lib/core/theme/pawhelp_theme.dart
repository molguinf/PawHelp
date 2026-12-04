import 'package:material_ui/material_ui.dart';

const sage = Color(0xFFE4ECDD);
const cream = Color(0xFFFAF6EE);
const terracotta = Color(0xFFD58B5B);
const forest = Color(0xFF303C34);
const primaryGreen = Color(0xFF55765C);

final pawHelpTheme = _buildTheme();

ThemeData _buildTheme() {
  final theme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: cream,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      primary: primaryGreen,
      onPrimary: Colors.white,
      secondary: terracotta,
      onSecondary: forest,
      surface: cream,
      onSurface: forest,
    ),
  );
  final text = theme.textTheme;
  return theme.copyWith(
    textTheme: text.copyWith(
      displaySmall: text.displaySmall?.copyWith(fontFamily: 'Nunito'),
      headlineMedium: text.headlineMedium?.copyWith(fontFamily: 'Nunito'),
      titleLarge: text.titleLarge?.copyWith(fontFamily: 'Nunito'),
    ),
  );
}
