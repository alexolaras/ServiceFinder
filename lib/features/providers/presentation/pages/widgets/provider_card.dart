import 'package:flutter/material.dart';
import '../../../../../core/config/theme/app_colors.dart';
import '../../../../../core/config/theme/app_spacing.dart';
import '../../../../../core/config/theme/app_text_styles.dart';
import '../../../../../core/widgets/sf_avatar.dart';
import '../../../../../core/widgets/sf_card.dart';
import '../../../../../core/widgets/sf_outlined_button.dart';
import '../../../../../core/widgets/sf_rating_row.dart';
import '../../../domain/entities/provider_entity.dart';

/// Provider card for list view with avatar, info, and Book Now button.
class ProviderCard extends StatelessWidget {
  final ProviderEntity provider;
  final VoidCallback onTap;
  final VoidCallback? onBook;

  const ProviderCard({
    super.key,
    required this.provider,
    required this.onTap,
    this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return SfCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          SfAvatar(
            imageUrl: provider.avatarUrl,
            size: 72,
            showAvailability: true,
            isAvailable: provider.isAvailable,
            showVerified: provider.verified,
          ),
          const SizedBox(width: AppSpacing.lg),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.name,
                  style: AppTextStyles.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (provider.specialty != null) ...[
                  const SizedBox(height: 2),
                  Text(provider.specialty!, style: AppTextStyles.bodySmall),
                ],
                const SizedBox(height: AppSpacing.sm),

                // Stats row
                Row(
                  children: [
                    SfRatingRow(rating: provider.rating),
                    const SizedBox(width: AppSpacing.md),
                    if (provider.distanceKm != null) ...[
                      const Icon(Icons.location_on,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 2),
                      Text(
                        '${provider.distanceKm!.toStringAsFixed(1)} km',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                    const Spacer(),
                    Text(
                      provider.priceRangeDisplay,
                      style: AppTextStyles.monoMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Book button
                Align(
                  alignment: Alignment.centerRight,
                  child: SfOutlinedButton(
                    text: 'Book Now',
                    onPressed: onBook ?? onTap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
