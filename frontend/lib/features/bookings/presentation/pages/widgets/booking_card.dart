import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/config/theme/app_colors.dart';
import '../../../../../core/config/theme/app_spacing.dart';
import '../../../../../core/config/theme/app_text_styles.dart';
import '../../../../../core/widgets/sf_card.dart';
import '../../../../../core/widgets/sf_status_badge.dart';
import '../../../domain/entities/booking_entity.dart';

/// Card widget displaying a booking with status, details, and actions.
class BookingCard extends StatelessWidget {
  final BookingEntity booking;
  final VoidCallback? onCancel;
  final VoidCallback? onViewDetails;
  final VoidCallback? onRebook;

  const BookingCard({
    super.key,
    required this.booking,
    this.onCancel,
    this.onViewDetails,
    this.onRebook,
  });

  String _formatDate(DateTime dt) {
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final wd = weekdays[dt.weekday - 1];
    final mo = months[dt.month - 1];
    return '$wd, $mo ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isUpcoming = booking.status == BookingStatus.pending ||
        booking.status == BookingStatus.confirmed ||
        booking.status == BookingStatus.inProgress;
    final isPast = booking.status == BookingStatus.completed;

    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Status badge + Booking ID ──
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

          // ── Provider info ──
          Row(
            children: [
              _ProviderAvatar(url: booking.providerAvatarUrl, name: booking.providerName),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.providerName, style: AppTextStyles.titleMedium),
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

          // ── Booking details ──
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.calendar_today_rounded,
                  label: _formatDate(booking.scheduledAt),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DetailRow(
                  icon: Icons.access_time_rounded,
                  label: booking.timeSlot ??
                      '${booking.scheduledAt.hour.toString().padLeft(2, '0')}'
                          ':${booking.scheduledAt.minute.toString().padLeft(2, '0')}',
                  isMono: true,
                ),
                if (booking.address != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(
                    icon: Icons.location_on_rounded,
                    label: booking.address!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Price + Actions ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (booking.price != null) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '\$${booking.price!.toStringAsFixed(0)}',
                      style: AppTextStyles.monoLarge,
                    ),
                  ],
                ),
              ],
              const Spacer(),

              // Action buttons
              if (isUpcoming) ...[
                if (booking.status != BookingStatus.inProgress) ...[
                  _SmallOutlineButton(
                    label: 'Cancel',
                    color: AppColors.coral,
                    icon: Icons.close_rounded,
                    onPressed: () => _confirmCancel(context),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                _SmallFilledButton(
                  label: 'View Details',
                  color: AppColors.navy,
                  onPressed: onViewDetails,
                ),
              ] else if (isPast || booking.status == BookingStatus.cancelled) ...[
                _SmallFilledButton(
                  label: 'Rebook',
                  color: AppColors.amber,
                  icon: Icons.replay_rounded,
                  onPressed: onRebook,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: const Text(
          'This will notify the provider that you have cancelled. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onCancel?.call();
    }
  }
}

// ── Provider Avatar ──────────────────────────────────────────────────────────

class _ProviderAvatar extends StatelessWidget {
  final String? url;
  final String name;

  const _ProviderAvatar({this.url, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipOval(
        child: url != null
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (context, e, _) => _Fallback(name: name),
              )
            : _Fallback(name: name),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  final String name;
  const _Fallback({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.amber.withValues(alpha: 0.15),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: AppTextStyles.titleMedium.copyWith(color: AppColors.amber),
        ),
      ),
    );
  }
}

// ── Detail Row ───────────────────────────────────────────────────────────────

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
                ? AppTextStyles.monoSmall.copyWith(color: AppColors.textPrimary)
                : AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ── Small Buttons ────────────────────────────────────────────────────────────

class _SmallOutlineButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final VoidCallback? onPressed;

  const _SmallOutlineButton({
    required this.label,
    required this.color,
    this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.5),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallFilledButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final VoidCallback? onPressed;

  const _SmallFilledButton({
    required this.label,
    required this.color,
    this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: AppColors.white),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
