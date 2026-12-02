import 'package:flutter/material.dart';

// Kumpulan warna yang dipakai di seluruh tampilan aplikasi
class AppColors {
  AppColors._();

  static const Color buttermilk = Color(0xFFFFF1B5);
  static const Color pastelBlue = Color(0xFFC1DBE8);
  static const Color oldBurgundy = Color(0xFF43302E);

  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color warmCreamBg = Color(0xFFFAF7F2);
  static const Color backgroundWhite = warmCreamBg;
  static const Color splashBlue = Color(0xFFA8B9E4);

  static const Color buttermilkLight = Color(0xFFFFF9E5);
  static const Color buttermilkDark = Color(0xFFEFE0A2);
  static const Color buttermilkGold = Color(0xFFE29D1C);
  static const Color pastelBlueDark = Color(0xFFA5C6D7);
  static const Color pastelBlueLight = Color(0xFFE4F0F6);
  static const Color pastelBlueAccent = Color(0xFF8BB7CD);

  static const Color textPrimary = oldBurgundy;
  static const Color textSecondary = Color(0xFF6B5856);
  static const Color textMuted = Color(0xFF9E8E8C);
  static const Color borderDark = oldBurgundy;
  static const Color borderSubtle = Color(0xFFE8DFD5);
  static const Color softGray = Color(0xFFF7F4EF);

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

  static const Color vividBlue = Color(0xFF3B6E8C);
  static const Color oldBurgundyLight = Color(0xFF6A4E4B);
  static const Color oldBurgundyDark = Color(0xFF2C1E1D);
  static const Color darkButton = oldBurgundy;
  static const Color amberStar = Color(0xFFF59E0B);
  static const Color greenSuccess = Color(0xFF10B981);
  static const Color coralRed = Color(0xFFE11D48);
}

// Untuk menentukan warna cover buku berdasarkan kategorinya
Color getCategoryColor(int categoryId) {
  switch (categoryId) {
    case 1:
      return const Color(0xFF93C5FD);
    case 2:
      return const Color(0xFFC4B5FD);
    case 3:
      return const Color(0xFF6EE7B7);
    case 4:
      return const Color(0xFFFDBA74);
    case 5:
      return const Color(0xFFFCD34D);
    default:
      return const Color(0xFFCBD5E1);
  }
}

// Untuk membedakan warna background avatar tiap penulis
Color getAuthorAvatarBg(int index) {
  switch (index % 4) {
    case 0:
      return const Color(0xFFFDE68A);
    case 1:
      return const Color(0xFFFBCFE8);
    case 2:
      return const Color(0xFFBFDBFE);
    default:
      return const Color(0xFFA7F3D0);
  }
}
