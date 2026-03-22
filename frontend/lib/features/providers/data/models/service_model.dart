import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/service_entity.dart';

part 'service_model.g.dart';

@JsonSerializable()
class ServiceModel extends ServiceEntity {
  const ServiceModel({
    required super.id,
    required super.name,
    @JsonKey(name: 'base_price') required super.basePrice,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) =>
      _$ServiceModelFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceModelToJson(this);
}
