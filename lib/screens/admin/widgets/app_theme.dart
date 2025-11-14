import 'package:flutter/material.dart';

class AppTheme {
  bool isDarkMode;
  Color primaryColor;
  Color cardColor;
  double cardElevation;
  TextStyle cardTextStyle;

  AppTheme({
    this.isDarkMode = false,
    this.primaryColor = Colors.pinkAccent,
    this.cardColor = Colors.white,
    this.cardElevation = 4.0,
    TextStyle? cardTextStyle,
  }) : cardTextStyle = cardTextStyle ??
            const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white);

  // Helper to get dynamic background
  Color get backgroundColor => isDarkMode ? Colors.black : Colors.grey[100]!;

  // Helper to get dynamic text color
  Color get textColor => isDarkMode ? Colors.white : Colors.black;
}

// Singleton instance for global access
final AppTheme appTheme = AppTheme();
