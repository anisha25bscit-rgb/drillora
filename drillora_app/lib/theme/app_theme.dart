import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static const Color primary = Color(0xFFD93A1B);
  static const Color primaryDark = Color(0xFF9E2310);
  static const Color background = Color(0xFF0A1324);
  static const Color surface = Color(0xFF12203A);
  static const Color surfaceAlt = Color(0xFF1B2C4B);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFC7D4E8);
  static const Color warning = Color(0xFFFFB300);
  static const Color safe = Color(0xFF2ECC71);

  static ThemeData get theme {
    final ColorScheme colors = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: primary,
      onPrimary: textPrimary,
      primaryContainer: primaryDark,
      onPrimaryContainer: textPrimary,
      secondary: warning,
      onSecondary: background,
      secondaryContainer: const Color(0xFF5A3E00),
      onSecondaryContainer: textPrimary,
      tertiary: safe,
      onTertiary: background,
      tertiaryContainer: const Color(0xFF0E4226),
      onTertiaryContainer: textPrimary,
      error: primary,
      onError: textPrimary,
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest: surfaceAlt,
      onSurfaceVariant: textSecondary,
      outline: textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        surfaceTintColor: surface,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceAlt,
        contentTextStyle: TextStyle(color: textPrimary),
      ),
    );
  }
}
