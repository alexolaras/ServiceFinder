import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme/app_colors.dart';
import '../config/theme/app_spacing.dart';

/// Search bar with rounded-full shape, search icon, and optional filter button.
class SfSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final VoidCallback? onFilterTap;
  final VoidCallback? onClear;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction textInputAction;
  final bool hasBlurBackground;

  const SfSearchBar({
    super.key,
    this.controller,
    this.hint = 'Search services...',
    this.onFilterTap,
    this.onClear,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.search,
    this.hasBlurBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: hasBlurBackground
            ? AppColors.white.withValues(alpha: 0.95)
            : AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(
            Icons.search_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: ctrl,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: textInputAction,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          if (onClear != null && ctrl != null)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: ctrl,
              builder: (_, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return GestureDetector(
                  onTap: onClear,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ),
                );
              },
            ),
          if (onFilterTap != null) ...[
            const SizedBox(width: AppSpacing.sm),
            GestureDetector(
              onTap: onFilterTap,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.amber,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: AppColors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ] else
            const SizedBox(width: 16),
        ],
      ),
    );
  }
}
