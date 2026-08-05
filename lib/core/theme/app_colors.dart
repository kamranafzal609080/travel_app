import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primaryBlue = Color(0xFF1294F2);
  static const Color lightBlue = Color(0xFF18A8F5);
  static const Color backgroundLightBlue = Color(0xFFF4FAFF);

  // Text colors
  static const Color darkHeading = Color(0xFF20272B);
  static const Color secondaryGrey = Color(0xFF8C9398);
  static const Color hintGrey = Color(0xFF9DA3A7);
  static const Color blackText = Color(0xFF252B2F);

  // Accent colors
  static const Color orangeAccent = Color(0xFFFFB000);
  static const Color successGreen = Color(0xFF22C875);

  // Neutral colors
  static const Color white = Colors.white;
  static const Color greyBorder = Color(0xFFE1E3E5);
  static const Color darkBorder = Color(0xFF263238);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      lightBlue,
      primaryBlue,
    ],
  );
}
