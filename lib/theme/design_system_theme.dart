import 'package:material_ui/material_ui.dart';

/// Design system colors matching aset/design.html (dark Panora visual fidelity)
class DesignColors {
  static const Color stage = Color(0xFF07090B);
  static const Color canvas = Color(0xFF0B0E11);
  static const Color surface = Color(0xFF13171C);
  static const Color elevated = Color(0xFF191F26);
  static const Color hairline = Color(0x1AFFFFFF);
  static const Color borderStrong = Color(0x29FFFFFF);
  static const Color alpine = Color(0xFFE2E8F0);
  static const Color zinc400 = Color(0xFF94A3B8);
  static const Color zinc500 = Color(0xFF64748B);
  static const Color summit = Color(0xFF34D399);
  static const Color caution = Color(0xFFF59E0B);
  static const Color hazard = Color(0xFFEF4444);
  static const Color glassPillBg = Color(0x6B0F1318);
  static const Color glassCircleBg = Color(0x5C0F1318);
  static const Color glassDockBg = Color(0xD612161B);
}

class DesignTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: DesignColors.stage,
      colorScheme: const ColorScheme.dark(
        surface: DesignColors.surface,
        primary: DesignColors.summit,
        secondary: DesignColors.caution,
        error: DesignColors.hazard,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: DesignColors.alpine, fontSize: 16),
        bodyMedium: TextStyle(color: DesignColors.alpine, fontSize: 14),
        bodySmall: TextStyle(color: DesignColors.zinc400, fontSize: 12),
        titleLarge: TextStyle(
          color: DesignColors.alpine,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          color: DesignColors.alpine,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        labelLarge: TextStyle(
          color: DesignColors.zinc400,
          fontSize: 12,
          fontFamily: 'monospace',
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: DesignColors.stage,
        foregroundColor: DesignColors.alpine,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: DesignColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: DesignColors.borderStrong),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: DesignColors.glassDockBg,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: DesignColors.alpine,
        unselectedItemColor: DesignColors.zinc400,
        elevation: 0,
      ),
    );
  }
}