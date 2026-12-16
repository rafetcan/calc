import 'package:flutter/material.dart';
import 'color_themes.dart';

class AppTheme {
  static ThemeData light([ColorThemeOption color = ColorThemes.free]) {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: color.primary,
        secondary: Colors.grey.shade200,
        secondaryContainer: color.lightContainer,
        onSecondaryContainer: color.onLightContainer,
        surface: Colors.white,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w400,
          color: Colors.black,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          color: Colors.grey,
        ),
      ),
    );
  }

  static ThemeData dark([ColorThemeOption color = ColorThemes.free]) {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary: color.primary,
        onPrimary: color == ColorThemes.free ? Colors.black : Colors.white,
        secondary: Colors.grey.shade800,
        secondaryContainer: color.darkContainer,
        onSecondaryContainer: Colors.white,
        surface: Colors.grey.shade900,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          color: Colors.grey,
        ),
      ),
    );
  }
}
