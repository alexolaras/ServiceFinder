import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' hide Cluster, ClusterManager;

import '../../../providers/domain/entities/provider_entity.dart';

/// Wraps [ProviderEntity] so it can participate in the cluster manager's
/// grouping algorithm.
class ProviderClusterItem with ClusterItem {
  final ProviderEntity provider;

  ProviderClusterItem(this.provider);

  @override
  LatLng get location => LatLng(provider.latitude, provider.longitude);
}
