import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/clock/effective_clock.dart';
import '../domain/date_utils.dart';
import 'repositories.dart';

/// Emits the local calendar day, then again at every local midnight.
///
/// Without this the screen would keep showing yesterday for a user who left
/// the app open across midnight — `DateTime.now()` read once at build time
/// never changes on its own.
///
/// Timers do not survive the app being backgrounded, so the app shell also
/// invalidates this on resume.
Stream<DateTime> _localDays() async* {
  while (true) {
    final now = DateTime.now();
    yield dateOnly(now);

    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    // A second past midnight, so a slow wake-up cannot land on the old day.
    await Future<void>.delayed(
      nextMidnight.difference(now) + const Duration(seconds: 1),
    );
  }
}

/// The date the whole app treats as "today", already passed through the
/// rollback guard (ADR-0003).
///
/// This provider owns the guard's side effect: every reading advances the
/// stored high-water mark. `recordSeenDate` never lowers it, so this cannot
/// loop and cannot be undone by winding the clock back.
final clockProvider = StreamProvider<ClockReading>((ref) async* {
  final appState = ref.watch(appStateRepositoryProvider);

  await for (final day in _localDays()) {
    final stored = await appState.load();
    final reading = readEffectiveDate(
      deviceNow: day,
      maxSeenLocalDate: stored.maxSeenLocalDate,
    );
    await appState.recordSeenDate(reading.highWaterMark);
    yield reading;
  }
});

/// Convenience view of [clockProvider] for the many widgets that only need the
/// date. Null while the first reading is still loading.
final todayProvider = Provider<DateTime?>(
  (ref) => ref.watch(clockProvider).value?.today,
);
