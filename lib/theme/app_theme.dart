import 'package:flutter/material.dart';

class AppColors {
  // Tonos pastel / desaturados
  static const Color beige = Color(0xFFF5F0E8);
  static const Color beigeDark = Color(0xFF2C2822);
  static const Color lightGreen = Color(0xFFA8D5A2);
  static const Color lightGreenDark = Color(0xFF5A8F54);
  static const Color lightBrown = Color(0xFFC4A882);
  static const Color lightBrownDark = Color(0xFF8B7355);
  static const Color lightRed = Color(0xFFF0B0B0);
  static const Color lightRedDark = Color(0xFFB06060);
  static const Color cream = Color(0xFFFFF8F0);
  static const Color creamDark = Color(0xFF1E1B16);
  static const Color textPrimary = Color(0xFF3D3529);
  static const Color textPrimaryDark = Color(0xFFE8E0D0);
  static const Color textSecondary = Color(0xFF8A7E6B);
  static const Color textSecondaryDark = Color(0xFFA09880);
  static const Color surface = Color(0xFFFFFCF5);
  static const Color surfaceDark = Color(0xFF25221C);
  static const Color cardDark = Color(0xFF302C25);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightGreen,
        onPrimary: Color(0xFF1A3A1A),
        secondary: AppColors.lightBrown,
        onSecondary: Color(0xFF3D3529),
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.lightRed,
        onError: Color(0xFF5C2020),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.beige,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lightBrown, width: 0.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBrown),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBrown, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightGreen, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightGreen,
          foregroundColor: const Color(0xFF1A3A1A),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.lightGreen,
        foregroundColor: Color(0xFF1A3A1A),
        elevation: 2,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBrown,
        thickness: 0.3,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.beige,
        labelStyle: const TextStyle(color: AppColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightBrown, width: 0.5),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.beige,
        selectedItemColor: Color(0xFF1A3A1A),
        unselectedItemColor: AppColors.textSecondary,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.creamDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lightGreenDark,
        onPrimary: Color(0xFFE8F0E0),
        secondary: AppColors.lightBrownDark,
        onSecondary: AppColors.textPrimaryDark,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.textPrimaryDark,
        error: AppColors.lightRedDark,
        onError: Color(0xFFF0D0D0),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.beigeDark,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimaryDark,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardDark,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lightBrownDark, width: 0.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBrownDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.lightBrownDark, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.lightGreenDark, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: AppColors.textSecondaryDark),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightGreenDark,
          foregroundColor: const Color(0xFFE8F0E0),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.lightGreenDark,
        foregroundColor: Color(0xFFE8F0E0),
        elevation: 2,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBrownDark,
        thickness: 0.3,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.beigeDark,
        labelStyle: const TextStyle(color: AppColors.textPrimaryDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side:
              const BorderSide(color: AppColors.lightBrownDark, width: 0.5),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.beigeDark,
        selectedItemColor: Color(0xFFE8F0E0),
        unselectedItemColor: AppColors.textSecondaryDark,
      ),
    );
  }
}
