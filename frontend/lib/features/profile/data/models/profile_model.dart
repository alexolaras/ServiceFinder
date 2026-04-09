import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/profile_entity.dart';

part 'profile_model.g.dart';

@JsonSerializable()
class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.email,
    super.phone,
    @JsonKey(name: 'avatar_url') super.avatarUrl,
    super.address,
    super.role,
    super.location,
    @JsonKey(name: 'total_bookings') super.totalBookings,
    @JsonKey(name: 'providers_saved') super.providersSaved,
    @JsonKey(name: 'reviews_given') super.reviewsGiven,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileModelToJson(this);
}
