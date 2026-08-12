import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/schedule.dart';
import 'package:unveil/domain/challenge/validation.dart';

void main() {
  group('slotCountFor', () {
    test('slot 0 lands on the start day', () {
      expect(slotCountFor(lengthDays: 1, intervalDays: 1), 1);
    });

    test('matches the documented configurations', () {
      expect(slotCountFor(lengthDays: 30, intervalDays: 1), 30);
      expect(slotCountFor(lengthDays: 30, intervalDays: 2), 15);
      expect(slotCountFor(lengthDays: 30, intervalDays: 3), 10);
      expect(slotCountFor(lengthDays: 7, intervalDays: 1), 7);
    });

    test('a trailing partial interval does not add a slot', () {
      // Days 1 and 3 unveil; day 4 exists but no slot falls on it.
      expect(slotCountFor(lengthDays: 4, intervalDays: 2), 2);
    });

    test('rejects a non-positive interval', () {
      expect(() => slotCountFor(lengthDays: 30, intervalDays: 0),
          throwsArgumentError);
    });
  });

  group('validateChallenge', () {
    ChallengeValidation check({
      int length = 30,
      int interval = 1,
      int pool = 33,
    }) =>
        validateChallenge(
          lengthDays: length,
          intervalDays: interval,
          resolvedPoolSize: pool,
        );

    test('accepts the maximum documented challenge', () {
      final result = check();
      expect(result, isA<ChallengeValid>());
      expect((result as ChallengeValid).slotCount, 30);
    });

    test('rejects a length above 30 days', () {
      expect(check(length: 31), isA<LengthOutOfRange>());
    });

    test('rejects a length below the minimum', () {
      expect(check(length: 2), isA<LengthOutOfRange>());
    });

    test('rejects an interval outside 1/2/3', () {
      expect(check(interval: 4), isA<IntervalNotAllowed>());
      expect(check(interval: 0), isA<IntervalNotAllowed>());
    });

    test('rejects when the resolved pool cannot fill every slot', () {
      final result = check(length: 30, interval: 1, pool: 29);
      expect(result, isA<NotEnoughActivities>());
      final failure = result as NotEnoughActivities;
      expect(failure.slotCount, 30);
      expect(failure.poolSize, 29);
    });

    test('the pool check is a guard for future catalog changes, not a live limit',
        () {
      // With today's catalog the check can never fire: the worst-case resolved
      // pool is 33 (ADR-0007) and length is capped at 30 days, so slots never
      // exceed 30. The code path still has to work, because shrinking the
      // catalog — or raising the length cap — would make it reachable.
      expect(check(length: 30, interval: 1, pool: 33), isA<ChallengeValid>());
      expect(check(length: 30, interval: 1, pool: 30), isA<ChallengeValid>());
      expect(check(length: 30, interval: 1, pool: 29), isA<NotEnoughActivities>());
    });

    test('a longer challenge at a wider interval still fits a small pool', () {
      expect(check(length: 30, interval: 3, pool: 10), isA<ChallengeValid>());
    });
  });
}
