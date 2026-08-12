import 'challenge_plan.dart';
import 'schedule.dart';

/// The habit-stacking rule: once an activity is unveiled it stays required for
/// every remaining day. It is never replaced by a later unveil, only added to.
///
/// Because slots unveil strictly in order, "everything required on [date]" is
/// simply the prefix of the schedule that has unlocked — no date comparison
/// per slot, no stored "is this active today" flag. Nothing about today's
/// required set is ever persisted; it is recomputed from the plan and a date.
List<PlannedSlot> requiredSlotsOn(ChallengePlan plan, DateTime date) {
  final unlocked = unlockedSlotCount(plan, date);
  return plan.slots.take(unlocked).toList(growable: false);
}

/// Slots that unveil exactly on [date] — normally one, but several when the
/// user returns after an absence and the app has to replay the reveals it
/// missed (ADR-0002).
List<PlannedSlot> slotsUnveiledOn(ChallengePlan plan, DateTime date) {
  final upToToday = unlockedSlotCount(plan, date);
  final yesterday = DateTime(date.year, date.month, date.day - 1);
  final upToYesterday = date.isAfter(plan.startDate)
      ? unlockedSlotCount(plan, yesterday)
      : 0;
  if (upToToday <= upToYesterday) return const [];
  return plan.slots.sublist(upToYesterday, upToToday);
}
