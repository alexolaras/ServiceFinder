import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../features/bookings/domain/entities/booking_entity.dart';
import '../../l10n/generated/app_localizations.dart';
import '../config/theme/app_colors.dart';

/// Small rounded-full pill showing booking status.
class SfStatusBadge extends StatelessWidget {
  final BookingStatus status;

  const SfStatusBadge({super.key, required this.status});

  Color get _color => switch (status) {
        BookingStatus.pending => AppColors.amber,
        BookingStatus.confirmed => AppColors.amber,
        BookingStatus.inProgress => AppColors.amber,
        BookingStatus.completed => AppColors.emerald,
        BookingStatus.cancelled => AppColors.coral,
      };

  String _label(AppLocalizations l10n) => switch (status) {
        BookingStatus.pending => l10n.booking_status_pending,
        BookingStatus.confirmed => l10n.booking_status_upcoming,
        BookingStatus.inProgress => l10n.booking_status_in_progress,
        BookingStatus.completed => l10n.booking_status_completed,
        BookingStatus.cancelled => l10n.booking_status_cancelled,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _label(l10n),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
