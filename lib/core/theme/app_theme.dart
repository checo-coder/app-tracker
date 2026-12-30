import 'package:flutter/material.dart';

class AppColors {
  // Evita que alguien instancie esta clase por error
  AppColors._();

  // Fondo y degradado
  static const Color bgDark = Color.fromARGB(255, 0, 0, 0);
  static const Color bgIndigo = Color.fromARGB(255, 68, 80, 173);
  static const Color bgPurple = Color.fromARGB(255, 64, 35, 168);

  // Acentos principales
  static const Color primaryNeon = Color.fromARGB(255, 227, 50, 250);
  static const Color accentLilac = Color.fromARGB(255, 220, 106, 255);

  // Superficies para tarjetas y campos de texto (dark mode)
  static const Color surfaceDark = Color(0xFF1A162B);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;

  // Degradado reutilizable en cualquier pantalla
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgDark, bgIndigo, bgPurple],
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryNeon,
        secondary: AppColors.accentLilac,
        surface: AppColors.surfaceDark,
      ),
      // Estilo global para todos los ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryNeon,
          foregroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      // Estilo global para todos los OutlinedButton
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: Colors.white54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      // Estilo global para los inputs (TextFormField)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accentLilac, width: 2),
        ),
      ),
    );
  }
}