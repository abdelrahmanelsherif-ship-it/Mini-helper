import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Palette {
  static const ink = Color(0xFF0F3D47);      // deep teal, text + app bar
  static const ground = Color(0xFFEEF3F2);   // cool grey-green background
  static const surface = Color(0xFFFFFFFF);
  static const muted = Color(0xFF5C7279);
  static const signal = Color(0xFFE8552B);   // only for late / due today

  static const courseColors = [
    Color(0xFF2A7F9E), Color(0xFF7B5EA7), Color(0xFF3E8E5A),
    Color(0xFFC08A1E), Color(0xFFB04A6E), Color(0xFF557A95),
  ];

  static Color forCourse(String name) =>
      courseColors[name.hashCode.abs() % courseColors.length];
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.ink,
      primary: Palette.ink,
      surface: Palette.ground,
    ),
    scaffoldBackgroundColor: Palette.ground,
  );
  return base.copyWith(
    textTheme: GoogleFonts.bricolageGrotesqueTextTheme(base.textTheme)
        .apply(bodyColor: Palette.ink, displayColor: Palette.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.ground,
      foregroundColor: Palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}
