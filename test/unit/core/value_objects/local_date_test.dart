import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalDate', () {
    test('creates and formats ISO yyyy-MM-dd', () {
      final date = LocalDate(2026, 3, 5);
      expect(date.iso, '2026-03-05');
      expect(date.toString(), '2026-03-05');
      expect(date.year, 2026);
      expect(date.month, 3);
      expect(date.day, 5);
    });

    test('parse round-trips', () {
      final parsed = LocalDate.parse('2026-12-30');
      expect(parsed, LocalDate(2026, 12, 30));
      expect(parsed.iso, '2026-12-30');
    });

    test('rejects invalid calendar dates', () {
      expect(() => LocalDate(2026, 2, 30), throwsArgumentError);
      expect(() => LocalDate(2026, 13, 1), throwsArgumentError);
      expect(() => LocalDate.parse('2026-2-1'), throwsFormatException);
      expect(() => LocalDate.parse('not-a-date'), throwsFormatException);
    });

    test('fromDateTime uses local calendar components', () {
      final dt = DateTime(2026, 12, 30, 23, 59, 59);
      expect(LocalDate.fromDateTime(dt), LocalDate(2026, 12, 30));
    });

    test('addDays crosses month/year boundaries', () {
      expect(LocalDate(2026, 2, 28).addDays(1), LocalDate(2026, 3, 1));
      expect(LocalDate(2026, 12, 31).addDays(1), LocalDate(2027, 1, 1));
      expect(LocalDate(2026, 3, 1).addDays(-1), LocalDate(2026, 2, 28));
    });

    test('comparison and equality', () {
      final a = LocalDate(2026, 1, 1);
      final b = LocalDate(2026, 1, 2);
      final a2 = LocalDate(2026, 1, 1);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.isSameDay(a2), isTrue);
      expect(a == a2, isTrue);
      expect(a.hashCode, a2.hashCode);
      expect(a.compareTo(b), lessThan(0));
    });

    test('toDateTime is local midnight of that calendar day', () {
      final dt = LocalDate(2026, 6, 15).toDateTime();
      expect(dt.year, 2026);
      expect(dt.month, 6);
      expect(dt.day, 15);
      expect(dt.hour, 0);
      expect(dt.minute, 0);
    });
  });
}
