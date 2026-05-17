import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/booking_entity.dart';

part 'booking_model.g.dart';

@JsonSerializable()
class BookingModel extends BookingEntity {
  const BookingModel({
    required super.id,
    @JsonKey(name: 'user_id') required super.userId,
    @JsonKey(name: 'provider_id') required super.providerId,
    @JsonKey(name: 'provider_name') required super.providerName,
    @JsonKey(name: 'category_name') required super.categoryName,
    @JsonKey(name: 'scheduled_at') required super.scheduledAt,
    required super.status,
    super.notes,
    @JsonKey(name: 'created_at') required super.createdAt,
    @JsonKey(name: 'provider_avatar_url') super.providerAvatarUrl,
    @JsonKey(name: 'service_type') super.serviceType,
    super.address,
    super.price,
    @JsonKey(name: 'time_slot') super.timeSlot,
    super.latitude,
    super.longitude,
    @JsonKey(name: 'customer_name') super.customerName,
    @JsonKey(name: 'customer_avatar_url') super.customerAvatarUrl,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookingModelToJson(this);
}
