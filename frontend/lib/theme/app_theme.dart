import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

// Semua warna Lapakita dikumpulkan di sini.
// Kalau mau ganti warna, cukup ubah di satu tempat ini.
class AppColors {
  static const Color red = Color(0xFF8C1C1C);
  static const Color green = Color(0xFFADCC72);
  static const Color greenTint = Color(0xFFEEF5DC);
  static const Color redTint = Color(0xFFF6E3E3);
  static const Color background = Color(0xFFF6F5EF);
  static const Color ink = Color(0xFF1B2B22);
  static const Color grey = Color(0xFF5A6B60);
  static const Color border = Color(0xFFD5D9CF);
  static const Color disabled = Color(0xFFE7E7E2);
  static const Color olive = Color(0xFF4B6A12);
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      fontFamily: GoogleFonts.poppins().fontFamily,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.red)
          .copyWith(primary: AppColors.red),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
  elevatedButtonTheme: ElevatedButtonThemeData(
  style: ElevatedButton.styleFrom(
  textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
  ),
),
  textButtonTheme: TextButtonThemeData(
  style: TextButton.styleFrom(
  textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
  ),
),
  outlinedButtonTheme: OutlinedButtonThemeData(
  style: OutlinedButton.styleFrom(
  textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
  ),
),
    );
  }
}
