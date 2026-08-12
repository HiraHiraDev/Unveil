import 'challenge_plan.dart';
import 'schedule.dart';

/// Reveals that have unlocked by [today] but the user has not yet watched.
///
/// "Unlocked" and "seen" are deliberately different things (ADR-0002): days
/// unveil on the calendar whether or not anyone was looking. On returning from
/// an absence this returns every missed reveal, in order, so they can be
/// replayed one at a time instead of silently appearing in the list.
///
/// [seenThroughSlot] is the highest slot already shown; `-1` means none.
List<PlannedSlot> pendingReveals(
  ChallengePlan plan,
  int seenThroughSlot,
  DateTime today,
) {
  final unlocked = unlockedSlotCount(plan, today);
  final firstUnseen = seenThroughSlot + 1;
  if (unlocked <= firstUnseen) return const [];
  return plan.slots.sublist(
    firstUnseen.clamp(0, plan.slots.length),
    unlocked,
  );
}

/// How long a single reveal is held on screen.
///
/// A week away would otherwise be ninety seconds of animation before the user
/// can touch anything — which turns coming back into a punishment, and the
/// spec is explicit that missed days carry none (ADR-0002). Past a handful of
/// pending reveals the pace tightens.
Duration revealPace(int pendingCount) => pendingCount > 5
    ? const Duration(milliseconds: 400)
    : const Duration(milliseconds: 900);
