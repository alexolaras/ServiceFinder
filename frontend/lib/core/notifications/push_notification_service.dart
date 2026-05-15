import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../network/api_client.dart';
import '../utils/logger.dart';

/// Background isolate entry point. Must be a top-level/static function annotated
/// with @pragma('vm:entry-point').
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Intentionally minimal — Firebase displays the system notification itself.
  // Heavy work here would re-init the whole app. Keep it logging-only.
  AppLogger.info('FCM bg message: ${message.messageId}');
}

typedef NotificationTapHandler = void Function(Map<String, String> data);

class PushNotificationService {
  PushNotificationService({required this.apiClient});

  final ApiClient apiClient;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const _androidChannelId = 'default_channel';
  static const _androidChannelName = 'General notifications';

  String? _currentToken;
  String? _activeConversationId;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;

  NotificationTapHandler? onNotificationTap;

  /// Call once at startup (after Firebase.initializeApp).
  Future<void> init() async {
    await _initLocalNotifications();

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    AppLogger.info('FCM permission: ${settings.authorizationStatus}');

    _foregroundSub = FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    _openedAppSub =
        FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    final initial = await _messaging.getInitialMessage();
    if (initial != null) _onMessageOpenedApp(initial);
  }

  /// Call after successful login. Fetches the device token and posts it to the API.
  Future<void> registerWithBackend() async {
    String? token;
    try {
      token = await _messaging.getToken();
    } catch (e, st) {
      AppLogger.error(e, st,
          'FCM getToken failed — emulator likely missing Google Play Services.');
      return;
    }
    if (token == null || token.isEmpty) {
      AppLogger.warning(
          'FCM token unavailable — emulator may be missing Google Play Services.');
      return;
    }
    _currentToken = token;
    AppLogger.info('FCM token acquired: ${token.substring(0, 16)}…');
    try {
      await _postToken(token);
      AppLogger.info('Device token registered with backend.');
    } catch (e, st) {
      AppLogger.error(e, st,
          'Failed to register device token with backend — push will not deliver.');
      return;
    }

    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = _messaging.onTokenRefresh.listen((newToken) async {
      _currentToken = newToken;
      try {
        await _postToken(newToken);
      } catch (e, st) {
        AppLogger.error(e, st, 'Failed to register refreshed FCM token.');
      }
    });
  }

  /// Call on logout — deletes the token on the server and clears the local FCM token.
  Future<void> unregisterFromBackend() async {
    final token = _currentToken;
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    _currentToken = null;
    try {
      if (token != null) {
        await apiClient.dio.delete('/notifications/device-tokens/$token');
      }
      await _messaging.deleteToken();
    } catch (e, st) {
      AppLogger.error(e, st, 'PushNotificationService.unregisterFromBackend');
    }
  }

  /// Tell the service which conversation (if any) is currently focused, so we
  /// can suppress in-app banner duplicates of messages already arriving via
  /// SignalR. Pass null when the chat page is left.
  void setActiveConversation(String? conversationId) {
    _activeConversationId = conversationId;
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _foregroundSub?.cancel();
    await _openedAppSub?.cancel();
  }

  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _initLocalNotifications() async {
    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const init = InitializationSettings(android: androidInit, iOS: iosInit);
    await _localNotifications.initialize(
      init,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null) return;
        final data = _decodePayload(payload);
        onNotificationTap?.call(data);
      },
    );

    if (Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        _androidChannelId,
        _androidChannelName,
        description: 'Service notifications',
        importance: Importance.high,
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  void _onForegroundMessage(RemoteMessage message) {
    final data = _stringMap(message.data);

    // In-chat dedup: skip foreground banner if the user is already viewing the
    // conversation that this message belongs to (SignalR delivers it live).
    if (data['type'] == 'message' &&
        data['conversation_id'] != null &&
        data['conversation_id'] == _activeConversationId) {
      return;
    }

    final notification = message.notification;
    final title = notification?.title ?? data['title'] ?? 'New notification';
    final body = notification?.body ?? data['body'] ?? '';

    _localNotifications.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannelId,
          _androidChannelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: _encodePayload(data),
    );
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    final data = _stringMap(message.data);
    onNotificationTap?.call(data);
  }

  Future<void> _postToken(String token) async {
    final platform = Platform.isAndroid
        ? 'Android'
        : Platform.isIOS
            ? 'iOS'
            : 'Web';
    await apiClient.dio.post(
      '/notifications/device-tokens',
      data: {'token': token, 'platform': platform},
    );
  }

  // Payload encoding/decoding for the local-notification tap callback.
  // FCM tap is delivered directly via onMessageOpenedApp/getInitialMessage,
  // but flutter_local_notifications only gives us a String payload, so we
  // serialize the data map ourselves.
  static String _encodePayload(Map<String, String> data) =>
      data.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');

  static Map<String, String> _decodePayload(String payload) {
    final result = <String, String>{};
    for (final pair in payload.split('&')) {
      final idx = pair.indexOf('=');
      if (idx <= 0) continue;
      result[pair.substring(0, idx)] = Uri.decodeComponent(pair.substring(idx + 1));
    }
    return result;
  }

  static Map<String, String> _stringMap(Map<String, dynamic> raw) {
    final result = <String, String>{};
    for (final entry in raw.entries) {
      final v = entry.value;
      if (v == null) continue;
      result[entry.key] = v is String ? v : v.toString();
    }
    return result;
  }
}
