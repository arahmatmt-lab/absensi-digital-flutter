import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFF5F6F4);
  static const ink = Color(0xFF1C2230);
  static const inkSoft = Color(0xFF5B6472);
  static const line = Color(0xFFE1E4E0);
  static const brand = Color(0xFF2F5D50);
  static const brandDark = Color(0xFF22453B);
  static const brandSoft = Color(0xFFE4EEEB);
  static const hadir = Color(0xFF2F6E4F);
  static const hadirSoft = Color(0xFFE3F2E8);
  static const sakit = Color(0xFFB8722A);
  static const sakitSoft = Color(0xFFFBEBDC);
  static const izin = Color(0xFF35688E);
  static const izinSoft = Color(0xFFE4EFF6);
  static const danger = Color(0xFFA23B3B);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    primary: AppColors.brand,
    surface: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brand,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.brandSoft,
    ),
  );
}

Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'hadir':
      return AppColors.hadir;
    case 'sakit':
      return AppColors.sakit;
    case 'izin':
      return AppColors.izin;
    default:
      return AppColors.inkSoft;
  }
}

Color statusSoft(String status) {
  switch (status.toLowerCase()) {
    case 'hadir':
      return AppColors.hadirSoft;
    case 'sakit':
      return AppColors.sakitSoft;
    case 'izin':
      return AppColors.izinSoft;
    default:
      return AppColors.line;
  }
}
