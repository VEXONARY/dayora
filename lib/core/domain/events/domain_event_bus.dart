import 'dart:async';

import 'package:dayora/core/domain/events/domain_event.dart';

/// Lightweight in-memory pub/sub bus for domain events.
/// Synchronous, single-process, no persistence (local-first app).
class DomainEventBus {
  DomainEventBus();

  final StreamController<DomainEvent> _controller =
      StreamController<DomainEvent>.broadcast();

  Stream<DomainEvent> get stream => _controller.stream;

  /// Stream filtered to a specific event type.
  Stream<T> on<T extends DomainEvent>() =>
      _controller.stream.where((event) => event is T).cast<T>();

  void publish(DomainEvent event) {
    if (_controller.isClosed) return;
    _controller.add(event);
  }

  Future<void> dispose() => _controller.close();

  bool get isClosed => _controller.isClosed;
}
