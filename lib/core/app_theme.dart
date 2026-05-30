import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFFE2556B);
  static const Color primaryLight = Color(0xFFFFEEF2);
  static const Color rose = Color(0xFFE78998);
  static const Color bg = Color(0xFFFFFBFA);
  static const Color card = Colors.white;
  static const Color text = Color(0xFF17131A);
  static const Color muted = Color(0xFF8A8188);
  static const Color border = Color(0xFFF1DDE2);
  static const Color success = Color(0xFF20B455);

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: primary, surface: bg),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        foregroundColor: text,
        titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: text,
            fontFamily: 'serif'),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        hintStyle: const TextStyle(color: muted, fontWeight: FontWeight.w500),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: rose, width: 1.2)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: primary, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Colors.redAccent)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Colors.redAccent)),
      ),
    );
  }
}
