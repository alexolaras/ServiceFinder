import 'dart:async';
import 'package:signalr_netcore/signalr_client.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/booking_realtime_event.dart';

class BookingSignalRService {
  final SecureStorage _secureStorage;
  HubConnection? _hubConnection;

  final _eventController =
      StreamController<BookingRealtimeEvent>.broadcast();
  Stream<BookingRealtimeEvent> get onBookingChanged => _eventController.stream;

  bool get isConnected =>
      _hubConnection?.state == HubConnectionState.Connected;

  BookingSignalRService({required SecureStorage secureStorage})
      : _secureStorage = secureStorage;

  Future<void> connect() async {
    if (isConnected) return;

    final token = await _secureStorage.getAccessToken();
    if (token == null) return;

    const hubUrl = '${AppConfig.baseUrl}/hubs/bookings';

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

    _hubConnection!.on('BookingChanged', _onBookingChanged);

    _hubConnection!.onclose(({error}) {
      AppLogger.warning('Booking SignalR closed: $error');
    });

    _hubConnection!.onreconnected(({connectionId}) {
      AppLogger.warning('Booking SignalR reconnected: $connectionId');
    });

    try {
      await _hubConnection!.start();
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingSignalRService:connect');
    }
  }

  void _onBookingChanged(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) return;

    try {
      final data = arguments[0] as Map<String, dynamic>;
      final event = BookingRealtimeEvent(
        type: BookingRealtimeEvent.parseType(data['type']?.toString()),
        bookingId: data['booking_id']?.toString() ?? '',
        timestamp: DateTime.tryParse(data['timestamp']?.toString() ?? '') ??
            DateTime.now(),
      );
      _eventController.add(event);
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingSignalRService:_onBookingChanged');
    }
  }

  Future<void> disconnect() async {
    try {
      await _hubConnection?.stop();
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingSignalRService:disconnect');
    }
    _hubConnection = null;
  }

  void dispose() {
    disconnect();
    _eventController.close();
  }
}
