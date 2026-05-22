import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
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
  final Failure failure;

  const ProviderBookingError({required this.failure});

  @override
  List<Object?> get props => [failure];
}
