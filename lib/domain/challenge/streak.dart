import '../date_utils.dart';
import 'challenge_plan.dart';
import 'completion.dart';
import 'completion_log.dart';

/// Current run of consecutive fully-completed days (ADR-0005).
///
/// Derived on demand from the completion log — never a stored counter. That is
/// what makes the streak self-healing: checking off a missed day retroactively
/// changes the data, and the streak simply recomputes across it. No repair
/// code, no "streak freeze" currency, nothing to keep in sync.
///
/// Today is not counted against the user while it is still in progress: an
/// incomplete today means the streak is measured through yesterday.
int currentStreak(ChallengePlan plan, CompletionLog log, DateTime today) {
  var cursor = dateOnly(today);
  if (cursor.isBefore(plan.startDate)) return 0;

  if (!isDayComplete(plan, log, cursor)) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  var streak = 0;
  while (!cursor.isBefore(plan.startDate)) {
    // Paused days are outside the challenge: they neither extend the streak
    // nor break it.
    if (!plan.isPausedOn(cursor)) {
      if (!isDayComplete(plan, log, cursor)) break;
      streak++;
    }
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// Longest run of completed days anywhere in the challenge so far.
int longestStreak(ChallengePlan plan, CompletionLog log, DateTime today) {
  final end = dateOnly(today);
  if (end.isBefore(plan.startDate)) return 0;

  var best = 0;
  var run = 0;
  for (final day in daysInclusive(plan.startDate, end)) {
    if (plan.isPausedOn(day)) continue;
    if (isDayComplete(plan, log, day)) {
      run++;
      if (run > best) best = run;
    } else {
      run = 0;
    }
  }
  return best;
}
