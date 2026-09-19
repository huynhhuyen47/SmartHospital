import 'package:flutter/material.dart';
import '../shared/theme/app_colors.dart';

class AppTheme {
  static const Color primaryColor = AppColors.primary;


  static const String fontFamily = 'BeVietnamPro';

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,


      fontFamily: fontFamily,

      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
      ),


      textTheme: const TextTheme(
        displayLarge:   TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.bold),
        displayMedium:  TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.bold),
        displaySmall:   TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.bold),
        headlineLarge:  TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
        headlineSmall:  TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
        titleLarge:     TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
        titleMedium:    TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500),
        titleSmall:     TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500),
        bodyLarge:      TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.normal),
        bodyMedium:     TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.normal),
        bodySmall:      TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.normal),
        labelLarge:     TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
        labelMedium:    TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500),
        labelSmall:     TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w400),
      ),

      scaffoldBackgroundColor: AppColors.background,

      // AppBar
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // OutlinedButton
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // TextButton
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // TextField
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(fontFamily: fontFamily, color: Colors.grey),
        labelStyle: TextStyle(fontFamily: fontFamily),
      ),

      // Navigation bar phía dưới
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
