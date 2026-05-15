import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/booking_signalr_service.dart';
import '../../domain/usecases/complete_booking_usecase.dart';
import '../../domain/usecases/confirm_booking_usecase.dart';
import '../../domain/usecases/get_provider_bookings_usecase.dart';
import '../../domain/usecases/mark_booking_in_progress_usecase.dart';
import '../../domain/usecases/provider_cancel_booking_usecase.dart';
import 'provider_booking_event.dart';
import 'provider_booking_state.dart';

class ProviderBookingBloc
    extends Bloc<ProviderBookingEvent, ProviderBookingState> {
  final GetProviderBookingsUseCase _getProviderBookingsUseCase;
  final ConfirmBookingUseCase _confirmBookingUseCase;
  final MarkBookingInProgressUseCase _markBookingInProgressUseCase;
  final CompleteBookingUseCase _completeBookingUseCase;
  final ProviderCancelBookingUseCase _providerCancelBookingUseCase;
  final BookingSignalRService _signalRService;
  StreamSubscription? _realtimeSub;

  ProviderBookingBloc({
    required GetProviderBookingsUseCase getProviderBookingsUseCase,
    required ConfirmBookingUseCase confirmBookingUseCase,
    required MarkBookingInProgressUseCase markBookingInProgressUseCase,
    required CompleteBookingUseCase completeBookingUseCase,
    required ProviderCancelBookingUseCase providerCancelBookingUseCase,
    required BookingSignalRService signalRService,
  })  : _getProviderBookingsUseCase = getProviderBookingsUseCase,
        _confirmBookingUseCase = confirmBookingUseCase,
        _markBookingInProgressUseCase = markBookingInProgressUseCase,
        _completeBookingUseCase = completeBookingUseCase,
        _providerCancelBookingUseCase = providerCancelBookingUseCase,
        _signalRService = signalRService,
        super(const ProviderBookingInitial()) {
    on<ProviderBookingsFetchRequested>(_onFetch);
    on<ProviderBookingConfirmed>(_onConfirm);
    on<ProviderBookingStartedRequested>(_onStart);
    on<ProviderBookingCompleted>(_onComplete);
    on<ProviderBookingCancelled>(_onCancel);
    on<ProviderBookingRealtimeReceived>(_onRealtime);

    _realtimeSub = _signalRService.onBookingChanged.listen((event) {
      add(ProviderBookingRealtimeReceived(bookingId: event.bookingId));
    });
  }

  Future<void> _onFetch(
    ProviderBookingsFetchRequested event,
    Emitter<ProviderBookingState> emit,
  ) async {
    emit(const ProviderBookingLoading());
    final result = await _getProviderBookingsUseCase(const NoParams());
    result.fold(
      (failure) => emit(ProviderBookingError(message: failure.message)),
      (bookings) => emit(ProviderBookingsLoaded(bookings: bookings)),
    );
  }

  Future<void> _runAction(
    String bookingId,
    Future Function(String id) action,
    Emitter<ProviderBookingState> emit,
  ) async {
    emit(const ProviderBookingLoading());
    final result = await action(bookingId);
    await result.fold(
      (failure) async =>
          emit(ProviderBookingError(message: failure.message)),
      (_) async => add(const ProviderBookingsFetchRequested()),
    );
  }

  Future<void> _onConfirm(
    ProviderBookingConfirmed event,
    Emitter<ProviderBookingState> emit,
  ) =>
      _runAction(event.bookingId, _confirmBookingUseCase.call, emit);

  Future<void> _onStart(
    ProviderBookingStartedRequested event,
    Emitter<ProviderBookingState> emit,
  ) =>
      _runAction(event.bookingId, _markBookingInProgressUseCase.call, emit);

  Future<void> _onComplete(
    ProviderBookingCompleted event,
    Emitter<ProviderBookingState> emit,
  ) =>
      _runAction(event.bookingId, _completeBookingUseCase.call, emit);

  Future<void> _onCancel(
    ProviderBookingCancelled event,
    Emitter<ProviderBookingState> emit,
  ) =>
      _runAction(event.bookingId, _providerCancelBookingUseCase.call, emit);

  Future<void> _onRealtime(
    ProviderBookingRealtimeReceived event,
    Emitter<ProviderBookingState> emit,
  ) async {
    final result = await _getProviderBookingsUseCase(const NoParams());
    result.fold(
      (_) {},
      (bookings) => emit(ProviderBookingsLoaded(bookings: bookings)),
    );
  }

  @override
  Future<void> close() {
    _realtimeSub?.cancel();
    return super.close();
  }
}
