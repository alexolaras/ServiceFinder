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
  final String? serviceType;
  final String? address;
  final double? price;
  final String? timeSlot;
  final double? latitude;
  final double? longitude;

  const BookingCreateRequested({
    required this.providerId,
    required this.scheduledAt,
    this.notes,
    this.serviceType,
    this.address,
    this.price,
    this.timeSlot,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [
        providerId,
        scheduledAt,
        notes,
        serviceType,
        address,
        price,
        timeSlot,
        latitude,
        longitude,
      ];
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

class BookingRealtimeReceived extends BookingEvent {
  final String bookingId;

  const BookingRealtimeReceived({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}
