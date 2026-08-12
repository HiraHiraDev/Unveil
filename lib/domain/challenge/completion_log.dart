import '../date_utils.dart';

/// What the user actually checked off, as a plain lookup keyed by day.
///
/// The domain never sees storage rows — the data layer folds them into this.
class CompletionLog {
  CompletionLog(Map<String, Set<String>> completedByDate)
      : _completedByDate = completedByDate;

  CompletionLog.empty() : _completedByDate = const {};

  /// `yyyy-MM-dd` -> ids of activities completed that day.
  final Map<String, Set<String>> _completedByDate;

  factory CompletionLog.fromEntries(
    Iterable<({DateTime date, String activityId, bool isCompleted})> entries,
  ) {
    final map = <String, Set<String>>{};
    for (final e in entries) {
      if (!e.isCompleted) continue;
      map.putIfAbsent(dateKey(e.date), () => <String>{}).add(e.activityId);
    }
    return CompletionLog(map);
  }

  bool isCompleted(DateTime date, String activityId) =>
      _completedByDate[dateKey(date)]?.contains(activityId) ?? false;

  Set<String> completedOn(DateTime date) =>
      _completedByDate[dateKey(date)] ?? const {};
}
