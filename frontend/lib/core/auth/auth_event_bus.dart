import 'dart:async';

enum AuthBusEvent { forceLogout }

/// Lightweight event bus for auth-critical signals (e.g. token refresh failure).
///
/// Static access — no DI needed. Any layer can emit; the UI layer listens
/// in [App] and dispatches the appropriate BLoC event.
abstract final class AuthEventBus {
  static final _controller = StreamController<AuthBusEvent>.broadcast();

  /// Broadcast stream — multiple listeners allowed.
  static Stream<AuthBusEvent> get stream => _controller.stream;

  /// Emit an auth event (e.g. [AuthBusEvent.forceLogout]).
  static void emit(AuthBusEvent event) => _controller.add(event);
}
