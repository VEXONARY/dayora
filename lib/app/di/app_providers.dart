import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/events/domain_event_bus.dart';

/// Global singletons for the app shell (no DB wiring until Fase 1).
final clockProvider = Provider<Clock>((ref) => const SystemClock());

final domainEventBusProvider = Provider<DomainEventBus>((ref) {
  final bus = DomainEventBus();
  ref.onDispose(bus.dispose);
  return bus;
});
