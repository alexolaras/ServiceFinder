import 'package:equatable/equatable.dart';

/// Domain entity representing a booking.
class BookingEntity extends Equatable {
  final String id;
  final String userId;
  final String providerId;
  final String providerName;
  final String categoryName;
  final DateTime scheduledAt;
  final BookingStatus status;
  final String? notes;
  final DateTime createdAt;

  const BookingEntity({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.providerName,
    required this.categoryName,
    required this.scheduledAt,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        providerId,
        providerName,
        categoryName,
        scheduledAt,
        status,
        notes,
        createdAt,
      ];
}

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
}
