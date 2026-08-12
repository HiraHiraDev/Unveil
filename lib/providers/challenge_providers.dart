import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/challenge/challenge_plan.dart';
import '../domain/challenge/completion.dart';
import '../domain/challenge/completion_log.dart';
import '../domain/challenge/day_state.dart';
import '../domain/challenge/reveal.dart';
import '../domain/challenge/stacking.dart';
import '../domain/challenge/streak.dart';
import '../domain/challenge/summary.dart';
import 'clock_providers.dart';
import 'repositories.dart';

/// Key for anything scoped to one day of one challenge. A record rather than a
/// hand-written class: Dart records have structural equality, which is exactly
/// what a provider family needs.
typedef ChallengeDay = ({String challengeId, DateTime date});

/// Everything below is keyed by challenge id, so the same screens render the
/// running challenge and an archived one. "Active" is just an id lookup, not a
/// separate world — that is what lets history open as a path.

/// Id of the running challenge, or null when none is going.
final activeChallengeIdProvider = StreamProvider<String?>(
  (ref) => ref.watch(challengeRepositoryProvider).watchActiveChallengeId(),
);

final challengePlanProvider =
    StreamProvider.family<ChallengePlan?, String>((ref, challengeId) {
  return ref.watch(challengeRepositoryProvider).watchPlan(challengeId);
});

/// Convenience view of the running challenge for screens that only ever show
/// it. Everything else takes an explicit id.
final activePlanProvider = Provider<ChallengePlan?>((ref) {
  final id = ref.watch(activeChallengeIdProvider).value;
  if (id == null) return null;
  return ref.watch(challengePlanProvider(id)).value;
});

final completionLogProvider =
    StreamProvider.family<CompletionLog, String>((ref, challengeId) {
  return ref.watch(challengeRepositoryProvider).watchCompletions(challengeId);
});

final seenThroughSlotProvider =
    StreamProvider.family<int, String>((ref, challengeId) {
  return ref
      .watch(challengeRepositoryProvider)
      .watchSeenThroughSlot(challengeId);
});

/// Reveals waiting to be watched. Several after an absence, which the reveal
/// screen replays in sequence (ADR-0002).
final pendingRevealsProvider =
    Provider.family<List<PlannedSlot>, String>((ref, challengeId) {
  final plan = ref.watch(challengePlanProvider(challengeId)).value;
  final today = ref.watch(todayProvider);
  final seen = ref.watch(seenThroughSlotProvider(challengeId)).value;
  if (plan == null || today == null || seen == null) return const [];
  // Only a live challenge can still unveil anything.
  if (!plan.isEditable) return const [];
  return pendingReveals(plan, seen, today);
});

/// One checklist row: what has to be done, and whether it is.
///
/// A view-model, not a stored shape — presentation can change without touching
/// the schema.
class ChecklistItem {
  const ChecklistItem({required this.slot, required this.isCompleted});

  final PlannedSlot slot;
  final bool isCompleted;
}

/// Everything the path screen needs, assembled in one place.
class PathState {
  const PathState({
    required this.plan,
    required this.days,
    required this.today,
    required this.streak,
    required this.overdue,
  });

  final ChallengePlan plan;
  final List<DayView> days;
  final DateTime today;
  final int streak;
  final List<DateTime> overdue;

  /// Overdue days are only actionable while the challenge is live; on an
  /// archived one they are history, not a to-do list.
  bool get hasOverdue => plan.isEditable && overdue.isNotEmpty;
  bool get isEditable => plan.isEditable;
}

/// The join between the plan and the log — the one place where "what was
/// scheduled" meets "what actually happened".
final pathStateProvider =
    Provider.family<PathState?, String>((ref, challengeId) {
  final plan = ref.watch(challengePlanProvider(challengeId)).value;
  final today = ref.watch(todayProvider);
  if (plan == null || today == null) return null;

  final log =
      ref.watch(completionLogProvider(challengeId)).value ??
          CompletionLog.empty();

  return PathState(
    plan: plan,
    today: today,
    days: buildDayViews(plan, log, today),
    streak: currentStreak(plan, log, today),
    overdue: overdueDates(plan, log, today),
  );
});

/// True once the run is over and the summary should take over the screen.
final challengeOverProvider =
    Provider.family<bool, String>((ref, challengeId) {
  final plan = ref.watch(challengePlanProvider(challengeId)).value;
  final today = ref.watch(todayProvider);
  if (plan == null || today == null || !plan.isEditable) return false;
  final log =
      ref.watch(completionLogProvider(challengeId)).value ??
          CompletionLog.empty();
  return isChallengeOver(plan, log, today);
});

/// Headline numbers — used by the end-of-run screen and by the home tiles.
final challengeSummaryProvider =
    Provider.family<ChallengeSummary?, String>((ref, challengeId) {
  final plan = ref.watch(challengePlanProvider(challengeId)).value;
  final today = ref.watch(todayProvider);
  if (plan == null || today == null) return null;
  final log =
      ref.watch(completionLogProvider(challengeId)).value ??
          CompletionLog.empty();
  return summariseChallenge(plan, log, today);
});

/// The stacked checklist for one day — today, a past day being closed
/// retroactively, or any day of an archived challenge (ADR-0002).
final checklistProvider =
    Provider.family<List<ChecklistItem>, ChallengeDay>((ref, key) {
  final plan = ref.watch(challengePlanProvider(key.challengeId)).value;
  if (plan == null) return const [];

  final log = ref.watch(completionLogProvider(key.challengeId)).value ??
      CompletionLog.empty();
  final done = log.completedOn(key.date);

  return requiredSlotsOn(plan, key.date)
      .map((slot) =>
          ChecklistItem(slot: slot, isCompleted: done.contains(slot.activityId)))
      .toList(growable: false);
});

/// Checklist grouped into the collapsible sections the planner renders.
final groupedChecklistProvider =
    Provider.family<Map<String, List<ChecklistItem>>, ChallengeDay>((ref, key) {
  final grouped = <String, List<ChecklistItem>>{};
  for (final item in ref.watch(checklistProvider(key))) {
    grouped.putIfAbsent(item.slot.category, () => []).add(item);
  }
  return grouped;
});

final dayProgressProvider =
    Provider.family<DayProgress, ChallengeDay>((ref, key) {
  final plan = ref.watch(challengePlanProvider(key.challengeId)).value;
  if (plan == null) return const DayProgress(required: 0, completed: 0);
  final log = ref.watch(completionLogProvider(key.challengeId)).value ??
      CompletionLog.empty();
  return dayProgress(plan, log, key.date);
});
