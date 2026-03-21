import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static bool isDarkMode = false;

  // Primary
  static Color get primary => const Color(0xFF6C63FF);
  static Color get primaryLight => const Color(0xFF9D97FF);
  static Color get primaryDark => const Color(0xFF4A42E8);

  // Secondary
  static Color get secondary => const Color(0xFF00C9A7);
  static Color get secondaryLight => const Color(0xFF5EEAD4);
  static Color get secondaryDark => const Color(0xFF00A388);

  // Accent
  static Color get accent => isDarkMode ? const Color(0xFFFF8B8B) : const Color(0xFFFF6B6B);
  static Color get accentLight => const Color(0xFFFF9E9E);

  // Background
  static Color get background => isDarkMode ? const Color(0xFF1A1D26) : const Color(0xFFF8F9FE);
  static Color get surface => isDarkMode ? const Color(0xFF242A38) : const Color(0xFFFFFFFF);
  static Color get surfaceVariant => isDarkMode ? const Color(0xFF2D3548) : const Color(0xFFF1F3F8);

  // Text
  static Color get textPrimary => isDarkMode ? const Color(0xFFF3F4F6) : const Color(0xFF1A1D26);
  static Color get textSecondary => isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  static Color get textHint => isDarkMode ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);
  static Color get textOnPrimary => const Color(0xFFFFFFFF);

  // Status
  static Color get success => const Color(0xFF22C55E);
  static Color get warning => const Color(0xFFFBBF24);
  static Color get error => const Color(0xFFEF4444);
  static Color get info => const Color(0xFF3B82F6);

  // Misc
  static Color get border => isDarkMode ? const Color(0xFF374151) : const Color(0xFFE5E7EB);
  static Color get divider => isDarkMode ? const Color(0xFF2D3548) : const Color(0xFFF3F4F6);
  static Color get shadow => isDarkMode ? const Color(0x66000000) : const Color(0x1A000000);
  static Color get overlay => const Color(0x80000000);
  static Color get shimmerBase => isDarkMode ? const Color(0xFF374151) : const Color(0xFFE0E0E0);
  static Color get shimmerHighlight => isDarkMode ? const Color(0xFF4B5563) : const Color(0xFFF5F5F5);

  // Star rating
  static Color get starFilled => const Color(0xFFFBBF24);
  static Color get starEmpty => isDarkMode ? const Color(0xFF4B5563) : const Color(0xFFD1D5DB);

  // Gradient
  static LinearGradient get primaryGradient => LinearGradient(
    colors: [primary, const Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get cardGradient => const LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
