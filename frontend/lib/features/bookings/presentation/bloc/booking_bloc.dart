import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/booking_signalr_service.dart';
import '../../domain/usecases/cancel_booking_usecase.dart';
import '../../domain/usecases/create_booking_usecase.dart';
import '../../domain/usecases/get_booked_slots_usecase.dart';
import '../../domain/usecases/get_user_bookings_usecase.dart';
import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final CreateBookingUseCase _createBookingUseCase;
  final GetUserBookingsUseCase _getUserBookingsUseCase;
  final CancelBookingUseCase _cancelBookingUseCase;
  final GetBookedSlotsUseCase _getBookedSlotsUseCase;
  final BookingSignalRService _signalRService;
  StreamSubscription? _realtimeSub;

  BookingBloc({
    required CreateBookingUseCase createBookingUseCase,
    required GetUserBookingsUseCase getUserBookingsUseCase,
    required CancelBookingUseCase cancelBookingUseCase,
    required GetBookedSlotsUseCase getBookedSlotsUseCase,
    required BookingSignalRService signalRService,
  })  : _createBookingUseCase = createBookingUseCase,
        _getUserBookingsUseCase = getUserBookingsUseCase,
        _cancelBookingUseCase = cancelBookingUseCase,
        _getBookedSlotsUseCase = getBookedSlotsUseCase,
        _signalRService = signalRService,
        super(const BookingInitial()) {
    on<BookingCreateRequested>(_onCreate);
    on<BookingsFetchRequested>(_onFetch);
    on<BookingCancelRequested>(_onCancel);
    on<BookedSlotsFetchRequested>(_onFetchBookedSlots);
    on<BookingRealtimeReceived>(_onRealtime);

    _realtimeSub = _signalRService.onBookingChanged.listen((event) {
      add(BookingRealtimeReceived(bookingId: event.bookingId));
    });
  }

  Future<void> _onCreate(
    BookingCreateRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    final result = await _createBookingUseCase(
      CreateBookingParams(
        providerId: event.providerId,
        scheduledAt: event.scheduledAt,
        notes: event.notes,
        serviceType: event.serviceType,
        address: event.address,
        price: event.price,
        timeSlot: event.timeSlot,
        latitude: event.latitude,
        longitude: event.longitude,
      ),
    );
    result.fold(
      (failure) => emit(BookingError(
        message: failure.message,
        validationErrors:
            failure is ServerFailure ? failure.validationErrors : null,
      )),
      (booking) => emit(BookingCreated(booking: booking)),
    );
  }

  Future<void> _onFetch(
    BookingsFetchRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    final result = await _getUserBookingsUseCase(const NoParams());
    result.fold(
      (failure) => emit(BookingError(message: failure.message)),
      (bookings) => emit(BookingsLoaded(bookings: bookings)),
    );
  }

  Future<void> _onCancel(
    BookingCancelRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    final result = await _cancelBookingUseCase(event.bookingId);
    result.fold(
      (failure) => emit(BookingError(message: failure.message)),
      (_) => emit(const BookingCancelled()),
    );
  }

  Future<void> _onFetchBookedSlots(
    BookedSlotsFetchRequested event,
    Emitter<BookingState> emit,
  ) async {
    final result = await _getBookedSlotsUseCase(
      GetBookedSlotsParams(providerId: event.providerId, date: event.date),
    );
    result.fold(
      (failure) => emit(BookingError(message: failure.message)),
      (slots) => emit(BookedSlotsLoaded(bookedSlots: slots)),
    );
  }

  Future<void> _onRealtime(
    BookingRealtimeReceived event,
    Emitter<BookingState> emit,
  ) async {
    final result = await _getUserBookingsUseCase(const NoParams());
    result.fold(
      (_) {},
      (bookings) => emit(BookingsLoaded(bookings: bookings)),
    );
  }

  @override
  Future<void> close() {
    _realtimeSub?.cancel();
    return super.close();
  }
}
