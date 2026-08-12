import 'package:unveil/domain/challenge/challenge_plan.dart';
import 'package:unveil/domain/challenge/completion_log.dart';
import 'package:unveil/domain/challenge/schedule.dart';

/// Day N of the challenge, 1-based — `day(1)` is the start date.
/// Anchored mid-month so tests never straddle a month boundary by accident.
DateTime day(int n) => DateTime(2026, 3, 9 + (n - 1));

/// A plan with generated placeholder slots. Activity content is irrelevant to
/// schedule rules, so slots are just numbered and cycled through categories.
ChallengePlan planOf({
  required int lengthDays,
  required int intervalDays,
  List<PauseWindow> pauses = const [],
}) {
  final count = slotCountFor(lengthDays: lengthDays, intervalDays: intervalDays);
  return ChallengePlan(
    id: 'test',
    startDate: day(1),
    lengthDays: lengthDays,
    intervalDays: intervalDays,
    pauses: pauses,
    slots: List.generate(
      count,
      (i) => PlannedSlot(
        index: i,
        activityId: 'a$i',
        label: 'Activity $i',
        category: 'cat${i % 4}',
        weight: (i % 3) + 1,
      ),
    ),
  );
}

/// Completion log marking the given challenge days fully done.
///
/// Takes the plan into account, so "day 5 is complete" means every activity
/// stacked by day 5 — not just that day's unveil.
CompletionLog completeDays(ChallengePlan plan, List<int> dayNumbers) {
  final entries = <({DateTime date, String activityId, bool isCompleted})>[];
  for (final n in dayNumbers) {
    final date = day(n);
    final unlocked = unlockedSlotCount(plan, date);
    for (final slot in plan.slots.take(unlocked)) {
      entries.add((date: date, activityId: slot.activityId, isCompleted: true));
    }
  }
  return CompletionLog.fromEntries(entries);
}
