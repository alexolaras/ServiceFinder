import 'package:flutter/material.dart';

/// Spacing constants matching the Figma design system.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Border radius constants matching the Figma design system.
class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;    // cards (rounded-2xl)
  static const double xl = 24;    // major containers (rounded-3xl)
  static const double full = 999; // pills, buttons, inputs (rounded-full)
}

/// Shadow presets matching the Figma design system.
class AppShadows {
  const AppShadows._();

  static final List<BoxShadow> card = [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.04),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> elevated = [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.08),
      blurRadius: 30,
      offset: const Offset(0, 8),
    ),
  ];

  static final List<BoxShadow> subtle = [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.02),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];
}
