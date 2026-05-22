import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/config/theme/app_colors.dart';
import '../../../../../core/config/theme/app_spacing.dart';
import '../../../../../core/config/theme/app_text_styles.dart';
import '../../../../../core/widgets/sf_avatar.dart';
import '../../../../../core/widgets/sf_rating_row.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../../domain/entities/provider_entity.dart';

/// Provider card for list view with avatar, info, border separator, and Book Now button.
class ProviderCard extends StatelessWidget {
  final ProviderEntity provider;
  final VoidCallback onTap;
  final VoidCallback? onBook;
  final VoidCallback? onViewOnMap;
  final VoidCallback? onDirections;

  const ProviderCard({
    super.key,
    required this.provider,
    required this.onTap,
    this.onBook,
    this.onViewOnMap,
    this.onDirections,
  });

  Widget _buildActionRow() {
    final divider = Container(width: 1, height: 32, color: Colors.grey.shade100);
    final bookBtn = _BookNowButton(onPressed: onBook ?? onTap);

    if (onViewOnMap == null && onDirections == null) return bookBtn;

    return Row(
      children: [
        if (onViewOnMap != null) _MapIconButton(onPressed: onViewOnMap!),
        if (onViewOnMap != null && onDirections != null) divider,
        if (onDirections != null) _DirectionsIconButton(onPressed: onDirections!),
        divider,
        Expanded(child: bookBtn),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Main info ──
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SfAvatar(
                    imageUrl: provider.avatarUrl,
                    size: 72,
                    showAvailability: true,
                    isAvailable: provider.isAvailable,
                    showVerified: provider.verified,
                  ),
                  const SizedBox(width: AppSpacing.lg),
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
                          Text(provider.specialty!,
                              style: AppTextStyles.bodySmall),
                        ],
                        const SizedBox(height: AppSpacing.sm),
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
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Separator + Actions ──
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade100, width: 1),
                ),
              ),
              child: _buildActionRow(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _MapIconButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Icon(Icons.map_rounded, size: 18, color: AppColors.amber),
      ),
    );
  }
}

class _DirectionsIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _DirectionsIconButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Icon(Icons.directions_rounded, size: 18, color: AppColors.amber),
      ),
    );
  }
}

class _BookNowButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _BookNowButton({required this.onPressed});

  @override
  State<_BookNowButton> createState() => _BookNowButtonState();
}

class _BookNowButtonState extends State<_BookNowButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: _pressed ? AppColors.amber : Colors.transparent,
        ),
        alignment: Alignment.center,
        child: Text(
          l10n.provider_card_book_now,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _pressed ? AppColors.white : AppColors.amber,
          ),
        ),
      ),
    );
  }
}
