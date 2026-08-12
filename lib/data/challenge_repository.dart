import 'package:drift/drift.dart';

import '../domain/challenge/challenge_plan.dart';
import '../domain/challenge/completion_log.dart';
import '../domain/date_utils.dart';
import 'database.dart';
import 'mappers.dart';

/// Persistence for challenges, their slots, pauses and completion log.
///
/// Thin on purpose: it moves rows in and out and maps them to domain values.
/// Every rule — stacking, streaks, what unlocks when — lives in `domain/` and
/// is computed from what this returns.
class ChallengeRepository {
  ChallengeRepository(this._db);

  final UnveilDatabase _db;

  /// Challenges that are still running. `paused` counts as live — a paused
  /// challenge is on hold, not finished.
  static const _liveStatuses = [ChallengeStatus.active, ChallengeStatus.paused];

  Future<Challenge?> _activeRow() {
    return (_db.select(_db.challenges)
          ..where((c) => c.status.isInValues(_liveStatuses))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<ChallengePlan?> loadActivePlan() async {
    final challenge = await _activeRow();
    if (challenge == null) return null;
    return _hydrate(challenge);
  }

  Future<ChallengePlan> _hydrate(Challenge challenge) async {
    final slots = await (_db.select(_db.unveilSlots)
          ..where((s) => s.challengeId.equals(challenge.id)))
        .get();
    final pauses = await (_db.select(_db.pausePeriods)
          ..where((p) => p.challengeId.equals(challenge.id)))
        .get();
    return toChallengePlan(
      challenge: challenge,
      slots: slots,
      pauses: pauses,
    );
  }

  /// Re-reads the active plan whenever anything it is built from changes.
  ///
  /// A plan is stitched together from three tables, so watching only the
  /// challenge row would miss a pause being opened or closed — and the
  /// schedule would silently keep advancing on screen.
  Stream<ChallengePlan?> watchActivePlan() async* {
    yield await loadActivePlan();
    final updates = _db.tableUpdates(
      TableUpdateQuery.onAllTables(
        [_db.challenges, _db.unveilSlots, _db.pausePeriods],
      ),
    );
    await for (final _ in updates) {
      yield await loadActivePlan();
    }
  }

  /// Watches one challenge by id, running or archived.
  ///
  /// Same three-table listen as [watchActivePlan]: a plan is stitched from
  /// `challenges`, `unveil_slots` and `pause_periods`, so watching only the
  /// challenge row would miss a pause opening or closing.
  Stream<ChallengePlan?> watchPlan(String challengeId) async* {
    Future<ChallengePlan?> load() async {
      final row = await (_db.select(_db.challenges)
            ..where((c) => c.id.equals(challengeId)))
          .getSingleOrNull();
      return row == null ? null : _hydrate(row);
    }

    yield await load();
    final updates = _db.tableUpdates(
      TableUpdateQuery.onAllTables(
        [_db.challenges, _db.unveilSlots, _db.pausePeriods],
      ),
    );
    await for (final _ in updates) {
      yield await load();
    }
  }

  /// Id of the running challenge, or null. The only query that has to know
  /// what "active" means.
  Stream<String?> watchActiveChallengeId() {
    return (_db.select(_db.challenges)
          ..where((c) => c.status.isInValues(_liveStatuses))
          ..limit(1))
        .watch()
        .map((rows) => rows.isEmpty ? null : rows.first.id);
  }

  Stream<CompletionLog> watchCompletions(String challengeId) {
    return (_db.select(_db.dailyCompletions)
          ..where((c) => c.challengeId.equals(challengeId)))
        .watch()
        .map(toCompletionLog);
  }

  Future<CompletionLog> loadCompletions(String challengeId) async {
    final rows = await (_db.select(_db.dailyCompletions)
          ..where((c) => c.challengeId.equals(challengeId)))
        .get();
    return toCompletionLog(rows);
  }

  /// Writes a challenge and its whole schedule atomically. A challenge without
  /// its slots would be unrecoverable — there is no way to regenerate the same
  /// sequence once the transaction is half-applied.
  Future<void> insertChallenge({
    required String id,
    required DateTime startDate,
    required int lengthDays,
    required int intervalDays,
    required int seed,
    required List<PlannedSlot> slots,
    required DateTime createdAt,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.challenges).insert(
            ChallengesCompanion.insert(
              id: id,
              startDate: startDate,
              lengthDays: lengthDays,
              intervalDays: intervalDays,
              seed: seed,
              status: ChallengeStatus.active,
              createdAt: createdAt,
            ),
          );
      await _db.batch((batch) {
        batch.insertAll(
          _db.unveilSlots,
          slots.map(
            (s) => UnveilSlotsCompanion.insert(
              challengeId: id,
              slotIndex: s.index,
              activityId: s.activityId,
              label: s.label,
              category: s.category,
              weight: s.weight,
            ),
          ),
        );
      });
    });
  }

