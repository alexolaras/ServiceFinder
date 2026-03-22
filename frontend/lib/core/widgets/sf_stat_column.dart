import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme/app_colors.dart';

/// Vertical stat display: icon, value, label. Used in trust bar and profile.
class SfStatColumn extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;
  final bool isGlass;

  const SfStatColumn({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor = AppColors.amber,
    this.isGlass = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isGlass ? AppColors.white : AppColors.textPrimary;
    final labelColor =
        isGlass ? AppColors.white.withValues(alpha: 0.7) : AppColors.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: labelColor,
          ),
        ),
      ],
    );
  }
}
