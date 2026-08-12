import '../date_utils.dart';
import 'challenge_plan.dart';

/// How many unveil slots a challenge of [lengthDays] needs at a cadence of
/// [intervalDays]. Slot 0 lands on the start day, then every interval after.
int slotCountFor({required int lengthDays, required int intervalDays}) {
  if (lengthDays <= 0) return 0;
  if (intervalDays <= 0) {
    throw ArgumentError.value(intervalDays, 'intervalDays', 'must be positive');
  }
  return ((lengthDays - 1) ~/ intervalDays) + 1;
}

/// How far into the challenge [date] sits, counting only days that were not
/// paused. Start day is 0. Returns -1 before the challenge begins.
///
/// This is the one place pausing touches the schedule. Everything else —
/// unlocking, stacking, the end date — is expressed in terms of this index, so
/// a pause never has to rewrite a stored row (ADR-0002).
int effectiveDayIndex(ChallengePlan plan, DateTime date) {
  final target = dateOnly(date);
  if (target.isBefore(plan.startDate)) return -1;

  var index = -1;
  for (final day in daysInclusive(plan.startDate, target)) {
    if (!plan.isPausedOn(day)) index++;
  }
  return index;
}

/// Number of slots unveiled by [date] — the count that drives stacking.
int unlockedSlotCount(ChallengePlan plan, DateTime date) {
  final index = effectiveDayIndex(plan, date);
  if (index < 0) return 0;
  final unlocked = (index ~/ plan.intervalDays) + 1;
  return unlocked.clamp(0, plan.slots.length);
}

/// The calendar date on which [slotIndex] unveils, given the pauses recorded
/// so far. Walks forward day by day — at most 30 slots over a bounded span, so
/// there is nothing to optimise here, and the walk keeps pause handling in one
/// obvious place.
DateTime unveilDateForSlot(ChallengePlan plan, int slotIndex) {
  if (slotIndex < 0) {
    throw ArgumentError.value(slotIndex, 'slotIndex', 'must not be negative');
  }
  final targetIndex = slotIndex * plan.intervalDays;

  var cursor = plan.startDate;
  var index = plan.isPausedOn(cursor) ? -1 : 0;
  while (index < targetIndex) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    if (!plan.isPausedOn(cursor)) index++;
  }
  return cursor;
}

/// Last day of the challenge as currently projected.
///
/// A projection rather than a fact: an open pause has no end yet, so days
/// after [today] are assumed unpaused. Resuming later moves this date out.
DateTime projectedEndDate(ChallengePlan plan, DateTime today) {
  final targetIndex = plan.lengthDays - 1;

  var cursor = plan.startDate;
  var index = plan.isPausedOn(cursor) ? -1 : 0;
  final horizon = dateOnly(today);

  while (index < targetIndex) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    // Beyond today we cannot know about pauses, so we assume none.
    if (cursor.isAfter(horizon) || !plan.isPausedOn(cursor)) index++;
  }
  return cursor;
}

/// Whether the challenge has run its full length by [date].
bool isFinishedOn(ChallengePlan plan, DateTime date) =>
    effectiveDayIndex(plan, date) >= plan.lengthDays - 1;

/// Total days spent paused between the start and [date], inclusive.
int pausedDaysThrough(ChallengePlan plan, DateTime date) {
  final target = dateOnly(date);
  if (target.isBefore(plan.startDate)) return 0;
  return daysInclusive(plan.startDate, target)
      .where(plan.isPausedOn)
      .length;
}
