import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/schedule.dart';
import 'package:unveil/domain/clock/effective_clock.dart';

import '../challenge/helpers.dart';

void main() {
  group('readEffectiveDate (ADR-0003)', () {
    test('takes the device date on a first run', () {
      final reading = readEffectiveDate(deviceNow: DateTime(2026, 3, 12, 14));
      expect(reading.today, DateTime(2026, 3, 12));
      expect(reading.wasRolledBack, isFalse);
    });

    test('strips the time component', () {
      final reading = readEffectiveDate(
        deviceNow: DateTime(2026, 3, 12, 23, 59, 59),
        maxSeenLocalDate: DateTime(2026, 3, 12),
      );
      expect(reading.today, DateTime(2026, 3, 12));
    });

    test('accepts the clock moving forward', () {
      final reading = readEffectiveDate(
        deviceNow: DateTime(2026, 3, 15),
        maxSeenLocalDate: DateTime(2026, 3, 12),
      );
      expect(reading.today, DateTime(2026, 3, 15));
      expect(reading.highWaterMark, DateTime(2026, 3, 15));
      expect(reading.wasRolledBack, isFalse);
    });

    test('freezes at the high-water mark when the clock is wound back', () {
      final reading = readEffectiveDate(
        deviceNow: DateTime(2026, 3, 5),
        maxSeenLocalDate: DateTime(2026, 3, 12),
      );
      expect(reading.today, DateTime(2026, 3, 12));
      expect(reading.wasRolledBack, isTrue);
    });

    test('never lowers the high-water mark', () {
      final reading = readEffectiveDate(
        deviceNow: DateTime(2026, 1, 1),
        maxSeenLocalDate: DateTime(2026, 3, 12),
      );
      expect(reading.highWaterMark, DateTime(2026, 3, 12));
    });
  });

  group('the guard actually protects the schedule', () {
    test('winding the clock back cannot un-unveil a day', () {
      final plan = planOf(lengthDays: 30, intervalDays: 1);
      final honest = readEffectiveDate(deviceNow: day(10));
      expect(unlockedSlotCount(plan, honest.today), 10);

      // User winds the clock back a week to "undo" missed days.
      final cheated = readEffectiveDate(
        deviceNow: day(3),
        maxSeenLocalDate: honest.highWaterMark,
      );
      expect(unlockedSlotCount(plan, cheated.today), 10,
          reason: 'progression must not move backwards');
    });

    test('a forward jump is deliberately not blocked', () {
      // Documented limitation, not an oversight: stopping this needs a trusted
      // time source, which an offline-first app does not have (ADR-0003).
      final plan = planOf(lengthDays: 30, intervalDays: 1);
      final reading = readEffectiveDate(
        deviceNow: day(20),
        maxSeenLocalDate: day(3),
      );
      expect(reading.wasRolledBack, isFalse);
      expect(unlockedSlotCount(plan, reading.today), 20);
    });
  });
}
