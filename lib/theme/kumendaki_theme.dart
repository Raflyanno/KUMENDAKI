import 'package:material_ui/material_ui.dart';

class KumendakiColors {
  // Legacy / existing tokens (kept for backward compatibility)
  static const Color deepPine = Color(0xFF16302B);
  static const Color forestMoss = Color(0xFF1F3D2B);
  static const Color beaconOrange = Color(0xFFE85D2A);
  static const Color phosphorusLime = Color(0xFFA3E635);
  static const Color topoAlabaster = Color(0xFFF6F5F0);
  static const Color warmSand = Color(0xFFEAE6DC);
  static const Color charcoalInk = Color(0xFF1C1F1D);
  static const Color slateMuted = Color(0xFF5F6B64);

  static const Color statusSafe = Color(0xFF22C55E);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusDanger = Color(0xFFEF4444);

  // KUMENDAKI-FIX Panora Dark Design System Tokens
  static const Color canvasDark = Color(0xFF0B0E11);
  static const Color surfaceDark = Color(0xFF13171C);
  static const Color surfaceElevated = Color(0xFF1A2027);
  static const Color borderDark = Color(0xFF232A32);
  static const Color textPrimary = Color(0xFFF3F4F6);
  static const Color textMuted = Color(0xFF8B95A1);
  static const Color trailOpen = Color(0xFF22C55E);
  static const Color weatherAdvisory = Color(0xFFF59E0B);
}

class KumendakiTheme {
  static ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: Colors.white,
        onPrimary: KumendakiColors.canvasDark,
        secondary: KumendakiColors.trailOpen,
        surface: KumendakiColors.surfaceDark,
        onSurface: KumendakiColors.textPrimary,
      ),
      scaffoldBackgroundColor: KumendakiColors.canvasDark,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: KumendakiColors.canvasDark,
        foregroundColor: KumendakiColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: KumendakiColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KumendakiColors.borderDark),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: KumendakiColors.canvasDark,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  static ThemeData get lightTheme => darkTheme;
}