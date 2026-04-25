import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Material 3 theme for Stack Jump — cosmic palette with Bungee titles.
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    );
    final cs = base.copyWith(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      tertiary: AppColors.secondary,
      surface: AppColors.background,
      surfaceContainerHigh: AppColors.backgroundAlt,
      surfaceContainerHighest: AppColors.backgroundAlt,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.accent,
      outline: AppColors.accent,
      outlineVariant: AppColors.primary,
      onPrimary: AppColors.text,
    );

    final textTheme = GoogleFonts.bungeeTextTheme().apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        bodyMedium: GoogleFonts.poppins(
          color: AppColors.text,
          fontSize: 14,
        ),
        bodySmall: GoogleFonts.poppins(
          color: AppColors.accent,
          fontSize: 12,
        ),
        titleSmall: GoogleFonts.poppins(
          color: AppColors.text,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        labelLarge: GoogleFonts.bungee(
          color: AppColors.text,
          fontSize: 16,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
