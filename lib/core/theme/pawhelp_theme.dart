import 'package:material_ui/material_ui.dart';

// Paleta de PawHelp.
const sage = Color(0xFFE4ECDD);
const cream = Color(0xFFFAF6EE);
const terracotta = Color(0xFFD58B5B);
const forest = Color(0xFF303C34);
const primaryGreen = Color(0xFF55765C);
const deepGreen = Color(0xFF3C5C45);
const paper = Color(0xFFFFFCF7);
const pawLine = Color(0xFFDEDCCD);

// Tonos derivados de la misma paleta.
const muted = Color(0xFF5F6B62);
const peach = Color(0xFFF6E3D3);
const terracottaDark = Color(0xFFB8693A);
const forestDeep = Color(0xFF243029);

/// Ancho máximo del contenido en pantallas grandes.
const contentWidth = 1180.0;

final pawHelpTheme = _buildTheme();

ThemeData _buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: primaryGreen,
    primary: deepGreen,
    onPrimary: Colors.white,
    primaryContainer: sage,
    onPrimaryContainer: forest,
    secondary: terracotta,
    onSecondary: forest,
    secondaryContainer: peach,
    onSecondaryContainer: forest,
    surface: paper,
    onSurface: forest,
    onSurfaceVariant: muted,
    outline: const Color(0xFF7D877B),
    outlineVariant: pawLine,
  );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );
  final theme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: cream,
    fontFamily: 'Inter',
    colorScheme: scheme,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: const DividerThemeData(color: pawLine, space: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: forest,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 21,
        fontWeight: FontWeight.w800,
        color: forest,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(color: muted),
      floatingLabelStyle: const TextStyle(color: deepGreen),
      hintStyle: const TextStyle(color: Color(0xFF98A097)),
      prefixIconColor: muted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: pawLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: pawLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: deepGreen, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: rounded,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        foregroundColor: forest,
        side: const BorderSide(color: Color(0xFFC9C7B6)),
        shape: rounded,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: deepGreen,
        shape: rounded,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: sage,
      side: const BorderSide(color: pawLine),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        color: forest,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: pawLine),
      ),
    ),
    listTileTheme: const ListTileThemeData(iconColor: muted),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: sage,
      height: 66,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? forest : muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? deepGreen : muted,
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: pawLine),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: forest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: terracotta,
      foregroundColor: forestDeep,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    badgeTheme: const BadgeThemeData(
      backgroundColor: terracottaDark,
      textColor: Colors.white,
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
      bodyLarge: text.bodyLarge?.copyWith(color: forest, height: 1.55),
      bodyMedium: text.bodyMedium?.copyWith(color: forest, height: 1.5),
      bodySmall: text.bodySmall?.copyWith(color: muted),
      labelMedium: text.labelMedium?.copyWith(color: muted),
    ),
  );
}

/// Primera letra de un nombre o correo para avatares.
String initialsOf(String text) {
  final words = text
      .split(RegExp(r'[\s@._-]+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) return words.first[0].toUpperCase();
  return (words[0][0] + words[1][0]).toUpperCase();
}

/// Texto relativo en español: "hace 5 min", "ayer", "12 nov".
String relativeTime(DateTime? date, {DateTime? now}) {
  if (date == null) return 'Ahora';
  final current = now ?? DateTime.now();
  final diff = current.difference(date);
  if (diff.inMinutes < 1) return 'Ahora';
  if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
  if (diff.inDays == 1) return 'Ayer';
  if (diff.inDays < 7) return 'Hace ${diff.inDays} días';
  const months = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  final label = '${date.day} ${months[date.month - 1]}';
  return date.year == current.year ? label : '$label ${date.year}';
}
