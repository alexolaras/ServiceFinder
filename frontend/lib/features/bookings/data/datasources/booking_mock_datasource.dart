import '../../../../core/mock_data/mock_bookings.dart';
import '../../../../core/mock_data/mock_providers.dart';
import '../../domain/entities/booking_entity.dart';
import '../models/booking_model.dart';
import 'booking_remote_datasource.dart';

class BookingMockDataSource implements BookingRemoteDataSource {
  // Static in-memory list — survives navigation, resets on app restart
  static final List<BookingModel> _bookings =
      List.from(MockBookings.initial);

  @override
  Future<BookingModel> createBooking({
    required String providerId,
    required DateTime scheduledAt,
    String? notes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final provider =
        MockProviders.all.where((p) => p.id == providerId).firstOrNull;

    final newBooking = BookingModel(
      id: 'book-${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user-001',
      providerId: providerId,
      providerName: provider?.name ?? 'Unknown Provider',
      categoryName: _categoryNameFromId(provider?.categoryId),
      scheduledAt: scheduledAt,
      status: BookingStatus.pending,
      notes: notes,
      createdAt: DateTime.now(),
      providerAvatarUrl: provider?.avatarUrl,
      serviceType: provider?.services.isNotEmpty == true
          ? provider!.services.first.name
          : null,
      address: 'str. Ștefan cel Mare 45, Chișinău',
      price: provider?.priceMin,
      timeSlot:
          '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}',
    );

    _bookings.add(newBooking);
    return newBooking;
  }

  @override
  Future<List<BookingModel>> getUserBookings() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_bookings);
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) return;

    final existing = _bookings[index];
    _bookings[index] = BookingModel(
      id: existing.id,
      userId: existing.userId,
      providerId: existing.providerId,
      providerName: existing.providerName,
      categoryName: existing.categoryName,
      scheduledAt: existing.scheduledAt,
      status: BookingStatus.cancelled,
      notes: existing.notes,
      createdAt: existing.createdAt,
      providerAvatarUrl: existing.providerAvatarUrl,
      serviceType: existing.serviceType,
      address: existing.address,
      price: existing.price,
      timeSlot: existing.timeSlot,
    );
  }

  String _categoryNameFromId(String? categoryId) {
    const map = {
      'cat-001': 'Plumbing',
      'cat-002': 'Electrical',
      'cat-003': 'Cleaning',
      'cat-004': 'Gardening',
      'cat-005': 'Painting',
      'cat-006': 'Carpentry',
      'cat-007': 'Moving',
      'cat-008': 'HVAC',
    };
    return map[categoryId] ?? 'Service';
  }
}
