import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme/app_colors.dart';

/// Compact row showing star icon + rating + optional review count.
class SfRatingRow extends StatelessWidget {
  final double rating;
  final int? reviewCount;
  final double iconSize;
  final double fontSize;

  const SfRatingRow({
    super.key,
    required this.rating,
    this.reviewCount,
    this.iconSize = 16,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: AppColors.amber, size: iconSize),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: GoogleFonts.plusJakartaSans(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: fontSize - 1,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
