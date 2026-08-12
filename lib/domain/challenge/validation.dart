import 'schedule.dart';

/// Hard limits from SCOPE §4.
const int maxChallengeLengthDays = 30;
const int minChallengeLengthDays = 3;
const Set<int> allowedIntervals = {1, 2, 3};

/// Outcome of validating challenge parameters before generation.
///
/// A sealed result rather than a thrown exception or a bare bool: the setup
/// screen has to tell the user *which* limit they hit, and each case carries
/// exactly the numbers needed to say so.
sealed class ChallengeValidation {
  const ChallengeValidation();
}

class ChallengeValid extends ChallengeValidation {
  const ChallengeValid({required this.slotCount, required this.poolSize});
  final int slotCount;
  final int poolSize;
}

class LengthOutOfRange extends ChallengeValidation {
  const LengthOutOfRange(this.lengthDays);
  final int lengthDays;
}

class IntervalNotAllowed extends ChallengeValidation {
  const IntervalNotAllowed(this.intervalDays);
  final int intervalDays;
}

/// The pool, once resolved, cannot fill every slot. Carries both numbers so
/// the UI can say "31 days needs 31 activities, this catalog offers 33".
class NotEnoughActivities extends ChallengeValidation {
  const NotEnoughActivities({required this.slotCount, required this.poolSize});
  final int slotCount;
  final int poolSize;
}

/// Validates against the *resolved* pool size (ADR-0007), never against the
/// raw catalog length and never against the 40-after-exclusions figure —
/// suppression shrinks the pool further, and only the resolution phase knows
/// by how much.
ChallengeValidation validateChallenge({
  required int lengthDays,
  required int intervalDays,
  required int resolvedPoolSize,
}) {
  if (lengthDays < minChallengeLengthDays ||
      lengthDays > maxChallengeLengthDays) {
    return LengthOutOfRange(lengthDays);
  }
  if (!allowedIntervals.contains(intervalDays)) {
    return IntervalNotAllowed(intervalDays);
  }

  final slots = slotCountFor(lengthDays: lengthDays, intervalDays: intervalDays);
  if (slots > resolvedPoolSize) {
    return NotEnoughActivities(slotCount: slots, poolSize: resolvedPoolSize);
  }
  return ChallengeValid(slotCount: slots, poolSize: resolvedPoolSize);
}
