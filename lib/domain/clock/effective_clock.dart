import '../date_utils.dart';

/// The date the app should treat as "today", plus what it had to do to get
/// there.
class ClockReading {
  const ClockReading({
    required this.today,
    required this.highWaterMark,
    required this.wasRolledBack,
  });

  /// The date every schedule calculation must use.
  final DateTime today;

  /// New value to persist as `maxSeenLocalDate`.
  final DateTime highWaterMark;

  /// True when the device clock reads earlier than a date we have already
  /// seen. Worth surfacing gently in the UI; the schedule already ignores it.
  final bool wasRolledBack;
}

/// Clock guard from ADR-0003.
///
/// The unveil schedule hangs on the device's local date, and that date is
/// under the user's control. This monotonic high-water mark is the whole
/// defence: the effective date never moves backwards, so winding the clock
/// back cannot un-unveil a day or resurrect a missed one to rescue a streak.
///
/// Forward jumps are **not** covered, deliberately. Stopping them needs a
/// trusted time source, which an offline-first app does not have. The
/// documented position is "guard against rollback + best-effort online sanity
/// check", not "anti-cheat" — see ADR-0003.
///
/// This is the only function in the app allowed to interpret a raw device
/// clock reading; everything else takes the date it returns.
ClockReading readEffectiveDate({
  required DateTime deviceNow,
  DateTime? maxSeenLocalDate,
}) {
  final deviceToday = dateOnly(deviceNow);
  final seen = maxSeenLocalDate == null ? null : dateOnly(maxSeenLocalDate);

  if (seen != null && deviceToday.isBefore(seen)) {
    return ClockReading(
      today: seen,
      highWaterMark: seen,
      wasRolledBack: true,
    );
  }

  return ClockReading(
    today: deviceToday,
    highWaterMark: deviceToday,
    wasRolledBack: false,
  );
}
