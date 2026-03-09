import 'package:flutter/material.dart';
import '../../../domain/entities/booking_entity.dart';

/// Card widget displaying a booking summary.
class BookingCard extends StatelessWidget {
  final BookingEntity booking;

  const BookingCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  booking.providerName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                _StatusChip(status: booking.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              booking.categoryName,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14),
                const SizedBox(width: 4),
                Text(
                  '${booking.scheduledAt.day}/${booking.scheduledAt.month}/${booking.scheduledAt.year}'
                  '  ${booking.scheduledAt.hour.toString().padLeft(2, '0')}'
                  ':${booking.scheduledAt.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final BookingStatus status;

  const _StatusChip({required this.status});

  Color get _color => switch (status) {
        BookingStatus.pending => Colors.orange,
        BookingStatus.confirmed => Colors.blue,
        BookingStatus.inProgress => Colors.indigo,
        BookingStatus.completed => Colors.green,
        BookingStatus.cancelled => Colors.red,
      };

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        status.name,
        style: const TextStyle(fontSize: 11, color: Colors.white),
      ),
      backgroundColor: _color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
