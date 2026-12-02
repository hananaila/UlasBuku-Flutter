import 'package:flutter/material.dart';
import 'app_colors.dart';

// Pengaturan tema utama aplikasi
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Inter';

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: AppColors.vividBlue,
      onPrimary: Colors.white,
      primaryContainer: AppColors.pastelBlueGradientStart,
      onPrimaryContainer: AppColors.textPrimary,
      secondary: AppColors.pastelPurpleGradientStart,
      onSecondary: AppColors.textPrimary,
      secondaryContainer: AppColors.softGray,
      onSecondaryContainer: AppColors.textPrimary,
      tertiary: AppColors.amberStar,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.pastelYellowGradientStart,
      onTertiaryContainer: AppColors.textPrimary,
      surface: AppColors.pureWhite,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.softGray,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderDark,
      error: AppColors.coralRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.pureWhite,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.textPrimary,
        selectionHandleColor: AppColors.vividBlue,
        selectionColor: AppColors.vividBlue.withValues(alpha: 0.25),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w400,
          fontSize: 16,
          height: 24 / 16,
          letterSpacing: 0.5,
          color: AppColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w800,
          fontSize: 24,
          height: 32 / 24,
          letterSpacing: -0.5,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: 14,
          height: 20 / 14,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  // Style bawaan untuk kolom input supaya seragam di semua halaman
  static InputDecoration inputDecoration({
    String? hintText,
    String? labelText,
    String? errorText,
    double borderRadius = 16,
    Widget? prefixIcon,
    Widget? suffixIcon,
    EdgeInsetsGeometry? contentPadding,
    TextStyle? hintStyle,
  }) {
    final radius = BorderRadius.circular(borderRadius);
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      errorText: errorText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.softGray,
      hintStyle: hintStyle ??
          const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 14,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      errorStyle: const TextStyle(
        color: AppColors.coralRed,
        fontSize: 11,
      ),
      contentPadding: contentPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.textPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.coralRed, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.coralRed, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1),
      ),
    );
  }
}
