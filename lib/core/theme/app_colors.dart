import 'package:flutter/material.dart';

/// Centralized color palette for SAN3A (no raw Color(0xFF...) inside widgets).
abstract final class AppColors {
  // Brand Emerald Palette
  static const Color primary = Color(0xFF22A97F);
  static const Color primaryDark = Color(0xFF0F6B4F);
  static const Color primaryLight = Color(0xFF5FD3AA);
  static const Color forest = Color(0xFF0D2B22);
  static const Color deepGreen = Color(0xFF044C37);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Secondary Accent (Amber)
  static const Color secondary = Color(0xFFF59E0B);
  static const Color onSecondary = Color(0xFF1A1200);

  // Dark surfaces (Figma signature dark mode)
  static const Color backgroundDark = Color(0xFF0D231C);
  static const Color surfaceDark = Color(0xFF153A30);
  static const Color surfaceVariantDark = Color(0xFF1D4A3D);
  static const Color borderDark = Color(0xFF2A5648);
  static const Color textPrimaryDark = Color(0xFFEAF5F0);
  static const Color textSecondaryDark = Color(0xFF9DB8AE);

  // Light surfaces
  static const Color backgroundLight = Color(0xFFF4F8F6);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFE6F1EC);
  static const Color borderLight = Color(0xFFD5E3DC);
  static const Color textPrimaryLight = Color(0xFF0F2A23);
  static const Color textSecondaryLight = Color(0xFF5B7A6E);

  // Semantic
  static const Color success = Color(0xFF2FBF71);
  static const Color warning = Color(0xFFF5A524);
  static const Color error = Color(0xFFE5484D);
  static const Color info = Color(0xFF3B9EFF);
  static const Color star = Color(0xFFFFC107);

  // Booking status colors
  static const Color statusPending = warning;
  static const Color statusAccepted = info;
  static const Color statusInProgress = Color(0xFF9B7BFF);
  static const Color statusCompleted = success;
  static const Color statusCancelled = error;
}
