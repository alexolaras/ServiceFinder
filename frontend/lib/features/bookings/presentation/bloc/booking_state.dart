import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/booking_entity.dart';

sealed class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class BookingLoading extends BookingState {
  const BookingLoading();
}

class BookingCreated extends BookingState {
  final BookingEntity booking;

  const BookingCreated({required this.booking});

  @override
  List<Object?> get props => [booking];
}

class BookingsLoaded extends BookingState {
  final List<BookingEntity> bookings;

  const BookingsLoaded({required this.bookings});

  @override
  List<Object?> get props => [bookings];
}

class BookingCancelled extends BookingState {
  const BookingCancelled();
}

class BookedSlotsLoaded extends BookingState {
  final List<String> bookedSlots;

  const BookedSlotsLoaded({required this.bookedSlots});

  @override
  List<Object?> get props => [bookedSlots];
}

class BookingError extends BookingState {
  final Failure failure;
  final Map<String, List<String>>? validationErrors;

  const BookingError({required this.failure, this.validationErrors});

  @override
  List<Object?> get props => [failure, validationErrors];
}