  Future<void> setCompletion({
    required String challengeId,
    required String activityId,
    required DateTime date,
    required bool isCompleted,
    DateTime? at,
  }) {
    return _db.into(_db.dailyCompletions).insertOnConflictUpdate(
          DailyCompletionsCompanion.insert(
            challengeId: challengeId,
            activityId: activityId,
            date: dateOnly(date),
            isCompleted: isCompleted,
            completedAt: Value(isCompleted ? (at ?? DateTime.now()) : null),
          ),
        );
  }

  /// Records that reveals up to and including [slotIndex] have been watched.
  ///
  /// Only ever moves forward — a stale write from a queue that was interrupted
  /// must not rewind progress and make the user sit through reveals twice.
  Future<void> markRevealsSeen(String challengeId, int slotIndex) {
    return (_db.update(_db.challenges)
          ..where((c) =>
              c.id.equals(challengeId) &
              c.seenThroughSlot.isSmallerThanValue(slotIndex)))
        .write(ChallengesCompanion(seenThroughSlot: Value(slotIndex)));
  }

  Future<int> seenThroughSlot(String challengeId) async {
    final row = await (_db.select(_db.challenges)
          ..where((c) => c.id.equals(challengeId)))
        .getSingleOrNull();
    return row?.seenThroughSlot ?? -1;
  }

  Stream<int> watchSeenThroughSlot(String challengeId) {
    return (_db.select(_db.challenges)
          ..where((c) => c.id.equals(challengeId)))
        .watchSingleOrNull()
        .map((row) => row?.seenThroughSlot ?? -1);
  }

  Future<void> setStatus(String challengeId, ChallengeStatus status) {
    return (_db.update(_db.challenges)..where((c) => c.id.equals(challengeId)))
        .write(ChallengesCompanion(status: Value(status)));
  }

  Future<void> pause(String challengeId, DateTime from) {
    return _db.transaction(() async {
      await _db.into(_db.pausePeriods).insertOnConflictUpdate(
            PausePeriodsCompanion.insert(
              challengeId: challengeId,
              startedOn: dateOnly(from),
            ),
          );
      await setStatus(challengeId, ChallengeStatus.paused);
    });
  }

  /// Closes the open pause window. [on] is the resume day and is *not* itself
  /// paused, so pausing and resuming the same day costs nothing.
  Future<void> resume(String challengeId, DateTime on) {
    return _db.transaction(() async {
      final open = await (_db.select(_db.pausePeriods)
            ..where((p) =>
                p.challengeId.equals(challengeId) & p.endedOn.isNull()))
          .get();
      for (final period in open) {
        await (_db.update(_db.pausePeriods)
              ..where((p) =>
                  p.challengeId.equals(challengeId) &
                  p.startedOn.equals(dateKey(period.startedOn))))
            .write(PausePeriodsCompanion(endedOn: Value(dateOnly(on))));
      }
      await setStatus(challengeId, ChallengeStatus.active);
    });
  }

  Future<List<ChallengePlan>> loadHistory() async {
    final rows = await (_db.select(_db.challenges)
          ..where((c) => c.status.isNotInValues(_liveStatuses))
          ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
        .get();
    return Future.wait(rows.map(_hydrate));
  }
}
