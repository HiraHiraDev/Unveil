import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/challenge_plan.dart';
import 'package:unveil/domain/challenge/completion.dart';
import 'package:unveil/domain/challenge/completion_log.dart';
import 'package:unveil/domain/challenge/streak.dart';

import 'helpers.dart';

void main() {
  final plan = planOf(lengthDays: 20, intervalDays: 1);

  group('day completion is all-or-nothing (ADR-0005)', () {
    test('a day with one activity left undone is not complete', () {
      // Day 3 stacks three activities; mark only two.
      final log = CompletionLog.fromEntries([
        (date: day(3), activityId: 'a0', isCompleted: true),
        (date: day(3), activityId: 'a1', isCompleted: true),
      ]);
      final progress = dayProgress(plan, log, day(3));
      expect(progress.required, 3);
      expect(progress.completed, 2);
      expect(progress.isComplete, isFalse);
    });

    test('a day is complete only once the whole stack is checked off', () {
      final log = completeDays(plan, [3]);
      expect(isDayComplete(plan, log, day(3)), isTrue);
    });

    test('an explicit not-completed entry does not count', () {
      final log = CompletionLog.fromEntries([
        (date: day(1), activityId: 'a0', isCompleted: false),
      ]);
      expect(isDayComplete(plan, log, day(1)), isFalse);
    });
  });

  group('currentStreak', () {
    test('counts consecutive completed days', () {
      final log = completeDays(plan, [1, 2, 3]);
      expect(currentStreak(plan, log, day(3)), 3);
    });

    test('an incomplete today is measured through yesterday, not broken', () {
      // Today is still in progress — it must not zero the streak.
      final log = completeDays(plan, [1, 2, 3]);
      expect(currentStreak(plan, log, day(4)), 3);
    });

    test('a missed day breaks the current run', () {
      final log = completeDays(plan, [1, 2, 4, 5]);
      expect(currentStreak(plan, log, day(5)), 2);
    });

    test('retro-checking a missed day stitches the streak back together', () {
      // The self-healing property: no repair code, the streak is just
      // recomputed over changed data.
      final before = completeDays(plan, [1, 2, 4, 5]);
      expect(currentStreak(plan, before, day(5)), 2);

      final after = completeDays(plan, [1, 2, 3, 4, 5]);
      expect(currentStreak(plan, after, day(5)), 5);
    });

    test('is zero when nothing is done', () {
      expect(currentStreak(plan, CompletionLog.empty(), day(5)), 0);
    });

    test('paused days neither extend nor break the run', () {
      final paused = planOf(
        lengthDays: 20,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      final log = completeDays(paused, [1, 2, 6, 7]);
      expect(currentStreak(paused, log, day(7)), 4);
    });
  });

  group('longestStreak', () {
    test('finds the best run even after it is broken', () {
      final log = completeDays(plan, [1, 2, 3, 4, 6, 7]);
      expect(longestStreak(plan, log, day(7)), 4);
      expect(currentStreak(plan, log, day(7)), 2);
    });
  });

  group('overdueDates', () {
    test('lists past days that were never closed', () {
      final log = completeDays(plan, [1, 3]);
      final overdue = overdueDates(plan, log, day(4));
      expect(overdue, [day(2)]);
    });

    test('today is never overdue — it is still in progress', () {
      final log = completeDays(plan, [1, 2]);
      expect(overdueDates(plan, log, day(3)), isEmpty);
    });

    test('paused days are never owed', () {
      final paused = planOf(
        lengthDays: 20,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      final log = completeDays(paused, [1, 2]);
      expect(overdueDates(paused, log, day(6)), isEmpty);
    });

    test('a week away leaves every missed day retro-clickable', () {
      // ADR-0002: overdue days do not vanish.
      final log = completeDays(plan, [1]);
      expect(overdueDates(plan, log, day(8)), hasLength(6));
    });
  });
}
