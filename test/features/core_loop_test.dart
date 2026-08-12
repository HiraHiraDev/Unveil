import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/app.dart';
import 'package:unveil/data/database.dart';
import 'package:unveil/domain/catalog/catalog.dart';
import 'package:unveil/domain/challenge/challenge_plan.dart';
import 'package:unveil/domain/challenge/completion_log.dart';
import 'package:unveil/domain/challenge/day_state.dart';
import 'package:unveil/domain/challenge/stacking.dart';
import 'package:unveil/domain/clock/effective_clock.dart';
import 'package:unveil/features/path/widgets/node_button.dart';
import 'package:unveil/features/planner/widgets/progress_ring.dart';
import 'package:unveil/providers/challenge_providers.dart';
import 'package:unveil/providers/clock_providers.dart';
import 'package:unveil/providers/history_providers.dart';
import 'package:unveil/providers/repositories.dart';

/// Widget-level wiring: routing, rendering and navigation.
///
/// Deliberately free of a database for the challenge itself. Drift's stream
/// layer schedules timers that flutter_test's fake clock will not run, and its
/// dispose path leaves one pending — a widget test built on live queries
/// **hangs rather than fails**, which is very hard to diagnose. Persistence is
/// covered end to end in `test/data/challenge_repository_test`.
///
/// Every provider backed by a drift stream must be overridden here. The list
/// grows with each screen; missing one does not error, it hangs.
void main() {
  final today = DateTime(2026, 3, 9);
  DateTime day(int n) => DateTime(2026, 3, 9 + (n - 1));

  // The setup screen needs a real creation service (for the capacity floor),
  // which needs a database. One-shot reads only — nothing subscribes.
  late UnveilDatabase db;
  setUp(() => db = UnveilDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Catalog realCatalog() =>
      Catalog.fromJsonString(File('assets/catalog.json').readAsStringSync());

  ChallengePlan planOf({
    String id = 'c1',
    int lengthDays = 10,
    int intervalDays = 1,
    ChallengeLifecycle status = ChallengeLifecycle.active,
  }) {
    return ChallengePlan(
      id: id,
      status: status,
      startDate: today,
      lengthDays: lengthDays,
      intervalDays: intervalDays,
      slots: List.generate(
        lengthDays ~/ intervalDays,
        (i) => PlannedSlot(
          index: i,
          activityId: 'a$i',
          label: 'Activity $i',
          category: ['movement', 'food', 'mind'][i % 3],
          weight: (i % 3) + 1,
        ),
      ),
    );
  }

  CompletionLog completeDaysFor(ChallengePlan plan, List<int> dayNumbers) {
    final entries = <({DateTime date, String activityId, bool isCompleted})>[];
    for (final n in dayNumbers) {
      for (final slot in requiredSlotsOn(plan, day(n))) {
        entries.add(
            (date: day(n), activityId: slot.activityId, isCompleted: true));
      }
    }
    return CompletionLog.fromEntries(entries);
  }

  /// [seenThrough] steers the reveal queue: the default marks every unveil as
  /// already watched. Pass -1 to exercise the reveal signal and screen.
  Future<void> pumpApp(
    WidgetTester tester, {
    ChallengePlan? active,
    List<ChallengePlan> history = const [],
    CompletionLog? log,
    DateTime? now,
    int seenThrough = 999,
  }) async {
    final date = now ?? today;
    final all = [?active, ...history];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          catalogProvider.overrideWith((ref) async => realCatalog()),
          clockProvider.overrideWith(
            (ref) => Stream.value(ClockReading(
              today: date,
              highWaterMark: date,
              wasRolledBack: false,
            )),
          ),
          activeChallengeIdProvider
              .overrideWith((ref) => Stream.value(active?.id)),
          challengePlanProvider.overrideWith((ref, id) =>
              Stream.value(all.where((p) => p.id == id).firstOrNull)),
          completionLogProvider.overrideWith(
              (ref, id) => Stream.value(log ?? CompletionLog.empty())),
          seenThroughSlotProvider
              .overrideWith((ref, id) => Stream.value(seenThrough)),
          historyProvider.overrideWith((ref) async => history),
          appStateProvider.overrideWith((ref) => Stream.value(
                const AppState(
                  id: 1,
                  notifyAtHour: 7,
                  notifyAtMinute: 0,
                  notificationsEnabled: true,
                ),
              )),
        ],
        child: const UnveilApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('home screen', () {
    testWidgets('is the root and offers a new challenge when nothing runs',
        (tester) async {
      await pumpApp(tester);
      expect(find.text('Unveil'), findsOneWidget);
      expect(find.text('Nowy challenge'), findsOneWidget);
      expect(find.byType(NodeButton), findsNothing);
    });

    testWidgets('the new-challenge tile opens setup', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Nowy challenge'));
      await tester.pumpAndSettle();
      expect(find.text('New challenge'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
    });

    testWidgets('shows progress of the running challenge', (tester) async {
      await pumpApp(tester, active: planOf());
      expect(find.text('Dzień 1 z 10'), findsOneWidget);
    });

    testWidgets('lists past challenges under the active one', (tester) async {
      await pumpApp(
        tester,
        active: planOf(),
        history: [
          planOf(id: 'old', lengthDays: 7, status: ChallengeLifecycle.completed)
        ],
      );
      expect(find.text('MINIONE'), findsOneWidget);
      expect(find.textContaining('7 dni · co 1 d'), findsOneWidget);
    });

    testWidgets('flags a waiting unveil — the whole point of ADR-0009',
        (tester) async {
      // The home screen now sits in front of the reveal, so this badge is the
      // only thing keeping the moment from being missed.
      await pumpApp(tester, active: planOf(), seenThrough: -1);
      expect(find.text('Czeka nowa odsłona'), findsOneWidget);
    });

    testWidgets('a waiting unveil opens the reveal, not the path',
        (tester) async {
      await pumpApp(tester, active: planOf(), seenThrough: -1);
      await tester.tap(find.text('Czeka nowa odsłona'));
      await tester.pumpAndSettle();

      expect(find.text('DZIEŃ 1'), findsOneWidget);
      expect(find.text('Activity 0'), findsOneWidget);
      expect(find.byType(NodeButton), findsNothing);
    });

    testWidgets('with nothing pending the tile opens the path', (tester) async {
      await pumpApp(tester, active: planOf());
      await tester.tap(find.text('Dzień 1 z 10'));
      await tester.pumpAndSettle();
      expect(find.byType(NodeButton), findsWidgets);
    });
  });

  group('reveal queue', () {
    testWidgets('a week away replays the missed unveils one at a time',
        (tester) async {
      await pumpApp(
          tester, active: planOf(), now: day(5), seenThrough: 0);

      expect(find.text('Czeka 4 odsłon'), findsOneWidget);
      await tester.tap(find.text('Czeka 4 odsłon'));
      await tester.pumpAndSettle();

      expect(find.text('1 z 4'), findsOneWidget);
      expect(find.text('DZIEŃ 2'), findsOneWidget);
      expect(find.text('Dalej'), findsOneWidget);
    });

    testWidgets('a single unveil offers the closing action', (tester) async {
      await pumpApp(tester, active: planOf(), seenThrough: -1);
      await tester.tap(find.text('Czeka nowa odsłona'));
      await tester.pumpAndSettle();

      expect(find.text('Dorzucam do stosu'), findsOneWidget);
      expect(find.textContaining(' z '), findsNothing,
          reason: 'no counter when there is only one');
    });
  });

  group('path and planner', () {
    Future<void> openPath(WidgetTester tester, {DateTime? now}) async {
      await pumpApp(tester, active: planOf(), now: now);
      await tester.tap(find.textContaining('Dzień '));
      await tester.pumpAndSettle();
    }

    testWidgets('exactly one node is marked as today', (tester) async {
      await openPath(tester);
      final todayNodes = tester
          .widgetList<NodeButton>(find.byType(NodeButton))
          .where((n) => n.day.isToday);
      expect(todayNodes, hasLength(1));
    });

    testWidgets('tapping today opens the planner with the stacked list',
        (tester) async {
      await openPath(tester);
      await tester.tap(
        find.byWidgetPredicate((w) => w is NodeButton && w.day.isToday),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dzisiaj'), findsOneWidget);
      expect(
        find.descendant(
            of: find.byType(ProgressRing), matching: find.text('0/1')),
        findsOneWidget,
        reason: 'day 1 stacks one item',
      );
      expect(find.text('Activity 0'), findsOneWidget);
    });

    testWidgets('a locked future day cannot be opened', (tester) async {
      await openPath(tester);
      final locked =
          find.byWidgetPredicate((w) => w is NodeButton && w.day.dayIndex == 2);
      expect(tester.widget<NodeButton>(locked).day.state, DayState.locked);

      await tester.tap(locked, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Dzisiaj'), findsNothing);
    });

    testWidgets('overdue days surface a banner that opens the oldest',
        (tester) async {
      await openPath(tester, now: day(5));
      expect(find.text('4 dni do domknięcia'), findsOneWidget);

      await tester.tap(find.text('4 dni do domknięcia'));
      await tester.pumpAndSettle();
      expect(find.text('2026-03-09'), findsOneWidget);
    });

    testWidgets('the planner groups the stack into collapsible sections',
        (tester) async {
      final plan = planOf();
      await pumpApp(
        tester,
        active: plan,
        log: completeDaysFor(plan, []),
        now: day(4),
      );
      await tester.tap(find.textContaining('Dzień '));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate((w) => w is NodeButton && w.day.isToday),
      );
      await tester.pumpAndSettle();

      expect(find.text('MOVEMENT'), findsOneWidget);
      expect(find.text('FOOD'), findsOneWidget);
      expect(find.text('Activity 1'), findsOneWidget);

      await tester.tap(find.text('FOOD'));
      await tester.pumpAndSettle();
      expect(find.text('Activity 1'), findsNothing,
          reason: 'collapsing hides the section body');
    });
  });

  group('archived challenges are read-only', () {
    final archived =
        planOf(id: 'old', status: ChallengeLifecycle.completed, lengthDays: 5);

    Future<void> openArchived(WidgetTester tester) async {
      await pumpApp(tester, history: [archived], now: day(20));
      await tester.tap(find.textContaining('5 dni · co 1 d'));
      await tester.pumpAndSettle();
    }

    testWidgets('a past challenge opens as a path', (tester) async {
      await openArchived(tester);
      expect(find.byType(NodeButton), findsWidgets);
      expect(find.text('5 dni'), findsOneWidget,
          reason: 'no "day X of N" — the run is over');
    });

    testWidgets('no overdue banner on a finished run', (tester) async {
      // Nothing was ever closed, but a finished challenge owes nothing.
      await openArchived(tester);
      expect(find.textContaining('do domknięcia'), findsNothing);
    });

    testWidgets('its planner cannot be edited', (tester) async {
      // The hole this whole change exposes: before it, the planner always
      // allowed ticking, because history was unreachable from a path.
      await openArchived(tester);
      await tester.tap(find.byType(NodeButton).first);
      await tester.pumpAndSettle();

      final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox));
      expect(boxes, isNotEmpty);
      expect(boxes.every((c) => c.onChanged == null), isTrue,
          reason: 'archived challenges are a record, not a to-do list');
    });

    testWidgets('settings are not offered for an archived challenge',
        (tester) async {
      await openArchived(tester);
      expect(find.byIcon(Icons.settings_outlined), findsNothing);
    });
  });
}
