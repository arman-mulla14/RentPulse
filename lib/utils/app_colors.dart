import 'package:flutter/material.dart';

class AppColors {
  static bool isDarkMode = true;

  // Background Colors
  static Color get background => isDarkMode ? Color(0xFF0F172A) : Color(0xFFF8FAFC); // Slate 900 / Slate 50
  static Color get surface => isDarkMode ? Color(0xFF1E293B) : Color(0xFFFFFFFF); // Slate 800 / White
  static Color get surfaceLight => isDarkMode ? Color(0xFF334155) : Color(0xFFF1F5F9); // Slate 700 / Slate 100

  // Accents
  static Color get neonGreen => Color(0xFF10B981); // Emerald 500
  static Color get neonBlue => Color(0xFF3B82F6); // Blue 500
  static Color get accentPurple => Color(0xFF8B5CF6); // Violet 500
  
  static Color get primary => isDarkMode ? Color(0xFF60A5FA) : Color(0xFF2563EB); // Blue 400 / Blue 600
  static Color get secondary => isDarkMode ? Color(0xFFA78BFA) : Color(0xFF7C3AED); // Violet 400 / Violet 600

  // Text
  static Color get textPrimary => isDarkMode ? Color(0xFFF8FAFC) : Color(0xFF0F172A); // Slate 50 / Slate 900
  static Color get textSecondary => isDarkMode ? Color(0xFF94A3B8) : Color(0xFF64748B); // Slate 400 / Slate 500

  // Status
  static Color get statusPaid => Color(0xFF10B981); // Emerald 500
  static Color get statusDue => Color(0xFFEF4444); // Red 500
  static Color get statusPending => Color(0xFFF59E0B); // Amber 500

  // Gradients
  static LinearGradient get primaryGradient => LinearGradient(
    colors: isDarkMode ? [Color(0xFF60A5FA), Color(0xFFA78BFA)] : [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get cardGradient => LinearGradient(
    colors: isDarkMode ? [Color(0xFF1E293B), Color(0xFF0F172A)] : [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
