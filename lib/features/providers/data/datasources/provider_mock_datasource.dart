import 'dart:math';

import '../../../../core/error/exceptions.dart';
import '../../../../core/mock_data/mock_providers.dart';
import '../../domain/entities/provider_filter_entity.dart';
import '../models/provider_model.dart';
import 'provider_remote_datasource.dart';

class ProviderMockDataSource implements ProviderRemoteDataSource {
  @override
  Future<List<ProviderModel>> getProviders(ProviderFilterEntity filter) async {
    await Future.delayed(const Duration(milliseconds: 300));

    var results = List<ProviderModel>.from(MockProviders.all);

    // Filter by category
    if (filter.categoryId != null) {
      results = results
          .where((p) => p.categoryId == filter.categoryId)
          .toList();
    }

    // Filter by availability
    if (filter.availableOnly == true) {
      results = results.where((p) => p.isAvailable).toList();
    }

    // Filter by minimum rating
    if (filter.minRating != null) {
      results = results.where((p) => p.rating >= filter.minRating!).toList();
    }

    // Filter by max distance
    if (filter.maxDistanceKm != null) {
      results = results
          .where((p) => p.distanceKm != null && p.distanceKm! <= filter.maxDistanceKm!)
          .toList();
    }

    // Filter by search query
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      final query = filter.searchQuery!.toLowerCase();
      results = results.where((p) =>
          p.name.toLowerCase().contains(query) ||
          (p.specialty?.toLowerCase().contains(query) ?? false) ||
          (p.bio?.toLowerCase().contains(query) ?? false)).toList();
    }

    // Sort
    results.sort((a, b) => a.rating.compareTo(b.rating) * -1);

    return results;
  }

  @override
  Future<ProviderModel> getProviderDetail(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final provider = MockProviders.all.where((p) => p.id == id).firstOrNull;
    if (provider == null) {
      throw ServerException(message: 'Provider not found: $id');
    }
    return provider;
  }

  @override
  Future<List<ProviderModel>> getNearbyProviders({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? categoryId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));

    var results = List<ProviderModel>.from(MockProviders.all);

    if (categoryId != null) {
      results = results.where((p) => p.categoryId == categoryId).toList();
    }

    // Sort by distance from given coordinates
    results.sort((a, b) {
      final da = _distance(latitude, longitude, a.latitude, a.longitude);
      final db = _distance(latitude, longitude, b.latitude, b.longitude);
      return da.compareTo(db);
    });

    return results.take(6).toList();
  }

  double _distance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * pi / 180;
}
