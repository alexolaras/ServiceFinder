import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/usecases/get_user_bookings_usecase.dart';
import 'active_booking_tracking_state.dart';

/// Tracks which providers the current user has an active (InProgress) booking
/// with. Exposes [trackedProviderIds] so the map can render a distinct marker
/// style for those providers.
class ActiveBookingTrackingCubit extends Cubit<ActiveBookingTrackingState> {
  final GetUserBookingsUseCase _getUserBookingsUseCase;

  ActiveBookingTrackingCubit({
    required GetUserBookingsUseCase getUserBookingsUseCase,
  })  : _getUserBookingsUseCase = getUserBookingsUseCase,
        super(const ActiveBookingTrackingState());

  Future<void> load() async {
    final result = await _getUserBookingsUseCase(const NoParams());
    result.fold(
      (_) {},
      (bookings) {
        final ids = bookings
            .where((b) => b.status == BookingStatus.inProgress)
            .map((b) => b.providerId)
            .toSet();
        emit(ActiveBookingTrackingState(trackedProviderIds: ids));
      },
    );
  }
}
