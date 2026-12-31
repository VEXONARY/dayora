/// Base type for domain events emitted after a successful local write.
abstract class DomainEvent {
  const DomainEvent({required this.occurredAt});

  final DateTime occurredAt;
}

/// Emitted when the logical day changes (app resume / midnight crossing).
final class DayChanged extends DomainEvent {
  const DayChanged({required super.occurredAt, required this.date});

  final String date; // yyyy-MM-dd
}
