import 'package:flutter/material.dart';

class AppTheme {
  // ── Brand colors ──────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF);      // Indigo-violet
  static const Color secondary = Color(0xFFFF6584);    // Coral-pink
  static const Color accent = Color(0xFF43E97B);       // Mint-green
  static const Color background = Color(0xFFF8F9FE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF0F0F1A);
  static const Color darkSurface = Color(0xFF1A1A2E);

  // ── Emotion colors ────────────────────────────────────────────────────────
  static const Color joy = Color(0xFFFFD166);       // Golden yellow
  static const Color sadness = Color(0xFF457B9D);   // Steel blue
  static const Color anger = Color(0xFFE63946);     // Red
  static const Color neutral = Color(0xFF8D99AE);   // Gray
  static const Color surprise = Color(0xFFFF9F1C);  // Orange
  static const Color fear = Color(0xFF9B5DE5);      // Purple
  static const Color disgust = Color(0xFF4CAF50);   // Green

  static Color emotionColor(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'joy':
      case 'joie':
        return joy;
      case 'sadness':
      case 'tristesse':
        return sadness;
      case 'anger':
      case 'colère':
      case 'colere':
        return anger;
      case 'surprise':
        return surprise;
      case 'fear':
      case 'peur':
        return fear;
      case 'disgust':
      case 'dégoût':
        return disgust;
      default:
        return neutral;
    }
  }

  static String emotionEmoji(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'joy':
      case 'joie':
        return '😄';
      case 'sadness':
      case 'tristesse':
        return '😢';
      case 'anger':
      case 'colère':
      case 'colere':
        return '😠';
      case 'surprise':
        return '😮';
      case 'fear':
      case 'peur':
        return '😨';
      case 'disgust':
      case 'dégoût':
        return '🤢';
      default:
        return '😐';
    }
  }

  // ── Light theme ───────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.light,
        primary: primary,
        secondary: secondary,
        surface: surface,
        background: background,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Color(0xFF1A1A2E),
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE8E8F0), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.all(20),
        hintStyle: const TextStyle(color: Color(0xFFAAAAAA)),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1A1A2E),
          letterSpacing: -1,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1A2E),
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: Color(0xFF444466),
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: Color(0xFF666688),
        ),
      ),
    );
  }

  // ── Dark theme ────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.dark,
        primary: primary,
        secondary: secondary,
        surface: darkSurface,
        background: darkBackground,
      ),
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData( // <── Ajoute "Data" ici
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}