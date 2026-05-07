import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Backgrounds
  static const background = Color(0xFFF5F0E8);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF0EDE6);

  // Brand purple
  static const primary = Color(0xFF6C5CE7);
  static const primaryLight = Color(0xFF8B7FF0);
  static const primaryDark = Color(0xFF4A3BC7);

  // Calorie card (soft lavender)
  static const calorieBg = Color(0xFFCFC8FF);
  static const calorieText = Color(0xFF3D2FA8);

  // Macro backgrounds
  static const proteinBg = Color(0xFFDBEAFE);
  static const proteinColor = Color(0xFF3B82F6);
  static const carbsBg = Color(0xFFFCE7F3);
  static const carbsColor = Color(0xFFEC4899);
  static const fatBg = Color(0xFFFEF3C7);
  static const fatColor = Color(0xFFF59E0B);
  static const fiberBg = Color(0xFFD1FAE5);
  static const fiberColor = Color(0xFF10B981);

  // Analytics cards
  static const analyticsBlue = Color(0xFFBAD7F5);
  static const analyticsPink = Color(0xFFF5BAD3);

  // BMI colors
  static const bmiUnderweight = Color(0xFF60A5FA);
  static const bmiNormal = Color(0xFF34D399);
  static const bmiOverweight = Color(0xFFFBBF24);
  static const bmiObese = Color(0xFFF87171);

  // Text
  static const textDark = Color(0xFF1C1917);
  static const textMed = Color(0xFF78716C);
  static const textLight = Color(0xFFABA9A5);
  static const textHint = Color(0xFFD6D3D1);

  // Borders & dividers
  static const border = Color(0xFFE7E5E4);
  static const divider = Color(0xFFF5F5F4);

  // Chart
  static const chartLine = Color(0xFF8B7FF0);
  static const chartFill = Color(0xFFEEEBFF);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
          iconTheme: const IconThemeData(color: AppColors.textDark),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceVariant,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          labelStyle: GoogleFonts.poppins(
            color: AppColors.textMed,
            fontSize: 14,
          ),
          hintStyle: GoogleFonts.poppins(
            color: AppColors.textHint,
            fontSize: 14,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );
}

// Shared decoration helpers
BoxDecoration get cardDecoration => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF000000).withAlpha(8),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );

BoxDecoration cardDecorationWith(Color color) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: color.withAlpha(60),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );

