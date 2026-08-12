import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/challenge/challenge_plan.dart';
import 'package:unveil/domain/challenge/completion_log.dart';
import 'package:unveil/domain/challenge/day_state.dart';

import 'helpers.dart';

void main() {
  group('buildDayViews', () {
    final plan = planOf(lengthDays: 10, intervalDays: 1);

    test('produces one node per challenge day', () {
      final views = buildDayViews(plan, CompletionLog.empty(), day(5));
      expect(views, hasLength(10));
      expect(views.first.dayIndex, 0);
      expect(views.last.dayIndex, 9);
    });

    test('future days are locked', () {
      final views = buildDayViews(plan, CompletionLog.empty(), day(3));
      expect(views[5].state, DayState.locked);
      expect(views[5].isOverdue, isFalse);
    });

    test('a fully checked-off day is done', () {
      final log = completeDays(plan, [1, 2]);
      final views = buildDayViews(plan, log, day(3));
      expect(views[0].state, DayState.done);
      expect(views[1].state, DayState.done);
    });

    test('today is unveiled and flagged, not overdue', () {
      final views = buildDayViews(plan, CompletionLog.empty(), day(3));
      final today = views[2];
      expect(today.state, DayState.unveiled);
      expect(today.isToday, isTrue);
      expect(today.isOverdue, isFalse);
    });

    test('a missed past day is unveiled plus the overdue modifier', () {
      // The distinction that makes the overdue banner actionable: the state
      // stays one of the three, and "overdue" rides on top of it.
      final views = buildDayViews(plan, CompletionLog.empty(), day(4));
      final missed = views[1];
      expect(missed.state, DayState.unveiled);
      expect(missed.isOverdue, isTrue);
      expect(missed.isToday, isFalse);
    });

    test('exactly one node is today', () {
      final views = buildDayViews(plan, CompletionLog.empty(), day(6));
      expect(views.where((v) => v.isToday), hasLength(1));
    });

    test('carries per-day progress for the ring', () {
      final log = CompletionLog.fromEntries([
        (date: day(3), activityId: 'a0', isCompleted: true),
      ]);
      final views = buildDayViews(plan, log, day(3));
      expect(views[2].progress.required, 3);
      expect(views[2].progress.completed, 1);
    });

    test('marks which slot unveils on each day at interval 2', () {
      final wide = planOf(lengthDays: 10, intervalDays: 2);
      final views = buildDayViews(wide, CompletionLog.empty(), day(10));
      expect(views[0].unveiledSlotIndex, 0);
      expect(views[1].unveiledSlotIndex, isNull);
      expect(views[2].unveiledSlotIndex, 1);
    });

    test('paused days do not appear as nodes', () {
      final paused = planOf(
        lengthDays: 10,
        intervalDays: 1,
        pauses: [PauseWindow(startedOn: day(3), endedOn: day(6))],
      );
      final views = buildDayViews(paused, CompletionLog.empty(), day(8));
      expect(views, hasLength(10), reason: 'still 10 challenge days');
      expect(views.any((v) => v.date == day(3)), isFalse);
      expect(views.any((v) => v.date == day(5)), isFalse);
      expect(views[2].date, day(6), reason: 'day 3 of the run resumes on the 6th');
    });
  });
}
