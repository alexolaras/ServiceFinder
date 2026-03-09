import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/provider_filter_entity.dart';

part 'provider_filter_model.g.dart';

@JsonSerializable()
class ProviderFilterModel extends ProviderFilterEntity {
  const ProviderFilterModel({
    @JsonKey(name: 'category_id') super.categoryId,
    @JsonKey(name: 'max_distance_km') super.maxDistanceKm,
    @JsonKey(name: 'min_rating') super.minRating,
    @JsonKey(name: 'available_only') super.availableOnly,
    @JsonKey(name: 'search_query') super.searchQuery,
    super.page,
    @JsonKey(name: 'page_size') super.pageSize,
  });

  factory ProviderFilterModel.fromEntity(ProviderFilterEntity entity) {
    return ProviderFilterModel(
      categoryId: entity.categoryId,
      maxDistanceKm: entity.maxDistanceKm,
      minRating: entity.minRating,
      availableOnly: entity.availableOnly,
      searchQuery: entity.searchQuery,
      page: entity.page,
      pageSize: entity.pageSize,
    );
  }

  factory ProviderFilterModel.fromJson(Map<String, dynamic> json) =>
      _$ProviderFilterModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProviderFilterModelToJson(this);

  /// Returns a map with only non-null entries for use as query parameters.
  Map<String, dynamic> toQueryParameters() {
    final json = toJson();
    json.removeWhere((_, value) => value == null);
    return json.map((key, value) => MapEntry(key, value.toString()));
  }
}
