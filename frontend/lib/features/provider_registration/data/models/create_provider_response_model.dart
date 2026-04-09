import 'package:json_annotation/json_annotation.dart';

part 'create_provider_response_model.g.dart';

@JsonSerializable()
class CreateProviderResponseModel {
  @JsonKey(name: 'provider_id')
  final String providerId;
  final String name;
  @JsonKey(name: 'category_id')
  final String categoryId;
  final double latitude;
  final double longitude;
  final String? description;
  final String? phone;
  final String? bio;
  final String? specialty;
  final TokensModel tokens;

  const CreateProviderResponseModel({
    required this.providerId,
    required this.name,
    required this.categoryId,
    required this.latitude,
    required this.longitude,
    this.description,
    this.phone,
    this.bio,
    this.specialty,
    required this.tokens,
  });

  factory CreateProviderResponseModel.fromJson(Map<String, dynamic> json) =>
      _$CreateProviderResponseModelFromJson(json);
}

@JsonSerializable()
class TokensModel {
  @JsonKey(name: 'access_token')
  final String accessToken;
  @JsonKey(name: 'refresh_token')
  final String refreshToken;

  const TokensModel({
    required this.accessToken,
    required this.refreshToken,
  });

  factory TokensModel.fromJson(Map<String, dynamic> json) =>
      _$TokensModelFromJson(json);
}
