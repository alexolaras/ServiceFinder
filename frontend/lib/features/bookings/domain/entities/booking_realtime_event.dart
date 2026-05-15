enum BookingRealtimeType {
  created,
  confirmed,
  inProgress,
  completed,
  cancelledByCustomer,
  cancelledByProvider,
  unknown,
}

class BookingRealtimeEvent {
  final BookingRealtimeType type;
  final String bookingId;
  final DateTime timestamp;

  const BookingRealtimeEvent({
    required this.type,
    required this.bookingId,
    required this.timestamp,
  });

  static BookingRealtimeType parseType(String? raw) => switch (raw) {
        'booking_created' => BookingRealtimeType.created,
        'booking_confirmed' => BookingRealtimeType.confirmed,
        'booking_in_progress' => BookingRealtimeType.inProgress,
        'booking_completed' => BookingRealtimeType.completed,
        'booking_cancelled_by_customer' =>
          BookingRealtimeType.cancelledByCustomer,
        'booking_cancelled_by_provider' =>
          BookingRealtimeType.cancelledByProvider,
        _ => BookingRealtimeType.unknown,
      };
}
