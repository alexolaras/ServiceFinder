import 'package:flutter/material.dart';

/// Centralized color palette matching the Figma design system.
class AppColors {
  const AppColors._();

  // Brand
  static const Color navy = Color(0xFF0F2A4A);
  static const Color amber = Color(0xFFF5A623);
  static const Color offWhite = Color(0xFFF8F6F2);
  static const Color white = Color(0xFFFFFFFF);

  // Semantic
  static const Color emerald = Color(0xFF2ECC8E);
  static const Color coral = Color(0xFFE8635A);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF7A7A9D);

  // Border
  static final Color border = const Color(0xFF0F2A4A).withValues(alpha: 0.1);

  // Gradients
  static const Color amberGradientStart = Color(0xFFF5A623);
  static const Color amberGradientEnd = Color(0xFFF5B744);
  static const Color navyGradientStart = Color(0xFF0F2A4A);
  static const Color navyGradientEnd = Color(0xFF1A3D63);

  // Gradient presets
  static const LinearGradient amberGradient = LinearGradient(
    colors: [amberGradientStart, amberGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient navyGradient = LinearGradient(
    colors: [navyGradientStart, navyGradientEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Semantic aliases
  static const Color primary = navy;
  static const Color accent = amber;
  static const Color background = offWhite;
  static const Color surface = white;
  static const Color error = coral;
  static const Color success = emerald;
  static const Color warning = amber;

  // Misc
  static const Color disabled = Color(0xFFBDBDBD);
  static const Color shimmerBase = Color(0xFFE8E6E2);
  static const Color shimmerHighlight = Color(0xFFF8F6F2);
}
