import 'package:material_ui/material_ui.dart';

const sage = Color(0xFFD9E3D3);
const cream = Color(0xFFFFF8EC);
const terracotta = Color(0xFF984A36);
const forest = Color(0xFF233A2D);

final pawHelpTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: cream,
  colorScheme: ColorScheme.fromSeed(
    seedColor: forest,
    primary: forest,
    secondary: terracotta,
    surface: cream,
    onSurface: forest,
  ),
);
