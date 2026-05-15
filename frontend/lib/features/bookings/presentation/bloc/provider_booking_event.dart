import 'package:equatable/equatable.dart';

sealed class ProviderBookingEvent extends Equatable {
  const ProviderBookingEvent();

  @override
  List<Object?> get props => [];
}

class ProviderBookingsFetchRequested extends ProviderBookingEvent {
  const ProviderBookingsFetchRequested();
}

class ProviderBookingConfirmed extends ProviderBookingEvent {
  final String bookingId;

  const ProviderBookingConfirmed(this.bookingId);

  @override
  List<Object?> get props => [bookingId];
}

class ProviderBookingStartedRequested extends ProviderBookingEvent {
  final String bookingId;

  const ProviderBookingStartedRequested(this.bookingId);

  @override
  List<Object?> get props => [bookingId];
}

class ProviderBookingCompleted extends ProviderBookingEvent {
  final String bookingId;

  const ProviderBookingCompleted(this.bookingId);

  @override
  List<Object?> get props => [bookingId];
}

class ProviderBookingCancelled extends ProviderBookingEvent {
  final String bookingId;

  const ProviderBookingCancelled(this.bookingId);

  @override
  List<Object?> get props => [bookingId];
}

class ProviderBookingRealtimeReceived extends ProviderBookingEvent {
  final String bookingId;

  const ProviderBookingRealtimeReceived({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}
