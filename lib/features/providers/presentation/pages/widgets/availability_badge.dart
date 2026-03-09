import 'package:flutter/material.dart';
import '../../../../../core/config/theme/app_colors.dart';

/// Small badge indicating a provider's availability status.
class AvailabilityBadge extends StatelessWidget {
  final bool isAvailable;

  const AvailabilityBadge({super.key, required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable
            ? AppColors.success.withValues(alpha: 0.15)
            : AppColors.disabled.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isAvailable ? 'Available' : 'Busy',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isAvailable ? AppColors.success : AppColors.disabled,
        ),
      ),
    );
  }
}
