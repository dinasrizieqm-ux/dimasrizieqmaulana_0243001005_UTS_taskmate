import 'package:flutter/material.dart';

class TaskmateTheme {
  static const ink = Color(0xFF222B36);
  static const muted = Color(0xFF89919B);
  static const line = Color(0xFFE8EBEE);
  static const teal = Color(0xFF139C98);
  static const tealDark = Color(0xFF087F7C);
  static const pink = Color(0xFFFFF0EF);
  static const green = Color(0xFF22A477);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: teal,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: ink,
        ),
        fontFamily: 'Inter',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: ink),
          bodyMedium: TextStyle(color: ink),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: Color(0xFFADB4BA), fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE2E7E9)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: teal, width: 1.3),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE56D70)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE56D70)),
          ),
        ),
      );
}
