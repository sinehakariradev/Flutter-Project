// lib/utils/constants.dart
import 'package:flutter/material.dart';

class AppConstants {
  // ── API ──────────────────────────────────────────────────────────────────────
  static const String baseUrl = 'http://localhost:3000/api'; // Android emulator
  // For real device: change to your machine's local IP e.g. http://192.168.1.x:3000/api

  // ── Colors ────────────────────────────────────────────────────────────────────
  static const Color primary        = Color(0xFF2E7D32);   // deep green
  static const Color primaryLight   = Color(0xFF4CAF50);   // medium green
  static const Color primaryPale    = Color(0xFFE8F5E9);   // very light green
  static const Color accent         = Color(0xFFFF6B6B);   // coral accent
  static const Color accentYellow   = Color(0xFFFFC107);   // yellow
  static const Color textDark       = Color(0xFF1B1B1B);
  static const Color textGrey       = Color(0xFF757575);
  static const Color textLight      = Color(0xFFBDBDBD);
  static const Color bgLight        = Color(0xFFF5FBF5);
  static const Color white          = Color(0xFFFFFFFF);
  static const Color cardShadow     = Color(0x1A2E7D32);
  static const Color divider        = Color(0xFFE0E0E0);

  // ── Storage keys ──────────────────────────────────────────────────────────────
  static const String keyToken = 'auth_token';
  static const String keyUser  = 'user_data';
}

// ── Theme ─────────────────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData? lightTheme;

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppConstants.primary,
      primary:   AppConstants.primary,
    ),
    scaffoldBackgroundColor: AppConstants.bgLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppConstants.white,
      foregroundColor: AppConstants.textDark,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppConstants.textDark,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: 'Poppins',
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor:    AppConstants.primary,
        foregroundColor:    AppConstants.white,
        minimumSize:        const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
        elevation: 2,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppConstants.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppConstants.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppConstants.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppConstants.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppConstants.accent),
      ),
      hintStyle: const TextStyle(color: AppConstants.textLight, fontFamily: 'Poppins'),
    ),
    cardTheme: CardThemeData(
      color: AppConstants.white,
      elevation: 4,
      shadowColor: AppConstants.cardShadow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppConstants.white,
      selectedItemColor: AppConstants.primary,
      unselectedItemColor: AppConstants.textLight,
      type: BottomNavigationBarType.fixed,
      elevation: 12,
      selectedLabelStyle: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 11),
      unselectedLabelStyle: TextStyle(fontFamily: 'Poppins', fontSize: 11),
    ),
  );
}
