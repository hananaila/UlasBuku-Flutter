import 'package:flutter/material.dart';

// =========================================================================
// PALET WARNA RESMI "ULASBUKU" — EDITORIAL COZY & PASTEL
// Buttermilk (#FFF1B5) + Pastel Blue (#C1DBE8) + Old Burgundy (#43302E)
// =========================================================================

class AppColors {
  AppColors._();

  // 1. PALET WARNA INTI
  static const Color buttermilk = Color(0xFFFFF1B5);
  static const Color pastelBlue = Color(0xFFC1DBE8);
  static const Color oldBurgundy = Color(0xFF43302E);

  // Background & Surface
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color warmCreamBg = Color(0xFFFAF7F2);
  static const Color backgroundWhite = warmCreamBg;
  static const Color splashBlue = Color(0xFFA8B9E4);

  // Color Aliases
  static const Color buttermilkLight = Color(0xFFFFF9E5);
  static const Color buttermilkDark = Color(0xFFEFE0A2);
  static const Color buttermilkGold = Color(0xFFE29D1C);
  static const Color pastelBlueDark = Color(0xFFA5C6D7);
  static const Color pastelBlueLight = Color(0xFFE4F0F6);
  static const Color pastelBlueAccent = Color(0xFF8BB7CD);

  // 2. TEXT & BORDER
  static const Color textPrimary = oldBurgundy;
  static const Color textSecondary = Color(0xFF6B5856);
  static const Color textMuted = Color(0xFF9E8E8C);
  static const Color borderDark = oldBurgundy;
  static const Color borderSubtle = Color(0xFFE8DFD5);
  static const Color softGray = Color(0xFFF7F4EF);

  // 3. CUTE PASTEL ACCENTS
  static const Color pastelBlueGradientStart = Color(0xFFC1DBE8);
  static const Color pastelBlueGradientEnd = Color(0xFFA5C6D7);

  static const Color pastelPeachGradientStart = Color(0xFFFFF1B5);
  static const Color pastelPeachGradientEnd = Color(0xFFFDE68A);

  static const Color pastelPurpleGradientStart = Color(0xFFE9D8FD);
  static const Color pastelPurpleGradientEnd = Color(0xFFD6BCFA);

  static const Color pastelGreenGradientStart = Color(0xFFD1FAE5);
  static const Color pastelGreenGradientEnd = Color(0xFFA7F3D0);

  static const Color pastelYellowGradientStart = Color(0xFFFFF1B5);
  static const Color pastelYellowGradientEnd = Color(0xFFFDE68A);

  static const Color pastelPinkGradientStart = Color(0xFFFED7E2);
  static const Color pastelPinkGradientEnd = Color(0xFFFBB6CE);

  // Primary accent & aliases
  static const Color vividBlue = Color(0xFF3B6E8C);
  static const Color oldBurgundyLight = Color(0xFF6A4E4B);
  static const Color oldBurgundyDark = Color(0xFF2C1E1D);
  static const Color darkButton = oldBurgundy;
  static const Color amberStar = Color(0xFFF59E0B);
  static const Color greenSuccess = Color(0xFF10B981);
  static const Color coralRed = Color(0xFFE11D48);
}

// Cover color generator by category ID with cute pastel tones
Color getCategoryColor(int categoryId) {
  switch (categoryId) {
    case 1:
      return const Color(0xFF93C5FD); // Cute Sky Blue (Fantasi)
    case 2:
      return const Color(0xFFC4B5FD); // Cute Lavender (Misteri)
    case 3:
      return const Color(0xFF6EE7B7); // Cute Mint Green (Inspiratif)
    case 4:
      return const Color(0xFFFDBA74); // Cute Warm Peach (Sastra)
    case 5:
      return const Color(0xFFFCD34D); // Cute Pastel Yellow (Non-Fiksi)
    default:
      return const Color(0xFFCBD5E1);
  }
}

// Warna background avatar penulis secara bergantian (cycling)
Color getAuthorAvatarBg(int index) {
  switch (index % 4) {
    case 0:
      return const Color(0xFFFDE68A); // Yellow
    case 1:
      return const Color(0xFFFBCFE8); // Pink
    case 2:
      return const Color(0xFFBFDBFE); // Sky Blue
    default:
      return const Color(0xFFA7F3D0); // Mint
  }
}
