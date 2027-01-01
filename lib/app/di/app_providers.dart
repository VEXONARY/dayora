import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dayora/core/database/app_database.dart';
import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/events/domain_event_bus.dart';

/// Global singletons for the app shell.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

final domainEventBusProvider = Provider<DomainEventBus>((ref) {
  final bus = DomainEventBus();
  ref.onDispose(bus.dispose);
  return bus;
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
