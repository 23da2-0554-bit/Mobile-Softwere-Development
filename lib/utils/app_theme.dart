// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  static const tealDeep   = Color(0xFF0B3D3D);
  static const tealDark   = Color(0xFF0F5252);
  static const tealMid    = Color(0xFF136B6B);
  static const tealNormal = Color(0xFF1A8585);
  static const tealLight  = Color(0xFF22A3A3);
  static const tealBright = Color(0xFF5BBFBF);
  static const tealPale   = Color(0xFFC5ECEC);
  static const tealFaint  = Color(0xFFEEF9F9);

  static const rcDark     = Color(0xFFB85C38);
  static const rcNormal   = Color(0xFFC96A44);
  static const rcMid      = Color(0xFFD98460);
  static const rcPale     = Color(0xFFFBF0EB);
  static const rcFaint    = Color(0xFFFEF8F5);

  static const ivory      = Color(0xFFFAF7F2);
  static const ivoryMid   = Color(0xFFF0EBE0);
  static const ivoryDark  = Color(0xFFE0D5C5);
  static const ivoryDeep  = Color(0xFFC8B89A);

  static const textDark   = Color(0xFF1A2E2E);
  static const textMid    = Color(0xFF3D5E5E);
  static const textLight  = Color(0xFF7A9E9E);
  static const white      = Color(0xFFFFFFFF);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.tealMid,
      primary: AppColors.tealMid,
      secondary: AppColors.rcNormal,
      surface: AppColors.ivory,
    ),
    scaffoldBackgroundColor: AppColors.ivory,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.tealDeep,
      foregroundColor: AppColors.tealPale,
      centerTitle: true,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w700,
        color: AppColors.tealPale, letterSpacing: 2.5,
      ),
      iconTheme: IconThemeData(color: AppColors.tealPale),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.tealMid,
        foregroundColor: AppColors.tealPale,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 15),
        elevation: 0,
        textStyle: const TextStyle(
            fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 13),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.tealDark, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        foregroundColor: AppColors.tealDark,
        textStyle: const TextStyle(
            fontWeight: FontWeight.w700, letterSpacing: 1.5, fontSize: 13),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.ivoryDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.ivoryDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.tealLight, width: 1.5),
      ),
      labelStyle: const TextStyle(
          color: AppColors.textMid, fontWeight: FontWeight.w600),
      prefixIconColor: AppColors.textMid,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.tealDeep,
      selectedItemColor: AppColors.tealPale,
      unselectedItemColor: AppColors.tealBright.withValues(alpha: 0.30),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      unselectedLabelStyle: const TextStyle(fontSize: 10),
    ),
    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 4,
      shadowColor: AppColors.tealDeep.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.ivoryDark, width: 0.5),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.tealDark,
      contentTextStyle: TextStyle(color: AppColors.tealPale, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10))),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
