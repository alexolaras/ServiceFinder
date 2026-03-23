import 'package:equatable/equatable.dart';

sealed class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

class BookingCreateRequested extends BookingEvent {
  final String providerId;
  final DateTime scheduledAt;
  final String? notes;

  const BookingCreateRequested({
    required this.providerId,
    required this.scheduledAt,
    this.notes,
  });

  @override
  List<Object?> get props => [providerId, scheduledAt, notes];
}

class BookingsFetchRequested extends BookingEvent {
  const BookingsFetchRequested();
}

class BookingCancelRequested extends BookingEvent {
  final String bookingId;

  const BookingCancelRequested({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}

class BookedSlotsFetchRequested extends BookingEvent {
  final String providerId;
  final DateTime date;

  const BookedSlotsFetchRequested({
    required this.providerId,
    required this.date,
  });

  @override
  List<Object?> get props => [providerId, date];
}
