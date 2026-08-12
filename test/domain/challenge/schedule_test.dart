import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/challenge_plan.dart';
import 'package:unveil/domain/challenge/schedule.dart';
import 'package:unveil/domain/challenge/stacking.dart';

import 'helpers.dart';

void main() {
  group('effectiveDayIndex', () {
    final plan = planOf(lengthDays: 10, intervalDays: 1);

    test('start day is index 0', () {
      expect(effectiveDayIndex(plan, day(1)), 0);
    });

    test('is negative before the challenge starts', () {
      expect(effectiveDayIndex(plan, day(0)), -1);
    });

    test('counts calendar days when nothing is paused', () {
      expect(effectiveDayIndex(plan, day(5)), 4);
    });
  });

  group('unlockedSlotCount', () {
    test('interval 1 unlocks one slot per day', () {
      final plan = planOf(lengthDays: 10, intervalDays: 1);
      expect(unlockedSlotCount(plan, day(1)), 1);
      expect(unlockedSlotCount(plan, day(4)), 4);
    });

    test('interval 2 unlocks every other day', () {
      final plan = planOf(lengthDays: 10, intervalDays: 2);
      expect(unlockedSlotCount(plan, day(1)), 1);
      expect(unlockedSlotCount(plan, day(2)), 1);
      expect(unlockedSlotCount(plan, day(3)), 2);
      expect(unlockedSlotCount(plan, day(5)), 3);
    });

    test('nothing is unlocked before the start', () {
      final plan = planOf(lengthDays: 10, intervalDays: 1);
      expect(unlockedSlotCount(plan, day(0)), 0);
    });

    test('never exceeds the number of slots, however long the user waits', () {
      final plan = planOf(lengthDays: 10, intervalDays: 1);
      expect(unlockedSlotCount(plan, day(500)), 10);
    });

    test('an absence unlocks everything missed at once', () {
      // ADR-0002: days unveil whether or not anyone was watching.
      final plan = planOf(lengthDays: 30, intervalDays: 1);
      expect(unlockedSlotCount(plan, day(12)), 12);
    });
  });

  group('pauses', () {
    test('a paused day does not advance the schedule', () {
      final plan = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      // Days 3, 4, 5 are paused; day 6 is the resume day and counts again.
      expect(unlockedSlotCount(plan, day(2)), 2);
      expect(unlockedSlotCount(plan, day(3)), 2);
      expect(unlockedSlotCount(plan, day(5)), 2);
      expect(unlockedSlotCount(plan, day(6)), 3);
    });

    test('an open pause holds the schedule indefinitely', () {
      final plan = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3))],
      );
      expect(unlockedSlotCount(plan, day(3)), 2);
      expect(unlockedSlotCount(plan, day(40)), 2);
    });

    test('a pause opened and closed the same day costs nothing', () {
      final plan = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(3))],
      );
      expect(unlockedSlotCount(plan, day(5)), 5);
    });

    test('pausing shifts the projected end date out by the paused days', () {
      final unpaused = planOf(lengthDays: 10, intervalDays: 1);
      final paused = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      expect(projectedEndDate(unpaused, day(10)), day(10));
      expect(projectedEndDate(paused, day(10)), day(13));
    });

    test('counts paused days through a date', () {
      final plan = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      expect(pausedDaysThrough(plan, day(10)), 3);
    });
  });

  group('unveilDateForSlot', () {
    test('is the inverse of unlockedSlotCount without pauses', () {
      final plan = planOf(lengthDays: 30, intervalDays: 2);
      for (var slot = 0; slot < plan.slots.length; slot++) {
        final date = unveilDateForSlot(plan, slot);
        expect(unlockedSlotCount(plan, date), slot + 1,
            reason: 'slot $slot on $date');
      }
    });

    test('skips over paused days', () {
      final plan = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      expect(unveilDateForSlot(plan, 0), day(1));
      expect(unveilDateForSlot(plan, 1), day(2));
      // Slot 2 would have been day 3, but the pause pushes it to the resume day.
      expect(unveilDateForSlot(plan, 2), day(6));
    });
  });

  group('stacking', () {
    test('required activities accumulate and are never replaced', () {
      final plan = planOf(lengthDays: 10, intervalDays: 1);
      final atDay3 = requiredSlotsOn(plan, day(3)).map((s) => s.index).toList();
      final atDay7 = requiredSlotsOn(plan, day(7)).map((s) => s.index).toList();

      expect(atDay3, [0, 1, 2]);
      expect(atDay7.take(3), atDay3, reason: 'earlier days must still be there');
      expect(atDay7, [0, 1, 2, 3, 4, 5, 6]);
    });

    test('by the last day everything is required at once', () {
      final plan = planOf(lengthDays: 30, intervalDays: 1);
      expect(requiredSlotsOn(plan, day(30)), hasLength(30));
    });

    test('nothing is required before the challenge starts', () {
      final plan = planOf(lengthDays: 10, intervalDays: 1);
      expect(requiredSlotsOn(plan, day(0)), isEmpty);
    });

    test('slotsUnveiledOn returns one slot on a normal day', () {
      final plan = planOf(lengthDays: 10, intervalDays: 1);
      final unveiled = slotsUnveiledOn(plan, day(4));
      expect(unveiled.map((s) => s.index), [3]);
    });

    test('slotsUnveiledOn is empty on a day the cadence skips', () {
      final plan = planOf(lengthDays: 10, intervalDays: 2);
      expect(slotsUnveiledOn(plan, day(2)), isEmpty);
      expect(slotsUnveiledOn(plan, day(3)).map((s) => s.index), [1]);
    });

    test('returns several slots on the resume day after a long pause', () {
      // The reveal queue needs to know how many to replay in a row.
      final plan = planOf(
        lengthDays: 20,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(9))],
      );
      expect(slotsUnveiledOn(plan, day(9)).map((s) => s.index), [2]);
    });
  });
}
