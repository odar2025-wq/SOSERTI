import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color _seedColor = Color(0xFF003366); // Un azul SOSERTI más corporativo

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    ),
    textTheme: GoogleFonts.robotoTextTheme(ThemeData.light().textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: _seedColor,
      foregroundColor: Colors.white,
      titleTextStyle: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.bold),
    ),
    elevatedButtonTheme: _elevatedButtonTheme(_seedColor, Brightness.light),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    ),
    textTheme: GoogleFonts.robotoTextTheme(ThemeData.dark().textTheme),
    appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.bold)),
    elevatedButtonTheme: _elevatedButtonTheme(_seedColor, Brightness.dark),
  );

  static ElevatedButtonThemeData _elevatedButtonTheme(Color seedColor, Brightness brightness) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor:
            brightness == Brightness.light ? Colors.white : Colors.black,
        backgroundColor: brightness == Brightness.light ? seedColor : seedColor.withAlpha(200),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }
}
