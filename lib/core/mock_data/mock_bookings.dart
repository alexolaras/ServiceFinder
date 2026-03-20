import '../../features/bookings/data/models/booking_model.dart';
import '../../features/bookings/domain/entities/booking_entity.dart';

class MockBookings {
  MockBookings._();

  static final initial = <BookingModel>[
    // ── Upcoming ──────────────────────────────────────────────────────────────
    BookingModel(
      id: 'book-001',
      userId: 'user-001',
      providerId: 'prov-001',
      providerName: 'Ion Munteanu',
      categoryName: 'Plumbing',
      scheduledAt: DateTime.now().add(const Duration(days: 3)),
      status: BookingStatus.confirmed,
      notes: 'Please bring spare washers — the kitchen tap drips.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200&h=200&fit=crop&crop=face',
      serviceType: 'Pipe Repair',
      address: 'str. Ștefan cel Mare 45, Chișinău',
      price: 50.0,
      timeSlot: '10:00',
    ),
    BookingModel(
      id: 'book-002',
      userId: 'user-001',
      providerId: 'prov-004',
      providerName: 'CleanPro Services',
      categoryName: 'Cleaning',
      scheduledAt: DateTime.now().add(const Duration(days: 7)),
      status: BookingStatus.pending,
      notes: null,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=200&h=200&fit=crop&crop=face',
      serviceType: 'Deep Clean',
      address: 'str. Mihai Eminescu 12, Chișinău',
      price: 80.0,
      timeSlot: '09:00',
    ),

    // ── Past ──────────────────────────────────────────────────────────────────
    BookingModel(
      id: 'book-003',
      userId: 'user-001',
      providerId: 'prov-003',
      providerName: 'Dumitru Popescu',
      categoryName: 'Electrical',
      scheduledAt: DateTime.now().subtract(const Duration(days: 14)),
      status: BookingStatus.completed,
      notes: 'Needed two new sockets in home office.',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&h=200&fit=crop&crop=face',
      serviceType: 'Socket Installation',
      address: 'bd. Moscovei 78, Chișinău',
      price: 120.0,
      timeSlot: '14:00',
    ),
    BookingModel(
      id: 'book-004',
      userId: 'user-001',
      providerId: 'prov-005',
      providerName: 'Alina Cojocaru',
      categoryName: 'Cleaning',
      scheduledAt: DateTime.now().subtract(const Duration(days: 30)),
      status: BookingStatus.completed,
      notes: null,
      createdAt: DateTime.now().subtract(const Duration(days: 35)),
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200&h=200&fit=crop&crop=face',
      serviceType: 'Standard Clean',
      address: 'str. Mihai Eminescu 12, Chișinău',
      price: 20.0,
      timeSlot: '11:00',
    ),
    BookingModel(
      id: 'book-005',
      userId: 'user-001',
      providerId: 'prov-008',
      providerName: 'Andrei Moraru',
      categoryName: 'Carpentry',
      scheduledAt: DateTime.now().subtract(const Duration(days: 60)),
      status: BookingStatus.completed,
      notes: 'Build floating shelves in the study.',
      createdAt: DateTime.now().subtract(const Duration(days: 65)),
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1531427186611-ecfd6d936c79?w=200&h=200&fit=crop&crop=face',
      serviceType: 'Custom Shelf Unit',
      address: 'str. Ștefan cel Mare 45, Chișinău',
      price: 150.0,
      timeSlot: '13:00',
    ),

    // ── Cancelled ─────────────────────────────────────────────────────────────
    BookingModel(
      id: 'book-006',
      userId: 'user-001',
      providerId: 'prov-007',
      providerName: 'ColorMaster Studio',
      categoryName: 'Painting',
      scheduledAt: DateTime.now().subtract(const Duration(days: 10)),
      status: BookingStatus.cancelled,
      notes: 'Change of plans.',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop&crop=face',
      serviceType: 'Room Painting',
      address: 'bd. Dacia 5, Chișinău',
      price: 80.0,
      timeSlot: '09:00',
    ),
  ];
}
