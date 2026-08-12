import 'package:drift/drift.dart';

import '../domain/date_utils.dart';
import 'database.dart';

/// Device-wide state: the clock guard's high-water mark and notification
/// preferences. Always exactly one row, seeded when the database is created.
class AppStateRepository {
  AppStateRepository(this._db);

  final UnveilDatabase _db;

  Future<AppState> load() =>
      (_db.select(_db.appStates)..where((s) => s.id.equals(1))).getSingle();

  Stream<AppState> watch() =>
      (_db.select(_db.appStates)..where((s) => s.id.equals(1))).watchSingle();

  /// Advances the guard's high-water mark. Never lowers it — that is the whole
  /// mechanism (ADR-0003), so this deliberately has no "reset" counterpart.
  Future<void> recordSeenDate(DateTime date) async {
    final current = await load();
    final seen = current.maxSeenLocalDate;
    final candidate = dateOnly(date);
    if (seen != null && !candidate.isAfter(seen)) return;

    await (_db.update(_db.appStates)..where((s) => s.id.equals(1)))
        .write(AppStatesCompanion(maxSeenLocalDate: Value(candidate)));
  }

  Future<void> setNotificationTime({required int hour, required int minute}) {
    return (_db.update(_db.appStates)..where((s) => s.id.equals(1))).write(
      AppStatesCompanion(
        notifyAtHour: Value(hour),
        notifyAtMinute: Value(minute),
      ),
    );
  }

  Future<void> setNotificationsEnabled(bool enabled) {
    return (_db.update(_db.appStates)..where((s) => s.id.equals(1)))
        .write(AppStatesCompanion(notificationsEnabled: Value(enabled)));
  }
}
