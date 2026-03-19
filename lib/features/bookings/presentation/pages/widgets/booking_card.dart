import 'package:flutter/material.dart';
import '../../../../../core/config/theme/app_colors.dart';
import '../../../../../core/config/theme/app_spacing.dart';
import '../../../../../core/config/theme/app_text_styles.dart';
import '../../../../../core/widgets/sf_avatar.dart';
import '../../../../../core/widgets/sf_card.dart';
import '../../../../../core/widgets/sf_outlined_button.dart';
import '../../../../../core/widgets/sf_status_badge.dart';
import '../../../domain/entities/booking_entity.dart';

/// Card widget displaying a booking with status, details, and actions.
class BookingCard extends StatelessWidget {
  final BookingEntity booking;

  const BookingCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final isUpcoming = booking.status == BookingStatus.pending ||
        booking.status == BookingStatus.confirmed ||
        booking.status == BookingStatus.inProgress;

    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status + Booking ID
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SfStatusBadge(status: booking.status),
              Text(
                '#${booking.id.substring(0, 8).toUpperCase()}',
                style: AppTextStyles.monoSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Provider info
          Row(
            children: [
              SfAvatar(
                imageUrl: booking.providerAvatarUrl,
                size: 52,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.providerName,
                        style: AppTextStyles.titleMedium),
                    Text(
                      booking.serviceType ?? booking.categoryName,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Details section
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.calendar_today,
                  label:
                      '${booking.scheduledAt.day}/${booking.scheduledAt.month}/${booking.scheduledAt.year}',
                ),
                const SizedBox(height: AppSpacing.sm),
                _DetailRow(
                  icon: Icons.access_time,
                  label: booking.timeSlot ??
                      '${booking.scheduledAt.hour.toString().padLeft(2, '0')}'
                          ':${booking.scheduledAt.minute.toString().padLeft(2, '0')}',
                  isMono: true,
                ),
                if (booking.address != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(
                    icon: Icons.location_on,
                    label: booking.address!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Price + Actions
          Row(
            children: [
              if (booking.price != null)
                Text(
                  '\$${booking.price!.toStringAsFixed(0)}',
                  style: AppTextStyles.monoLarge,
                ),
              const Spacer(),
              if (isUpcoming) ...[
                SfOutlinedButton(
                  text: 'Cancel',
                  color: AppColors.coral,
                  onPressed: () {},
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              SfOutlinedButton(
                text: isUpcoming ? 'View' : 'Rebook',
                color: isUpcoming ? AppColors.navy : AppColors.amber,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isMono;

  const _DetailRow({
    required this.icon,
    required this.label,
    this.isMono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.amber),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: isMono
                ? AppTextStyles.monoSmall
                    .copyWith(color: AppColors.textPrimary)
                : AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
