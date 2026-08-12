import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/data/database.dart';

void main() {
  late UnveilDatabase db;

  setUp(() => db = UnveilDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> insertChallenge({String id = 'c1'}) {
    return db.into(db.challenges).insert(
          ChallengesCompanion.insert(
            id: id,
            startDate: DateTime(2026, 8, 12),
            lengthDays: 30,
            intervalDays: 1,
            seed: 42,
            status: ChallengeStatus.active,
            createdAt: DateTime(2026, 8, 12, 9, 30),
          ),
        );
  }

  test('seeds a single app_state row on creation', () async {
    final rows = await db.select(db.appStates).get();
    expect(rows, hasLength(1));
    expect(rows.single.notifyAtHour, 7);
    expect(rows.single.maxSeenLocalDate, isNull);
  });

  test('round-trips a challenge, storing dates as yyyy-MM-dd text', () async {
    await insertChallenge();

    final stored = await db.select(db.challenges).getSingle();
    expect(stored.startDate, DateTime(2026, 8, 12));
    expect(stored.status, ChallengeStatus.active);

    // The point of DateKeyConverter: a calendar day is text, not an instant.
    final raw = await db
        .customSelect('SELECT start_date FROM challenges')
        .getSingle();
    expect(raw.data['start_date'], '2026-08-12');
  });

  test('keeps the activity snapshot on a slot', () async {
    await insertChallenge();
    await db.into(db.unveilSlots).insert(
          UnveilSlotsCompanion.insert(
            challengeId: 'c1',
            slotIndex: 0,
            activityId: 'cold_plunge',
            label: 'Cold plunge / zimny prysznic',
            category: 'mind',
            weight: 3,
          ),
        );

    final slot = await db.select(db.unveilSlots).getSingle();
    expect(slot.label, 'Cold plunge / zimny prysznic');
    expect(slot.weight, 3);
  });

  test('completions are unique per (challenge, activity, day)', () async {
    await insertChallenge();
    Future<void> mark(bool done) => db.into(db.dailyCompletions).insertOnConflictUpdate(
          DailyCompletionsCompanion.insert(
            challengeId: 'c1',
            activityId: 'no_sugar',
            date: DateTime(2026, 8, 12),
            isCompleted: done,
          ),
        );

    await mark(true);
    await mark(false);

    final rows = await db.select(db.dailyCompletions).get();
    expect(rows, hasLength(1), reason: 'second write must upsert, not append');
    expect(rows.single.isCompleted, isFalse);
  });

  test('an open pause period has a null end', () async {
    await insertChallenge();
    await db.into(db.pausePeriods).insert(
          PausePeriodsCompanion.insert(
            challengeId: 'c1',
            startedOn: DateTime(2026, 8, 20),
          ),
        );

    final pause = await db.select(db.pausePeriods).getSingle();
    expect(pause.endedOn, isNull);
  });

  test('rejects a slot pointing at a missing challenge', () async {
    await expectLater(
      db.into(db.unveilSlots).insert(
            UnveilSlotsCompanion.insert(
              challengeId: 'ghost',
              slotIndex: 0,
              activityId: 'x',
              label: 'x',
              category: 'test',
              weight: 1,
            ),
          ),
      throwsA(anything),
    );
  });
}
