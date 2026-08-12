import '../date_utils.dart';

/// One slot of the frozen schedule, carrying the activity snapshot taken at
/// generation time.
class PlannedSlot {
  const PlannedSlot({
    required this.index,
    required this.activityId,
    required this.label,
    required this.category,
    required this.weight,
  });

  final int index;
  final String activityId;
  final String label;
  final String category;
  final int weight;
}

/// A window during which the challenge was on hold. [endedOn] is the day the
/// user resumed and is **not** itself paused — so a pause started and ended on
/// the same day costs nothing.
class PauseWindow {
  PauseWindow({required DateTime startedOn, DateTime? endedOn})
      : startedOn = dateOnly(startedOn),
        endedOn = endedOn == null ? null : dateOnly(endedOn);

  final DateTime startedOn;
  final DateTime? endedOn;

  bool get isOpen => endedOn == null;

  bool covers(DateTime date) {
    final d = dateOnly(date);
    if (d.isBefore(startedOn)) return false;
    final end = endedOn;
    if (end == null) return true;
    return d.isBefore(end);
  }
}

/// Lifecycle of a challenge, mirrored in the domain so rules do not have to
/// import a storage enum.
enum ChallengeLifecycle {
  active,
  paused,
  completed,
  abandoned;

  /// A run that is still going. Only these accept new check-offs — history is
  /// a record, not something to edit later (SCOPE §3).
  bool get isLive => this == active || this == paused;
}

/// Everything about a challenge that the domain layer needs, as plain values.
///
/// Deliberately free of any drift type: schedule, stacking and streak rules
/// are pure functions over this, testable without a database. The data layer
/// maps stored rows into it.
class ChallengePlan {
  ChallengePlan({
    required this.id,
    required DateTime startDate,
    required this.lengthDays,
    required this.intervalDays,
    required this.slots,
    this.status = ChallengeLifecycle.active,
    this.pauses = const [],
  }) : startDate = dateOnly(startDate);

  final String id;
  final DateTime startDate;
  final int lengthDays;
  final int intervalDays;
  final List<PlannedSlot> slots;
  final ChallengeLifecycle status;
  final List<PauseWindow> pauses;

  /// Whether the UI may still change anything here.
  ///
  /// Read-only is a property of the challenge, not a flag passed down through
  /// widgets — a flag can be forgotten on one screen, this cannot.
  bool get isEditable => status.isLive;

  bool isPausedOn(DateTime date) => pauses.any((p) => p.covers(date));
}
