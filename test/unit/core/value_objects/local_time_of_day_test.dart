import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalTimeOfDay', () {
    test('creates from hour/minute and exposes minutes', () {
      final t = LocalTimeOfDay(9, 5);
      expect(t.hour, 9);
      expect(t.minute, 5);
      expect(t.totalMinutes, 9 * 60 + 5);
      expect(t.formatted, '09:05');
      expect(t.toString(), '09:05');
    });

    test('fromMinutes and parse round-trip', () {
      final fromMinutes = LocalTimeOfDay.fromMinutes(23 * 60 + 59);
      expect(fromMinutes.formatted, '23:59');
      expect(LocalTimeOfDay.parse('23:59'), fromMinutes);
      expect(LocalTimeOfDay.parse('00:00').totalMinutes, 0);
    });

    test('fromDateTime uses local hour/minute', () {
      final dt = DateTime(2026, 1, 1, 18, 30, 45);
      final t = LocalTimeOfDay.fromDateTime(dt);
      expect(t.hour, 18);
      expect(t.minute, 30);
    });

    test('rejects out of range values', () {
      expect(() => LocalTimeOfDay(-1, 0), throwsArgumentError);
      expect(() => LocalTimeOfDay(24, 0), throwsArgumentError);
      expect(() => LocalTimeOfDay(0, 60), throwsArgumentError);
      expect(() => LocalTimeOfDay.fromMinutes(-1), throwsArgumentError);
      expect(() => LocalTimeOfDay.fromMinutes(1440), throwsArgumentError);
      expect(() => LocalTimeOfDay.parse('9:05'), throwsFormatException);
      expect(() => LocalTimeOfDay.parse('24:00'), throwsArgumentError);
    });

    test('comparison and equality', () {
      final a = LocalTimeOfDay(8, 0);
      final b = LocalTimeOfDay(8, 30);
      final a2 = LocalTimeOfDay(8, 0);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a == a2, isTrue);
      expect(a.hashCode, a2.hashCode);
      expect(a.compareTo(b), lessThan(0));
    });
  });
}
