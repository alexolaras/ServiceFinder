import 'dart:async';

enum AuthBusEvent { forceLogout }

abstract final class AuthEventBus {
  static final _controller = StreamController<AuthBusEvent>.broadcast();

  static Stream<AuthBusEvent> get stream => _controller.stream;

  static void emit(AuthBusEvent event) => _controller.add(event);
}
