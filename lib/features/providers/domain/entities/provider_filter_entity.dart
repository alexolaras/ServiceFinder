import 'package:equatable/equatable.dart';

/// Holds the active filter criteria for searching providers.
class ProviderFilterEntity extends Equatable {
  final String? categoryId;
  final double? maxDistanceKm;
  final double? minRating;
  final bool? availableOnly;
  final String? searchQuery;
  final int page;
  final int pageSize;

  const ProviderFilterEntity({
    this.categoryId,
    this.maxDistanceKm,
    this.minRating,
    this.availableOnly,
    this.searchQuery,
    this.page = 1,
    this.pageSize = 20,
  });

  ProviderFilterEntity copyWith({
    String? categoryId,
    double? maxDistanceKm,
    double? minRating,
    bool? availableOnly,
    String? searchQuery,
    int? page,
    int? pageSize,
  }) {
    return ProviderFilterEntity(
      categoryId: categoryId ?? this.categoryId,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minRating: minRating ?? this.minRating,
      availableOnly: availableOnly ?? this.availableOnly,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  @override
  List<Object?> get props => [
        categoryId,
        maxDistanceKm,
        minRating,
        availableOnly,
        searchQuery,
        page,
        pageSize,
      ];
}
