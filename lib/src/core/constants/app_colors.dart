import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF2A60FF);
  static const Color secondary = Color(0xFF5A7BFF);
  static const Color background = Color(0xFFF5F6FA);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color success = Color(0xFF00C48C);
  static const Color danger = Color(0xFFFF5757);
  static const Color selectionPurple = Color(0xFFE8D5FF);
  static const Color balanceCardBlue = Color(0xFF2A60FF);
  static const Color balanceCardText = Color(0xFFFFFFFF);
  static const Color disabled = Color(0xFFE2E8F0);

  // New color constants for reference design
  static const Color incomeBackground = Color(0xFFE8F5E9); // Soft pastel green
  static const Color expenseBackground = Color(0xFFFFEBEE); // Soft pastel pink
  static const Color categoryIconBackground = Color(
    0xFFF3F4F6,
  ); // Light grey for category icons
  static const Color inputFieldBackground = Color(
    0xFFF9FAFB,
  ); // Light grey for form fields
  static const Color shadowColor = Color(
    0x1A000000,
  ); // Standardized shadow color (10% opacity black)

  // Gradient colors for primary gradient
  static const Color primaryGradientStart = Color(0xFF2A60FF);
  static const Color primaryGradientMiddle = Color(0xFF3D6EFF);
  static const Color primaryGradientEnd = Color(0xFF4A7AFF);

  // Border color
  static const Color borderColor = Color(0xFFE2E8F0);

  // Category colors for grid
  static const List<Color> categoryColors = [
    Color(0xFF2A60FF), // Blue
    Color(0xFF00C48C), // Green
    Color(0xFFFF5757), // Red
    Color(0xFFFFA500), // Orange
    Color(0xFF9C27B0), // Purple
    Color(0xFFE91E63), // Pink
    Color(0xFF00BCD4), // Cyan
    Color(0xFFFFC107), // Amber
    Color(0xFF4CAF50), // Green
    Color(0xFF2196F3), // Light Blue
    Color(0xFF673AB7), // Deep Purple
    Color(0xFFFF9800), // Deep Orange
  ];
}
