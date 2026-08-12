import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/challenge_plan.dart';
import 'package:unveil/domain/challenge/completion.dart';
import 'package:unveil/domain/challenge/completion_log.dart';

import 'helpers.dart';

void main() {
  final plan = planOf(lengthDays: 10, intervalDays: 1);

  group('isChallengeOver', () {
    test('is false while the run is in progress', () {
      expect(isChallengeOver(plan, CompletionLog.empty(), day(5)), isFalse);
    });

    test('closing the final day ends the run there and then', () {
      // The peak moment is checking off the last of the stacked activities.
      // Waiting for the calendar to roll over would land it a day late.
      final log = completeDays(plan, [10]);
      expect(isChallengeOver(plan, log, day(10)), isTrue);
    });

    test('the last day alone does not end it if it is unfinished', () {
      expect(isChallengeOver(plan, CompletionLog.empty(), day(10)), isFalse);
    });

    test('the run ends once the last day has passed, finished or not', () {
      expect(isChallengeOver(plan, CompletionLog.empty(), day(11)), isTrue);
    });

    test('is false before the challenge starts', () {
      expect(isChallengeOver(plan, CompletionLog.empty(), day(0)), isFalse);
    });

    test('a pause pushes the ending out with the schedule', () {
      final paused = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      expect(isChallengeOver(paused, CompletionLog.empty(), day(11)), isFalse,
          reason: 'three paused days move the end to the 13th');
      expect(isChallengeOver(paused, CompletionLog.empty(), day(14)), isTrue);
    });
  });

  group('completedDayCount', () {
    test('counts only fully closed days', () {
      final log = completeDays(plan, [1, 2, 5]);
      expect(completedDayCount(plan, log, day(10)), 3);
    });

    test('is zero on an empty log', () {
      expect(completedDayCount(plan, CompletionLog.empty(), day(10)), 0);
    });

    test('never exceeds the challenge length however long the user lingers',
        () {
      final log = completeDays(plan, List.generate(10, (i) => i + 1));
      expect(completedDayCount(plan, log, day(60)), 10);
    });

    test('skips paused days rather than counting them as missed', () {
      final paused = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      final log = completeDays(paused, [1, 2, 6]);
      expect(completedDayCount(paused, log, day(6)), 3);
    });
  });
}
