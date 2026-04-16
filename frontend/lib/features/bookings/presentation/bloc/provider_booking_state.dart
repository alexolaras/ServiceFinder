import 'package:equatable/equatable.dart';
import '../../domain/entities/booking_entity.dart';

sealed class ProviderBookingState extends Equatable {
  const ProviderBookingState();

  @override
  List<Object?> get props => [];
}

class ProviderBookingInitial extends ProviderBookingState {
  const ProviderBookingInitial();
}

class ProviderBookingLoading extends ProviderBookingState {
  const ProviderBookingLoading();
}

class ProviderBookingsLoaded extends ProviderBookingState {
  final List<BookingEntity> bookings;

  const ProviderBookingsLoaded({required this.bookings});

  @override
  List<Object?> get props => [bookings];
}

class ProviderBookingError extends ProviderBookingState {
  final String message;

  const ProviderBookingError({required this.message});

  @override
  List<Object?> get props => [message];
}
