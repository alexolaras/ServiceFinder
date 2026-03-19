import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme/app_colors.dart';
import '../../features/bookings/domain/entities/booking_entity.dart';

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

  String get _label => switch (status) {
        BookingStatus.pending => 'Pending',
        BookingStatus.confirmed => 'Upcoming',
        BookingStatus.inProgress => 'In Progress',
        BookingStatus.completed => 'Completed',
        BookingStatus.cancelled => 'Cancelled',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}
