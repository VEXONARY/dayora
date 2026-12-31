import 'package:dayora/core/domain/events/domain_event.dart';
import 'package:dayora/core/domain/events/domain_event_bus.dart';
import 'package:flutter_test/flutter_test.dart';

final class _SampleEvent extends DomainEvent {
  const _SampleEvent({required super.occurredAt, required this.value});
  final int value;
}

final class _OtherEvent extends DomainEvent {
  const _OtherEvent({required super.occurredAt});
}

void main() {
  group('DomainEventBus', () {
    test('publishes events to stream subscribers', () async {
      final bus = DomainEventBus();
      final received = <DomainEvent>[];
      final sub = bus.stream.listen(received.add);

      final event = _SampleEvent(occurredAt: DateTime(2026, 1, 1), value: 1);
      bus.publish(event);
      await Future<void>.delayed(Duration.zero);

      expect(received, hasLength(1));
      expect(received.single, same(event));

      await sub.cancel();
      await bus.dispose();
    });

    test('on<T>() filters by event type', () async {
      final bus = DomainEventBus();
      final samples = <_SampleEvent>[];
      final sub = bus.on<_SampleEvent>().listen(samples.add);

      bus.publish(_OtherEvent(occurredAt: DateTime(2026, 1, 1)));
      bus.publish(_SampleEvent(occurredAt: DateTime(2026, 1, 1), value: 7));
      bus.publish(_OtherEvent(occurredAt: DateTime(2026, 1, 2)));
      await Future<void>.delayed(Duration.zero);

      expect(samples, hasLength(1));
      expect(samples.single.value, 7);

      await sub.cancel();
      await bus.dispose();
    });

    test('supports multiple listeners (broadcast)', () async {
      final bus = DomainEventBus();
      final a = <DomainEvent>[];
      final b = <DomainEvent>[];
      final subA = bus.stream.listen(a.add);
      final subB = bus.stream.listen(b.add);

      bus.publish(DayChanged(occurredAt: DateTime(2026, 1, 1), date: '2026-01-01'));
      await Future<void>.delayed(Duration.zero);

      expect(a, hasLength(1));
      expect(b, hasLength(1));
      expect((a.single as DayChanged).date, '2026-01-01');

      await subA.cancel();
      await subB.cancel();
      await bus.dispose();
    });

    test('dispose closes the bus and publish becomes a no-op', () async {
      final bus = DomainEventBus();
      final received = <DomainEvent>[];
      final sub = bus.stream.listen(received.add);

      await bus.dispose();
      expect(bus.isClosed, isTrue);

      // Should not throw after close.
      bus.publish(_SampleEvent(occurredAt: DateTime(2026, 1, 1), value: 99));
      await Future<void>.delayed(Duration.zero);
      expect(received, isEmpty);

      await sub.cancel();
    });
  });
}
