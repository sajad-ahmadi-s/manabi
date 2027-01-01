import 'package:manabi/features/dashboard/models/student_dashboard_attempt.dart';

StudentAttemptStatus studentProgress({
  required bool submitted,
  required bool expired,
  required DateTime? deadline,
  required DateTime now,
}) {
  if (submitted) return StudentAttemptStatus.submitted;
  if (expired || (deadline != null && !deadline.isAfter(now))) {
    return StudentAttemptStatus.timedOut;
  }
  return StudentAttemptStatus.inProgress;
}
