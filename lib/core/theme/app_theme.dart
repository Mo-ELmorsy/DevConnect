import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF24292F), // GitHub dark grey
    scaffoldBackgroundColor: const Color(0xFF0D1117), // GitHub black
    cardColor: const Color(0xFF161B22),
    dividerColor: const Color(0xFF30363D),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF58A6FF), // GitHub blue
      secondary: Color(0xFF238636), // GitHub green
      surface: Color(0xFF161B22),
      background: Color(0xFF0D1117),
      error: Color(0xFFF85149),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFFC9D1D9),
      onBackground: Color(0xFFC9D1D9),
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      bodyLarge: GoogleFonts.inter(color: const Color(0xFFC9D1D9)),
      bodyMedium: GoogleFonts.inter(color: const Color(0xFF8B949E)),
      titleLarge: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF161B22),
      elevation: 0,
      centerTitle: false,
    ),
  );

  static TextStyle codeStyle = GoogleFonts.firaCode(
    fontSize: 14,
    color: const Color(0xFFC9D1D9),
  );
}
