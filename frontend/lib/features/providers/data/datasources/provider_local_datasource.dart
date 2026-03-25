import 'dart:convert';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/provider_model.dart';

/// Local cache for providers (list, detail, and nearby results).
abstract class ProviderLocalDataSource {
  Future<void> cacheProviders(List<ProviderModel> providers);
  Future<List<ProviderModel>> getCachedProviders();

  Future<void> cacheProviderDetail(ProviderModel provider);
  Future<ProviderModel> getCachedProviderDetail(String id);

  Future<void> cacheNearbyProviders(List<ProviderModel> providers);
  Future<List<ProviderModel>> getCachedNearbyProviders();
}

class ProviderLocalDataSourceImpl implements ProviderLocalDataSource {
  static const _providersKey = 'cached_providers';
  static const _nearbyKey = 'cached_nearby_providers';
  static const _detailKeyPrefix = 'cached_provider_detail_';

  final LocalStorage _localStorage;

  ProviderLocalDataSourceImpl({required LocalStorage localStorage})
      : _localStorage = localStorage;

  // ── Provider list ──────────────────────────────────────────────────────────

  @override
  Future<void> cacheProviders(List<ProviderModel> providers) async {
    final jsonList = providers.map((p) => p.toJson()).toList();
    await _localStorage.setString(_providersKey, json.encode(jsonList));
  }

  @override
  Future<List<ProviderModel>> getCachedProviders() async {
    final jsonString = _localStorage.getString(_providersKey);
    if (jsonString == null) {
      throw const CacheException(message: 'No cached providers found');
    }
    final List<dynamic> data = json.decode(jsonString) as List<dynamic>;
    return data
        .map((e) => ProviderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Provider detail ────────────────────────────────────────────────────────

  @override
  Future<void> cacheProviderDetail(ProviderModel provider) async {
    await _localStorage.setString(
      '$_detailKeyPrefix${provider.id}',
      json.encode(provider.toJson()),
    );
  }

  @override
  Future<ProviderModel> getCachedProviderDetail(String id) async {
    final jsonString = _localStorage.getString('$_detailKeyPrefix$id');
    if (jsonString == null) {
      throw CacheException(message: 'No cached detail for provider $id');
    }
    return ProviderModel.fromJson(
      json.decode(jsonString) as Map<String, dynamic>,
    );
  }

  // ── Nearby providers ───────────────────────────────────────────────────────

  @override
  Future<void> cacheNearbyProviders(List<ProviderModel> providers) async {
    final jsonList = providers.map((p) => p.toJson()).toList();
    await _localStorage.setString(_nearbyKey, json.encode(jsonList));
  }

  @override
  Future<List<ProviderModel>> getCachedNearbyProviders() async {
    final jsonString = _localStorage.getString(_nearbyKey);
    if (jsonString == null) {
      throw const CacheException(message: 'No cached nearby providers found');
    }
    final List<dynamic> data = json.decode(jsonString) as List<dynamic>;
    return data
        .map((e) => ProviderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
