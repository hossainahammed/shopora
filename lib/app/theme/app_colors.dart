import 'package:flutter/material.dart';

/// Semantic color palette for Shopora's design system.
class AppColors {
  AppColors._();

  // Brand & Accents
  static const Color primary = Color(0xFF2B4EFF);
  static const Color primaryDark = Color(0xFF5C7BFF);
  static const Color accent = Color(0xFFFF5A5F);
  static const Color ratingStar = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Light Surfaces
  static const Color lightBackground = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF2F8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Dark Surfaces (used in Stage 2)
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF151E32);
  static const Color darkSurfaceVariant = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF293548);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
}
