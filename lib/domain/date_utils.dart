/// Truncates [dt] to local midnight. Every day-level value and comparison in
/// the app goes through this, so DST and timezone edge cases live in exactly
/// one place.
DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// Canonical string form of a calendar day: `yyyy-MM-dd`.
///
/// Day-level values are persisted in this form rather than as timestamps.
/// A timestamp of "local midnight" silently means a different instant after
/// the user flies to another timezone, which would shift the whole unveil
/// schedule; a date string cannot drift.
String dateKey(DateTime dt) {
  final d = dateOnly(dt);
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-$m-$day';
}

/// Inverse of [dateKey].
DateTime parseDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) {
    throw FormatException('Not a yyyy-MM-dd date key: "$key"');
  }
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// Whole calendar days from [from] to [to]. Negative when [to] precedes
/// [from]. Computed on normalized dates, so a DST transition in between does
/// not produce an off-by-one.
int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

/// Every calendar day in `[from, to]`, inclusive on both ends.
Iterable<DateTime> daysInclusive(DateTime from, DateTime to) sync* {
  var cursor = dateOnly(from);
  final end = dateOnly(to);
  while (!cursor.isAfter(end)) {
    yield cursor;
    cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
  }
}
