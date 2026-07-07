// lib/utils/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  // ─── EcoLiving Brand Colors ───────────────────────────────────────────────
  static const Color primaryGreen   = Color(0xFF2E7D32);
  static const Color accentGreen    = Color(0xFF4CAF50);
  static const Color lightGreen     = Color(0xFFA5D6A7);
  static const Color bgGreen        = Color(0xFFE8F5E9);
  static const Color cardBg         = Color(0xFFF9FFF9);
  static const Color darkText       = Color(0xFF1B1B1B);
  static const Color greyText       = Color(0xFF555555);
  static const Color borderGreen    = Color(0xFF81C784);
  static const Color orangeAccent   = Color(0xFFFF9800);
  static const Color redAccent      = Color(0xFFE53935);
  static const Color white          = Color(0xFFFFFFFF);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          secondary: accentGreen,
          background: bgGreen,
          surface: white,
        ),
        scaffoldBackgroundColor: bgGreen,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryGreen,
          foregroundColor: white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderGreen),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderGreen),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryGreen, width: 2),
          ),
        ),
      );
}
