import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/date_utils.dart';

part 'database.g.dart';

/// Lifecycle of one challenge run. Only this value changes after creation —
/// the schedule itself is immutable.
enum ChallengeStatus { active, paused, completed, abandoned }

/// Stores a calendar day as `yyyy-MM-dd` text rather than a timestamp.
///
/// A stored "local midnight" timestamp means a different instant once the
/// device changes timezone, which would silently shift the unveil schedule.
/// A date string cannot drift. See [dateKey].
class DateKeyConverter extends TypeConverter<DateTime, String> {
  const DateKeyConverter();

  @override
  DateTime fromSql(String fromDb) => parseDateKey(fromDb);

  @override
  String toSql(DateTime value) => dateKey(value);
}

/// The immutable plan. Written once at Start; only [status] changes later.
///
/// Note what is *absent*: no end date and no per-slot unveil dates. Both are
/// derived from `startDate + intervalDays + lengthDays` and the pause log
/// (ADR-0002), so a pause never has to rewrite stored rows.
class Challenges extends Table {
  TextColumn get id => text()();
  TextColumn get startDate => text().map(const DateKeyConverter())();
  IntColumn get lengthDays => integer()();
  IntColumn get intervalDays => integer()();

  /// Drives the whole generation (ADR-0007 resolution phase and the ordering
  /// curve), so a sequence can always be reproduced for debugging.
  IntColumn get seed => integer()();
  TextColumn get status => textEnum<ChallengeStatus>()();
  DateTimeColumn get createdAt => dateTime()();

  /// Highest slot index whose reveal the user has actually watched.
  ///
  /// Distinct from "unlocked": a day can be unveiled by the calendar without
  /// anyone having seen the moment. Without this the reveal — the core of the
  /// product — would either replay forever or be skipped silently after an
  /// absence. `-1` means nothing has been shown yet.
  IntColumn get seenThroughSlot => integer().withDefault(const Constant(-1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One slot of the generated sequence.
///
/// Carries a *snapshot* of the activity's label, category and weight, not just
/// its id. History has to stay readable after `catalog.json` changes — without
/// the snapshot, editing the catalog would silently rewrite what past
/// challenges appear to have contained.
class UnveilSlots extends Table {
  TextColumn get challengeId => text().references(Challenges, #id)();
  IntColumn get slotIndex => integer()();
  TextColumn get activityId => text()();
  TextColumn get label => text()();
  TextColumn get category => text()();
  IntColumn get weight => integer()();

  @override
  Set<Column> get primaryKey => {challengeId, slotIndex};
}

/// The append-mostly log of what actually happened. Explicit `false` rows are
/// kept rather than deleted, so "marked not done" stays distinguishable from
/// "never touched".
class DailyCompletions extends Table {
  TextColumn get challengeId => text().references(Challenges, #id)();
  TextColumn get activityId => text()();
  TextColumn get date => text().map(const DateKeyConverter())();
  BoolColumn get isCompleted => boolean()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {challengeId, activityId, date};
}

/// A pause window. `endedOn == null` means the pause is still running.
/// Paused days are subtracted when computing how many slots have unlocked.
class PausePeriods extends Table {
  TextColumn get challengeId => text().references(Challenges, #id)();
  TextColumn get startedOn => text().map(const DateKeyConverter())();
  TextColumn get endedOn => text().map(const DateKeyConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {challengeId, startedOn};
}

/// Single-row table for device-wide state.
class AppStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Highest local date ever observed. The clock guard freezes progression at
  /// this date if the device clock moves backwards (ADR-0003).
  TextColumn get maxSeenLocalDate =>
      text().map(const DateKeyConverter()).nullable()();
  IntColumn get notifyAtHour => integer().withDefault(const Constant(7))();
  IntColumn get notifyAtMinute => integer().withDefault(const Constant(0))();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [Challenges, UnveilSlots, DailyCompletions, PausePeriods, AppStates],
)
class UnveilDatabase extends _$UnveilDatabase {
  UnveilDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'unveil'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          // v2: reveal tracking. Existing challenges default to -1, so the
          // first launch after upgrading replays every unveil so far rather
          // than swallowing them — the reveal is the product, better to show
          // it twice than never.
          if (from < 2) {
            await m.addColumn(challenges, challenges.seenThroughSlot);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          if (details.wasCreated) {
            await into(appStates).insert(
              const AppStatesCompanion(id: Value(1)),
            );
          }
        },
      );
}
