
import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF1E5FA8);
  static const teal = Color(0xFF2A9D8F);
  static const orange = Color(0xFFE76F51);
  static const background = Color(0xFFF1F5F9);

  static const gradient = LinearGradient(
    colors: [primary, teal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorSchemeSeed: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
  );
}
