import 'challenge_plan.dart';
import 'completion.dart';
import 'completion_log.dart';
import 'streak.dart';

/// Headline numbers for one challenge — the end-of-run screen and the history
/// list say the same things about a challenge, so they compute them the same
/// way rather than each assembling their own.
class ChallengeSummary {
  const ChallengeSummary({
    required this.lengthDays,
    required this.closedDays,
    required this.unveilCount,
    required this.longestStreak,
  });

  final int lengthDays;

  /// Days where the whole stack was checked off (ADR-0005, all-or-nothing).
  final int closedDays;
  final int unveilCount;
  final int longestStreak;

  bool get isPerfect => lengthDays > 0 && closedDays == lengthDays;
}

ChallengeSummary summariseChallenge(
  ChallengePlan plan,
  CompletionLog log,
  DateTime through,
) {
  return ChallengeSummary(
    lengthDays: plan.lengthDays,
    closedDays: completedDayCount(plan, log, through),
    unveilCount: plan.slots.length,
    longestStreak: longestStreak(plan, log, through),
  );
}
