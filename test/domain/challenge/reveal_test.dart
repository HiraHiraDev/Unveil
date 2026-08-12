import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/challenge_plan.dart';
import 'package:unveil/domain/challenge/reveal.dart';

import 'helpers.dart';

void main() {
  group('pendingReveals', () {
    final plan = planOf(lengthDays: 30, intervalDays: 1);

    test('day one has a reveal waiting when nothing has been seen', () {
      final pending = pendingReveals(plan, -1, day(1));
      expect(pending.map((s) => s.index), [0]);
    });

    test('nothing pending once the day has been watched', () {
      expect(pendingReveals(plan, 0, day(1)), isEmpty);
    });

    test('a new day brings exactly one reveal', () {
      expect(pendingReveals(plan, 0, day(2)).map((s) => s.index), [1]);
    });

    test('a week away queues every missed reveal in order', () {
      // The point of tracking "seen" separately from "unlocked": days unveil
      // whether or not anyone was watching, but the moment still has to happen.
      final pending = pendingReveals(plan, 2, day(10));
      expect(pending.map((s) => s.index), [3, 4, 5, 6, 7, 8, 9]);
    });

    test('nothing is pending before the challenge starts', () {
      expect(pendingReveals(plan, -1, day(0)), isEmpty);
    });

    test('a wider cadence only reveals on its own days', () {
      final wide = planOf(lengthDays: 10, intervalDays: 2);
      expect(pendingReveals(wide, -1, day(1)).map((s) => s.index), [0]);
      expect(pendingReveals(wide, 0, day(2)), isEmpty);
      expect(pendingReveals(wide, 0, day(3)).map((s) => s.index), [1]);
    });

    test('paused days do not queue reveals', () {
      final paused = planOf(
        lengthDays: 20,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(8))],
      );
      // Days 1-2 unveiled, then the pause holds; nothing new until the resume.
      expect(pendingReveals(paused, 1, day(6)), isEmpty);
      expect(pendingReveals(paused, 1, day(8)).map((s) => s.index), [2]);
    });

    test('never exceeds the number of slots however long the absence', () {
      final pending = pendingReveals(plan, -1, day(500));
      expect(pending, hasLength(30));
    });
  });

  group('revealPace', () {
    test('a single reveal gets the full hero timing', () {
      expect(revealPace(1), const Duration(milliseconds: 900));
    });

    test('a long catch-up is shortened', () {
      // Seven reveals at full pace would be over six seconds of waiting before
      // the user can act — coming back must not feel like a penalty (ADR-0002).
      expect(revealPace(7), const Duration(milliseconds: 400));
    });

    test('the threshold sits at five', () {
      expect(revealPace(5), const Duration(milliseconds: 900));
      expect(revealPace(6), const Duration(milliseconds: 400));
    });
  });
}
