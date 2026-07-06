import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors_extension.dart';

class AppTheme {
  // Clean, Soft Off-White Light Mode (Updated to match screenshots)
  static const _lightColors = AppColorsExtension(
    background: Color(0xFFF9FAFB), // Background
    surface: Color(0xFFFFFFFF), // Card Surface
    surfaceLight: Color(0xFFFFFFFF),
    primary: Color(0xFF158F43), // Primary Green
    primaryDark: Color(0xFF158F43), // Primary Dark Green
    accent: Color(0xFF158F43), 
    income: Color(0xFF158F43), // Income Green
    expense: Color(0xFFD64545), // Expense Red
    savings: Color(0xFF0284C7), 
    pending: Color(0xFFD97706),
    transfer: Color(0xFF6B7A88),
    textPrimary: Color(0xFF101828), // Main Text
    textSecondary: Color(0xFF6B7A88), // Secondary Text
    textDisabled: Color(0xFF94A3B8),
    border: Color(0xFFE1E7EC), // Border
    divider: Color(0xFFE1E7EC),
    budgetSafe: Color(0xFF158F43),
    budgetCareful: Color(0xFFD97706),
    budgetWarning: Color(0xFFEA580C),
    budgetOverspent: Color(0xFFD64545),
  );

  static ThemeData get lightTheme {
    final base = ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: _lightColors.background,
      primaryColor: _lightColors.primary,
      colorScheme: ColorScheme.light(
        primary: _lightColors.primary,
        secondary: _lightColors.accent,
        surface: _lightColors.surface,
        error: _lightColors.expense,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _lightColors.textPrimary,
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: _lightColors.textPrimary,
        displayColor: _lightColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _lightColors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: _lightColors.textPrimary),
        titleTextStyle: GoogleFonts.manrope(
          color: _lightColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: _lightColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: _lightColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _lightColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      dividerTheme: DividerThemeData(
        color: _lightColors.divider,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _lightColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _lightColors.primary,
          textStyle: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightColors.primary, width: 2),
        ),
        hintStyle: GoogleFonts.manrope(color: _lightColors.textDisabled, fontSize: 16),
      ),
      extensions: [_lightColors],
    );
  }

  static const _darkColors = AppColorsExtension(
    background: Color(0xFF000000), // Pure black
    surface: Color(0xFF111111), // Dark gray card
    surfaceLight: Color(0xFF181818), // Surface variant
    primary: Color(0xFF1FA756),
    primaryDark: Color(0xFF158F43),
    accent: Color(0xFF2ECC71),
    income: Color(0xFF1FA756),
    expense: Color(0xFFEF4444),
    savings: Color(0xFF3B82F6),
    pending: Color(0xFFF59E0B),
    transfer: Color(0xFF3B82F6),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA3A3A3),
    textDisabled: Color(0xFF737373),
    border: Color(0xFF2A2A2A),
    divider: Color(0xFF262626),
    budgetSafe: Color(0xFF1FA756),
    budgetCareful: Color(0xFFF59E0B),
    budgetWarning: Color(0xFFF97316),
    budgetOverspent: Color(0xFFEF4444),
  );

  static ThemeData get darkTheme {
    final base = ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: _darkColors.background,
      primaryColor: _darkColors.primary,
      colorScheme: ColorScheme.dark(
        primary: _darkColors.primary,
        secondary: _darkColors.accent,
        surface: _darkColors.surface,
        error: _darkColors.expense,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _darkColors.textPrimary,
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: _darkColors.textPrimary,
        displayColor: _darkColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _darkColors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: _darkColors.textPrimary),
        titleTextStyle: GoogleFonts.manrope(
          color: _darkColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: _darkColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: _darkColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _darkColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      dividerTheme: DividerThemeData(
        color: _darkColors.divider,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _darkColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _darkColors.primary,
          textStyle: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF333333)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF333333)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _darkColors.primary, width: 2),
        ),
        hintStyle: GoogleFonts.manrope(color: _darkColors.textDisabled, fontSize: 16),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: _darkColors.background,
        selectedItemColor: _darkColors.primary,
        unselectedItemColor: _darkColors.textDisabled,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      extensions: [_darkColors],
    );
  }
}

extension AppThemeExtension on BuildContext {
  AppColorsExtension get colors => Theme.of(this).extension<AppColorsExtension>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;

  TextStyle get amountLarge => GoogleFonts.jetBrainsMono(
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );
  
  TextStyle get amountMedium => GoogleFonts.jetBrainsMono(
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  TextStyle get amountSmall => GoogleFonts.jetBrainsMono(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
}
