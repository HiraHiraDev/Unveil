import '../date_utils.dart';
import 'challenge_plan.dart';
import 'completion_log.dart';
import 'schedule.dart';
import 'stacking.dart';

/// How much of one day is done.
class DayProgress {
  const DayProgress({required this.required, required this.completed});

  final int required;
  final int completed;

  /// All-or-nothing (ADR-0005): a day counts only when every stacked activity
  /// is checked off. No partial credit, no thresholds.
  bool get isComplete => required > 0 && completed == required;

  double get fraction => required == 0 ? 0 : completed / required;
}

DayProgress dayProgress(
  ChallengePlan plan,
  CompletionLog log,
  DateTime date,
) {
  final required = requiredSlotsOn(plan, date);
  final done = log.completedOn(date);
  final completed =
      required.where((slot) => done.contains(slot.activityId)).length;
  return DayProgress(required: required.length, completed: completed);
}

bool isDayComplete(ChallengePlan plan, CompletionLog log, DateTime date) =>
    dayProgress(plan, log, date).isComplete;

/// Whether the run is over and the challenge should move to history.
///
/// Two ways to finish, and the first one matters for the product: closing the
/// final day *completes* the challenge there and then. Waiting for the
/// calendar to roll over would push the peak moment — checking off the last of
/// thirty stacked activities — into the following day, where it lands flat.
///
/// The second is the fallback: once the last day has passed, the run is over
/// regardless of what was left undone.
bool isChallengeOver(
  ChallengePlan plan,
  CompletionLog log,
  DateTime today,
) {
  final index = effectiveDayIndex(plan, today);
  if (index < 0) return false;
  if (index > plan.lengthDays - 1) return true;
  return index == plan.lengthDays - 1 && isDayComplete(plan, log, today);
}

/// How many of the challenge's days were fully closed — the headline number
/// for the summary and for history.
int completedDayCount(
  ChallengePlan plan,
  CompletionLog log,
  DateTime through,
) {
  final end = dateOnly(through);
  if (end.isBefore(plan.startDate)) return 0;

  var count = 0;
  for (final day in daysInclusive(plan.startDate, end)) {
    if (plan.isPausedOn(day)) continue;
    if (effectiveDayIndex(plan, day) > plan.lengthDays - 1) break;
    if (isDayComplete(plan, log, day)) count++;
  }
  return count;
}

/// Days already past that were never fully checked off.
///
/// Paused days are skipped — they were never part of the challenge, so they
/// cannot be "owed". Today is excluded too: it is still in progress, not late.
List<DateTime> overdueDates(
  ChallengePlan plan,
  CompletionLog log,
  DateTime today,
) {
  final target = dateOnly(today);
  if (!target.isAfter(plan.startDate)) return const [];

  final yesterday = DateTime(target.year, target.month, target.day - 1);
  final result = <DateTime>[];

  for (final day in daysInclusive(plan.startDate, yesterday)) {
    if (plan.isPausedOn(day)) continue;
    if (effectiveDayIndex(plan, day) > plan.lengthDays - 1) break;
    if (!isDayComplete(plan, log, day)) result.add(day);
  }
  return result;
}
