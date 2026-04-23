import 'package:equatable/equatable.dart';

/// Sentinel used to explicitly clear a nullable field in [copyWith].
const _cleared = Object();

/// Holds the active filter criteria for providers displayed on the map.
///
/// Distinct from `ProviderFilterEntity` because the map uses geospatial
/// constraints (radius, center) rather than paged list filters.
class MapFilterEntity extends Equatable {
  final String? searchQuery;
  final String? categoryId;
  final double radiusKm;

  const MapFilterEntity({
    this.searchQuery,
    this.categoryId,
    required this.radiusKm,
  });

  bool get isGlobalSearch =>
      searchQuery != null && searchQuery!.trim().isNotEmpty;

  bool get hasFilter => isGlobalSearch || categoryId != null;

  MapFilterEntity copyWith({
    Object? searchQuery = _cleared,
    Object? categoryId = _cleared,
    double? radiusKm,
  }) {
    return MapFilterEntity(
      searchQuery: searchQuery == _cleared
          ? this.searchQuery
          : searchQuery as String?,
      categoryId: categoryId == _cleared
          ? this.categoryId
          : categoryId as String?,
      radiusKm: radiusKm ?? this.radiusKm,
    );
  }

  @override
  List<Object?> get props => [searchQuery, categoryId, radiusKm];
}
