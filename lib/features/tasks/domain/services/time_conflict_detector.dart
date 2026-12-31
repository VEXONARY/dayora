import 'package:dayora/features/tasks/domain/entities/task.dart';

class TimeOverlapWarning {
  const TimeOverlapWarning({
    required this.otherTaskId,
    required this.otherTaskTitle,
    required this.overlapStartMinutes,
    required this.overlapEndMinutes,
  });

  final String otherTaskId;
  final String otherTaskTitle;
  final int overlapStartMinutes;
  final int overlapEndMinutes;
}

/// Pure domain service that detects overlapping timed tasks on the same date.
/// Warnings are informational and never block saving a task.
class TimeConflictDetector {
  const TimeConflictDetector({this.defaultDurationMinutes = 30});

  final int defaultDurationMinutes;

  List<TimeOverlapWarning> detectConflicts({
    required Task candidate,
    required List<Task> existingTasks,
  }) {
    final candidateTime = candidate.scheduledTime;
    if (candidateTime == null || candidate.isDiscarded) {
      return const [];
    }

    final candidateStart = candidateTime.totalMinutes;
    final candidateDuration =
        (candidate.durationMinutes != null && candidate.durationMinutes! > 0)
            ? candidate.durationMinutes!
            : defaultDurationMinutes;
    final candidateEnd = candidateStart + candidateDuration;

    final warnings = <TimeOverlapWarning>[];
    for (final other in existingTasks) {
      if (other.id == candidate.id) continue;
      if (other.isDiscarded) continue;
      if (!other.scheduledDate.isSameDay(candidate.scheduledDate)) continue;
      final otherTime = other.scheduledTime;
      if (otherTime == null) continue;

      final otherStart = otherTime.totalMinutes;
      final otherDuration =
          (other.durationMinutes != null && other.durationMinutes! > 0)
              ? other.durationMinutes!
              : defaultDurationMinutes;
      final otherEnd = otherStart + otherDuration;

      final overlapStart =
          candidateStart > otherStart ? candidateStart : otherStart;
      final overlapEnd = candidateEnd < otherEnd ? candidateEnd : otherEnd;

      if (overlapStart < overlapEnd) {
        warnings.add(
          TimeOverlapWarning(
            otherTaskId: other.id,
            otherTaskTitle: other.title,
            overlapStartMinutes: overlapStart,
            overlapEndMinutes: overlapEnd,
          ),
        );
      }
    }

    return warnings;
  }
}
