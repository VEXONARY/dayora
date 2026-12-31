import 'package:dayora/core/domain/value_objects/local_date.dart';

/// Abstraction over current time to keep domain logic deterministic/testable.
abstract interface class Clock {
  DateTime now();
  LocalDate today();
}

/// Production clock using the device's local time.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();

  @override
  LocalDate today() => LocalDate.fromDateTime(DateTime.now());
}

/// Test clock with a fixed (mutable) instant.
class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  @override
  LocalDate today() => LocalDate.fromDateTime(_now);

  void setNow(DateTime value) => _now = value;

  void advance(Duration duration) => _now = _now.add(duration);
}
