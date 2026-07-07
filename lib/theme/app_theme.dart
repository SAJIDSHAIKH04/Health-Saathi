import 'package:flutter/material.dart';

/// Central theme definition for Health Saathi.
///
/// Design goals: large touch targets, high contrast, calm primary blue,
/// clear red for emergency/critical states — friendly but trustworthy.
class AppTheme {
  AppTheme._();

  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color primaryBlueLight = Color(0xFF5E92F3);
  static const Color emergencyRed = Color(0xFFD32F2F);
  static const Color warningOrange = Color(0xFFEF6C00);
  static const Color safeGreen = Color(0xFF2E7D32);
  static const Color surfaceLight = Color(0xFFF5F8FC);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      primary: primaryBlue,
      error: emergencyRed,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(88, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        bodyLarge: TextStyle(fontSize: 17, height: 1.4),
        bodyMedium: TextStyle(fontSize: 15, height: 1.4),
      ),
      visualDensity: VisualDensity.comfortable,
    );
  }

  /// Color helper for a procedure/medicine severity level.
  static Color severityColor(String severity) {
    switch (severity) {
      case 'critical':
        return emergencyRed;
      case 'high':
        return warningOrange;
      case 'medium':
        return const Color(0xFFF9A825);
      case 'low':
      default:
        return safeGreen;
    }
  }
}
