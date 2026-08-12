import '../domain/challenge/challenge_plan.dart';
import '../domain/challenge/completion_log.dart';
import 'database.dart';

/// Storage rows -> domain values.
///
/// The whole point of this file: the domain layer stays free of drift types,
/// so schedule, stacking and streak rules are testable without a database.
/// Everything that knows about both worlds lives here.
extension UnveilSlotMapper on UnveilSlot {
  PlannedSlot toDomain() => PlannedSlot(
        index: slotIndex,
        activityId: activityId,
        label: label,
        category: category,
        weight: weight,
      );
}

extension PausePeriodMapper on PausePeriod {
  PauseWindow toDomain() =>
      PauseWindow(startedOn: startedOn, endedOn: endedOn);
}

/// Storage lifecycle -> domain lifecycle. Two enums rather than one shared
/// type, so `domain/` never has to import drift.
ChallengeLifecycle _toLifecycle(ChallengeStatus status) => switch (status) {
      ChallengeStatus.active => ChallengeLifecycle.active,
      ChallengeStatus.paused => ChallengeLifecycle.paused,
      ChallengeStatus.completed => ChallengeLifecycle.completed,
      ChallengeStatus.abandoned => ChallengeLifecycle.abandoned,
    };

ChallengePlan toChallengePlan({
  required Challenge challenge,
  required List<UnveilSlot> slots,
  required List<PausePeriod> pauses,
}) {
  final ordered = List<UnveilSlot>.of(slots)
    ..sort((a, b) => a.slotIndex.compareTo(b.slotIndex));

  return ChallengePlan(
    id: challenge.id,
    startDate: challenge.startDate,
    lengthDays: challenge.lengthDays,
    intervalDays: challenge.intervalDays,
    slots: ordered.map((s) => s.toDomain()).toList(growable: false),
    status: _toLifecycle(challenge.status),
    pauses: pauses.map((p) => p.toDomain()).toList(growable: false),
  );
}

CompletionLog toCompletionLog(List<DailyCompletion> rows) {
  return CompletionLog.fromEntries(
    rows.map(
      (r) => (date: r.date, activityId: r.activityId, isCompleted: r.isCompleted),
    ),
  );
}
