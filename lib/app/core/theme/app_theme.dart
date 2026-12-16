import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Konfigurasi tema terang dan gelap aplikasi EventKampus
/// menggunakan font Plus Jakarta Sans dan palet Royal Navy & Mint Green.
class AppTheme {
  AppTheme._();

  static const Color _seedColor = Color(0xFF1D39B8);
  static const Color _darkSeedColor = Color(0xFF34D399);

  static ThemeData lightTheme({bool useGoogleFonts = true}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Color(0xFF0F1B4C),
        foregroundColor: Colors.white,
      ),
    );
    if (!useGoogleFonts) return baseTheme;
    return baseTheme.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme),
      primaryTextTheme:
          GoogleFonts.plusJakartaSansTextTheme(baseTheme.primaryTextTheme),
    );
  }

  static ThemeData darkTheme({bool useGoogleFonts = true}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _darkSeedColor,
      brightness: Brightness.dark,
    );
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0B1126),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Color(0xFF0F1B4C),
        foregroundColor: Color(0xFFF8FAFC),
      ),
    );
    if (!useGoogleFonts) return baseTheme;
    return baseTheme.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme),
      primaryTextTheme:
          GoogleFonts.plusJakartaSansTextTheme(baseTheme.primaryTextTheme),
    );
  }
}
