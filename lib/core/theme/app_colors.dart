import 'package:flutter/material.dart';

/// Original, clean Teal-Slate & Charcoal palette for LendLedger.
class AppColors {
  AppColors._();

  // Brand & Primary (Original Deep Teal-Slate)
  static const Color primary = Color(0xFF0F766E); // Deep Teal
  static const Color primaryDark = Color(0xFF115E59); // Rich Pine Teal
  static const Color primaryAccent = Color(0xFF0F766E);
  static const Color primaryDarkAccent = Color(
    0xFF2DD4BF,
  ); // Soft Teal (Dark mode)
  static const Color accent = Color(0xFF0F766E);

  // Semantic Financial Colors
  static const Color lent = Color(0xFF047857); // Emerald Green (Receivable)
  static const Color borrowed = Color(0xFFBE123C); // Deep Rose (Payable)
  static const Color warning = Color(0xFFB45309); // Warm Amber (Partial / Due)
  static const Color info = Color(0xFF0369A1); // Clean Ocean Blue
  static const Color settled = Color(0xFF047857);
  static const Color overdue = Color(0xFFBE123C);

  // Neutrals - Light
  static const Color lightBackground = Color(0xFFF7F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFEEF1F4);
  static const Color lightBorder = Color(0xFFE4E7EC);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);
  static const Color lightTextMuted = Color(0xFF9CA3AF);

  // Neutrals - Dark
  static const Color darkBackground = Color(0xFF0B0F13);
  static const Color darkSurface = Color(0xFF141A20);
  static const Color darkSurfaceSubtle = Color(0xFF1E262E);
  static const Color darkBorder = Color(0xFF26303A);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextMuted = Color(0xFF6B7280);
}
