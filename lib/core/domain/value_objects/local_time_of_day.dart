/// Local wall-clock time as minutes since midnight (0..1439).
/// Used for optional scheduling and conflict detection; no timezone/UTC.
class LocalTimeOfDay implements Comparable<LocalTimeOfDay> {
  const LocalTimeOfDay._(this.totalMinutes);

  factory LocalTimeOfDay(int hour, int minute) {
    if (hour < 0 || hour > 23) {
      throw ArgumentError.value(hour, 'hour', 'Must be between 0 and 23');
    }
    if (minute < 0 || minute > 59) {
      throw ArgumentError.value(minute, 'minute', 'Must be between 0 and 59');
    }
    return LocalTimeOfDay._(hour * 60 + minute);
  }

  factory LocalTimeOfDay.fromMinutes(int totalMinutes) {
    if (totalMinutes < 0 || totalMinutes > 1439) {
      throw ArgumentError.value(
        totalMinutes,
        'totalMinutes',
        'Must be between 0 and 1439',
      );
    }
    return LocalTimeOfDay._(totalMinutes);
  }

  factory LocalTimeOfDay.parse(String value) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(value);
    if (match == null) {
      throw FormatException('Invalid time format, expected HH:mm', value);
    }
    return LocalTimeOfDay(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
    );
  }

  factory LocalTimeOfDay.fromDateTime(DateTime dt) =>
      LocalTimeOfDay(dt.hour, dt.minute);

  final int totalMinutes;

  int get hour => totalMinutes ~/ 60;
  int get minute => totalMinutes % 60;

  String get formatted =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalTimeOfDay other) =>
      totalMinutes.compareTo(other.totalMinutes);

  bool isBefore(LocalTimeOfDay other) => compareTo(other) < 0;
  bool isAfter(LocalTimeOfDay other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) =>
      other is LocalTimeOfDay && other.totalMinutes == totalMinutes;

  @override
  int get hashCode => totalMinutes.hashCode;

  @override
  String toString() => formatted;
}
