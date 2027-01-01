import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('deadline projection tolerates skew and older API responses', () {
    final server = DateTime.utc(2030);
    final deadline = server.add(const Duration(seconds: 90));
    AttemptRecord snapshot(DateTime? time) => AttemptRecord(
      id: 'a',
      examId: 'e',
      status: AttemptStatus.inProgress,
      deadlineAt: deadline,
      serverTime: time,
      revision: 0,
    );
    for (final days in [-3, 3]) {
      final local = server.add(Duration(days: days));
      expect(
        projectedDeadline(snapshot(server), local).difference(local),
        const Duration(seconds: 90),
      );
      expect(projectedDeadline(snapshot(null), local), deadline);
    }
    expect(timeLeft(deadline, deadline), Duration.zero);
    expect(
      timeLeft(deadline, deadline.add(const Duration(seconds: 1))),
      Duration.zero,
    );
    expect(countdownLabel(const Duration(milliseconds: 1)), '00:01');
    expect(countdownLabel(const Duration(minutes: 90)), '90:00');
  });

  test('optimistic projection preserves confirmed answers and bounds', () {
    const confirmed = {4: 1, 5: 3};
    final pending = pendingAnswers(confirmed, 4, 0);
    expect(pending, {4: 0, 5: 3});
    expect(confirmed, {4: 1, 5: 3});
    expect(() => pending[4] = 2, throwsUnsupportedError);
    expect(validSelection(0, 5, 0), isFalse);
    expect(validSelection(6, 5, 0), isFalse);
    expect(validSelection(5, 5, 4), isFalse);
    expect(validSelection(5, 5, 0), isTrue);
  });
}
