import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette (Blue - Matches Register Page)
  static const Color primary = Color(0xFF4361EE); // Primary Blue
  static const Color primaryDark = Color(0xFF3F37C9); // Deep Blue
  static const Color primaryLight = Color(
    0xFF4895EF,
  ); // Lighter Blue (derived/common)

  // Secondary / Accent
  static const Color accent = Color(0xFF4CC9F0); // Light Blue / Cyan

  // Backgrounds
  static const Color background = Color(0xFFF5F7FA); // Light Grey/Blueish White
  static const Color surface = Colors.white;

  // Text
  static const Color textPrimary = Color(0xFF2D3250);
  static const Color textSecondary = Colors.grey;

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4361EE), Color(0xFF3F37C9)],
  );

  static const LinearGradient loginGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4361EE), // Primary Blue
      Color(0xFF3F37C9), // Deep Blue
      Color(0xFF2B2D42), // Dark Shade
    ],
  );
}
