import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SystemClock', () {
    test('returns current local now/today', () {
      const clock = SystemClock();
      final before = DateTime.now();
      final now = clock.now();
      final after = DateTime.now();

      expect(
        now.isAfter(before.subtract(const Duration(seconds: 2))) &&
            now.isBefore(after.add(const Duration(seconds: 2))),
        isTrue,
      );
      expect(clock.today(), LocalDate.fromDateTime(now));
    });
  });

  group('FakeClock', () {
    test('returns fixed now and today', () {
      final fixed = DateTime(2026, 12, 30, 22, 15);
      final clock = FakeClock(fixed);

      expect(clock.now(), fixed);
      expect(clock.today(), LocalDate(2026, 12, 30));
    });

    test('setNow and advance mutate the instant', () {
      final clock = FakeClock(DateTime(2026, 1, 1, 8, 0));
      clock.setNow(DateTime(2026, 1, 2, 9, 0));
      expect(clock.today(), LocalDate(2026, 1, 2));
      expect(clock.now().hour, 9);

      clock.advance(const Duration(days: 1, hours: 2));
      expect(clock.now(), DateTime(2026, 1, 3, 11, 0));
      expect(clock.today(), LocalDate(2026, 1, 3));
    });
  });
}
