import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:signalr_netcore/signalr_client.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/utils/logger.dart';

/// Represents a real-time provider location update received via SignalR.
class ProviderLocationUpdate extends Equatable {
  final String providerId;
  final double latitude;
  final double longitude;

  const ProviderLocationUpdate({
    required this.providerId,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [providerId, latitude, longitude];
}

/// SignalR client for the `/hubs/location` hub.
///
/// Subscribes to real-time provider location broadcasts and allows
/// provider users to send their own location updates.
class LocationSignalRService {
  final SecureStorage _secureStorage;
  HubConnection? _hubConnection;

  final _locationController =
      StreamController<ProviderLocationUpdate>.broadcast();
  Stream<ProviderLocationUpdate> get onProviderLocationUpdated =>
      _locationController.stream;

  bool get isConnected =>
      _hubConnection?.state == HubConnectionState.Connected;

  LocationSignalRService({required SecureStorage secureStorage})
      : _secureStorage = secureStorage;

  Future<void> connect() async {
    if (isConnected) return;

    final token = await _secureStorage.getAccessToken();
    if (token == null) return;

    const hubUrl = '${AppConfig.baseUrl}/hubs/location';

    _hubConnection = HubConnectionBuilder()
        .withUrl(
          hubUrl,
          options: HttpConnectionOptions(
            accessTokenFactory: () async {
              final t = await _secureStorage.getAccessToken();
              return t ?? '';
            },
          ),
        )
        .withAutomaticReconnect()
        .build();

    _hubConnection!.on('ProviderLocationUpdated', _onProviderLocationUpdated);

    _hubConnection!.onclose(({error}) {
      AppLogger.warning('LocationHub connection closed: $error');
    });

    _hubConnection!.onreconnected(({connectionId}) {
      AppLogger.warning('LocationHub reconnected: $connectionId');
    });

    try {
      await _hubConnection!.start();
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:connect');
    }
  }

  void _onProviderLocationUpdated(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) return;

    try {
      final data = arguments[0] as Map<String, dynamic>;
      final update = ProviderLocationUpdate(
        providerId: data['providerId']?.toString() ?? '',
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
      );
      _locationController.add(update);
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:_onProviderLocationUpdated');
    }
  }

  /// Provider-only. Server scopes the broadcast to the provider's active
  /// in-progress booking groups (fine stream).
  Future<void> broadcastLocationUpdate({
    required double latitude,
    required double longitude,
  }) async {
    if (!isConnected) return;
    try {
      await _hubConnection!.invoke(
        'BroadcastLocationUpdate',
        args: [latitude, longitude],
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:broadcastLocationUpdate');
    }
  }

  Future<void> joinBookingTracking(String bookingId) async {
    if (!isConnected) await connect();
    if (!isConnected) return;
    try {
      await _hubConnection!.invoke('JoinBookingTracking', args: [bookingId]);
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:joinBookingTracking');
    }
  }

  Future<void> leaveBookingTracking(String bookingId) async {
    if (!isConnected) return;
    try {
      await _hubConnection!.invoke('LeaveBookingTracking', args: [bookingId]);
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:leaveBookingTracking');
    }
  }

  Future<void> joinTileTracking(String geohash) async {
    if (!isConnected) await connect();
    if (!isConnected) return;
    try {
      await _hubConnection!.invoke('JoinTileTracking', args: [geohash]);
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:joinTileTracking');
    }
  }

  Future<void> leaveTileTracking(String geohash) async {
    if (!isConnected) return;
    try {
      await _hubConnection!.invoke('LeaveTileTracking', args: [geohash]);
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:leaveTileTracking');
    }
  }

  Future<void> disconnect() async {
    try {
      await _hubConnection?.stop();
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationSignalRService:disconnect');
    }
    _hubConnection = null;
  }

  void dispose() {
    disconnect();
    _locationController.close();
  }
}
