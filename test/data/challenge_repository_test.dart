import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/data/app_state_repository.dart';
import 'package:unveil/data/challenge_repository.dart';
import 'package:unveil/data/database.dart';
import 'package:unveil/domain/catalog/catalog.dart';
import 'package:unveil/domain/challenge/completion.dart';
import 'package:unveil/domain/challenge/reveal.dart';
import 'package:unveil/domain/challenge/schedule.dart';
import 'package:unveil/domain/challenge/stacking.dart';
import 'package:unveil/domain/challenge/streak.dart';
import 'package:unveil/domain/challenge/validation.dart';
import 'package:unveil/domain/services/challenge_creation_service.dart';

void main() {
  late UnveilDatabase db;
  late ChallengeRepository repo;
  late ChallengeCreationService service;
  late Catalog catalog;

  final start = DateTime(2026, 3, 9);
  DateTime day(int n) => DateTime(2026, 3, 9 + (n - 1));

  setUp(() {
    db = UnveilDatabase(NativeDatabase.memory());
    repo = ChallengeRepository(db);
    catalog =
        Catalog.fromJsonString(File('assets/catalog.json').readAsStringSync());
    service = ChallengeCreationService(
      repository: repo,
      catalog: catalog,
      idFactory: () => 'challenge-1',
      seedSource: Random(1),
    );
  });
  tearDown(() => db.close());

  Future<ChallengeCreationResult> createDefault({
    int length = 30,
    int interval = 1,
    int? seed,
  }) =>
      service.create(
        startDate: start,
        lengthDays: length,
        intervalDays: interval,
        seed: seed,
      );

  group('creating a challenge', () {
    test('writes the challenge and its whole schedule', () async {
      final result = await createDefault();
      expect(result, isA<ChallengeCreated>());

      final plan = await repo.loadActivePlan();
      expect(plan, isNotNull);
      expect(plan!.slots, hasLength(30));
      expect(plan.slots.map((s) => s.activityId).toSet(), hasLength(30));
    });

    test('stores the activity snapshot, not just the id', () async {
      await createDefault();
      final plan = await repo.loadActivePlan();
      for (final slot in plan!.slots) {
        expect(slot.label, isNotEmpty);
        expect(slot.category, isNotEmpty);
        expect(slot.weight, inInclusiveRange(1, 3));
      }
    });

    test('history survives the catalog changing underneath it', () async {
      // The reason slots carry a snapshot: a stored challenge must stay
      // readable even if catalog.json is edited afterwards.
      await createDefault();
      final plan = await repo.loadActivePlan();
      final labels = plan!.slots.map((s) => s.label).toList();

      final shrunk = Catalog.fromActivities(catalog.activities.take(5).toList());
      expect(shrunk.size, 5);

      final reloaded = await repo.loadActivePlan();
      expect(reloaded!.slots.map((s) => s.label), labels);
    });

    test('refuses a second challenge while one is running', () async {
      await createDefault();
      final second = await createDefault();
      expect(second, isA<ChallengeAlreadyRunning>());
    });

    test('rejects invalid parameters before writing anything', () async {
      final result = await service.create(
        startDate: start,
        lengthDays: 45,
        intervalDays: 1,
      );
      expect(result, isA<ChallengeRejected>());
      expect((result as ChallengeRejected).reason, isA<LengthOutOfRange>());
      expect(await repo.loadActivePlan(), isNull);
    });

    test('the stored seed reproduces the same sequence', () async {
      await createDefault(seed: 12345);
      final first =
          (await repo.loadActivePlan())!.slots.map((s) => s.activityId).toList();

      final db2 = UnveilDatabase(NativeDatabase.memory());
      final repo2 = ChallengeRepository(db2);
      await ChallengeCreationService(
        repository: repo2,
        catalog: catalog,
        idFactory: () => 'challenge-2',
      ).create(
        startDate: start,
        lengthDays: 30,
        intervalDays: 1,
        seed: 12345,
      );
      final second =
          (await repo2.loadActivePlan())!.slots.map((s) => s.activityId).toList();
      await db2.close();

      expect(second, first);
    });

    test('reports the guaranteed pool floor, not a lucky sample', () {
      expect(service.guaranteedPoolSize(), 33);
    });
  });

  group('completions', () {
    test('toggling a completion round-trips through the log', () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;
      final activity = plan.slots.first.activityId;

      await repo.setCompletion(
        challengeId: plan.id,
        activityId: activity,
        date: day(1),
        isCompleted: true,
      );

      final log = await repo.loadCompletions(plan.id);
      expect(log.isCompleted(day(1), activity), isTrue);
      expect(isDayComplete(plan, log, day(1)), isTrue);
    });

    test('unchecking clears the completion timestamp', () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;
      final activity = plan.slots.first.activityId;

      await repo.setCompletion(
          challengeId: plan.id,
          activityId: activity,
          date: day(1),
          isCompleted: true);
      await repo.setCompletion(
          challengeId: plan.id,
          activityId: activity,
          date: day(1),
          isCompleted: false);

      final rows = await db.select(db.dailyCompletions).get();
      expect(rows, hasLength(1), reason: 'the row stays, the flag flips');
      expect(rows.single.isCompleted, isFalse);
      expect(rows.single.completedAt, null);
    });

    test('retro-checking a past day repairs the streak end to end', () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;

      Future<void> completeDay(int n) async {
        for (final slot in requiredSlotsOn(plan, day(n))) {
          await repo.setCompletion(
            challengeId: plan.id,
            activityId: slot.activityId,
            date: day(n),
            isCompleted: true,
          );
        }
      }

      await completeDay(1);
      await completeDay(3);
      var log = await repo.loadCompletions(plan.id);
      expect(currentStreak(plan, log, day(3)), 1);

      await completeDay(2);
      log = await repo.loadCompletions(plan.id);
      expect(currentStreak(plan, log, day(3)), 3);
    });
  });

  group('pausing', () {
    test('pausing holds the schedule, resuming shifts it out', () async {
      await createDefault();
      var plan = (await repo.loadActivePlan())!;
      expect(unlockedSlotCount(plan, day(5)), 5);

      await repo.pause(plan.id, day(3));
      plan = (await repo.loadActivePlan())!;
      expect(unlockedSlotCount(plan, day(5)), 2,
          reason: 'days 3 and 4 are paused');

      await repo.resume(plan.id, day(6));
      plan = (await repo.loadActivePlan())!;
      expect(unlockedSlotCount(plan, day(6)), 3);
      expect(projectedEndDate(plan, day(6)), day(33));
    });

    test('a paused challenge is still the active one', () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;
      await repo.pause(plan.id, day(3));
      expect(await repo.loadActivePlan(), isNotNull);
    });

    test('resuming closes only the open window', () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;
      await repo.pause(plan.id, day(3));
      await repo.resume(plan.id, day(5));
      await repo.pause(plan.id, day(8));
      await repo.resume(plan.id, day(9));

      final reloaded = (await repo.loadActivePlan())!;
      expect(reloaded.pauses, hasLength(2));
      expect(reloaded.pauses.every((p) => !p.isOpen), isTrue);
    });
  });

  group('history', () {
    test('a completed challenge leaves the active slot and enters history',
        () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;
      await repo.setStatus(plan.id, ChallengeStatus.completed);

      expect(await repo.loadActivePlan(), isNull);
      final history = await repo.loadHistory();
      expect(history, hasLength(1));
      expect(history.single.slots, hasLength(30));
    });

    test('a new challenge can start once the previous one is closed', () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;
      await repo.setStatus(plan.id, ChallengeStatus.abandoned);

      final result = await ChallengeCreationService(
        repository: repo,
        catalog: catalog,
        idFactory: () => 'challenge-2',
      ).create(startDate: start, lengthDays: 10, intervalDays: 1);
      expect(result, isA<ChallengeCreated>());
    });
  });

  group('clock guard persistence', () {
    test('the high-water mark only ever moves forward', () async {
      final appState = AppStateRepository(db);
      await appState.recordSeenDate(DateTime(2026, 3, 12));
      await appState.recordSeenDate(DateTime(2026, 3, 5));
      expect((await appState.load()).maxSeenLocalDate, DateTime(2026, 3, 12));

      await appState.recordSeenDate(DateTime(2026, 3, 20));
      expect((await appState.load()).maxSeenLocalDate, DateTime(2026, 3, 20));
    });
  });

  group('reveal tracking', () {
    test('a fresh challenge has seen nothing', () async {
      await createDefault();
      expect(await repo.seenThroughSlot('challenge-1'), -1);
    });

    test('marking reveals seen moves the marker forward', () async {
      await createDefault();
      await repo.markRevealsSeen('challenge-1', 0);
      expect(await repo.seenThroughSlot('challenge-1'), 0);
      await repo.markRevealsSeen('challenge-1', 4);
      expect(await repo.seenThroughSlot('challenge-1'), 4);
    });

    test('the marker never moves backwards', () async {
      // A stale write from an interrupted queue must not make the user sit
      // through reveals they already watched.
      await createDefault();
      await repo.markRevealsSeen('challenge-1', 6);
      await repo.markRevealsSeen('challenge-1', 2);
      expect(await repo.seenThroughSlot('challenge-1'), 6);
    });

    test('pending reveals drain as they are watched', () async {
      await createDefault();
      final plan = (await repo.loadActivePlan())!;

      expect(pendingReveals(plan, await repo.seenThroughSlot(plan.id), day(3)),
          hasLength(3));

      await repo.markRevealsSeen(plan.id, 1);
      expect(pendingReveals(plan, await repo.seenThroughSlot(plan.id), day(3))
          .map((s) => s.index), [2]);

      await repo.markRevealsSeen(plan.id, 2);
      expect(pendingReveals(plan, await repo.seenThroughSlot(plan.id), day(3)),
          isEmpty);
    });
  });
}
