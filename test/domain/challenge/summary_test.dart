import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/completion_log.dart';
import 'package:unveil/domain/challenge/summary.dart';

import 'helpers.dart';

void main() {
  final plan = planOf(lengthDays: 10, intervalDays: 1);

  test('an untouched challenge summarises to zeros but keeps its shape', () {
    final s = summariseChallenge(plan, CompletionLog.empty(), day(10));
    expect(s.lengthDays, 10);
    expect(s.unveilCount, 10);
    expect(s.closedDays, 0);
    expect(s.longestStreak, 0);
    expect(s.isPerfect, isFalse);
  });

  test('closing every day makes it perfect', () {
    final log = completeDays(plan, List.generate(10, (i) => i + 1));
    final s = summariseChallenge(plan, log, day(10));
    expect(s.closedDays, 10);
    expect(s.isPerfect, isTrue);
  });

  test('one missed day is enough to lose "perfect"', () {
    final log = completeDays(plan, [1, 2, 3, 4, 5, 6, 7, 8, 10]);
    final s = summariseChallenge(plan, log, day(10));
    expect(s.closedDays, 9);
    expect(s.isPerfect, isFalse);
    expect(s.longestStreak, 8, reason: 'the run broke at day 9');
  });

  test('unveil count follows the cadence, not the day count', () {
    final wide = planOf(lengthDays: 30, intervalDays: 3);
    final s = summariseChallenge(wide, CompletionLog.empty(), day(30));
    expect(s.lengthDays, 30);
    expect(s.unveilCount, 10);
  });
}
