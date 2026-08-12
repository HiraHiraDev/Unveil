import '../date_utils.dart';
import 'challenge_plan.dart';
import 'completion.dart';
import 'completion_log.dart';

/// The three node states from SCOPE §3.
enum DayState {
  /// Not yet unveiled — a future day.
  locked,

  /// Unveiled but not fully checked off.
  unveiled,

  /// Every stacked activity for that day is done.
  done,
}

/// One node on the path.
///
/// [isToday] and [isOverdue] are modifiers layered on top of [state], not extra
/// states. An overdue day still *is* `unveiled`; it just also needs to be
/// findable, otherwise the "you have N days to close" banner points at nothing
/// the user can see.
class DayView {
  const DayView({
    required this.date,
    required this.dayIndex,
    required this.state,
    required this.progress,
    required this.isToday,
    required this.isOverdue,
    required this.isPaused,
    required this.unveiledSlotIndex,
  });

  final DateTime date;

  /// Position within the challenge, 0-based, ignoring paused days.
  final int dayIndex;
  final DayState state;
  final DayProgress progress;
  final bool isToday;
  final bool isOverdue;
  final bool isPaused;

  /// Slot unveiled on this day, or null if the cadence skips it.
  final int? unveiledSlotIndex;
}

/// Builds the full node list for the path screen: one entry per challenge day,
/// paused days excluded (they are not part of the run).
List<DayView> buildDayViews(
  ChallengePlan plan,
  CompletionLog log,
  DateTime today,
) {
  final target = dateOnly(today);
  final views = <DayView>[];

  var cursor = plan.startDate;
  var index = 0;
  while (index < plan.lengthDays) {
    if (plan.isPausedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
      continue;
    }

    final isToday = cursor == target;
    final isFuture = cursor.isAfter(target);
    final progress = isFuture
        ? const DayProgress(required: 0, completed: 0)
        : dayProgress(plan, log, cursor);

    final DayState state;
    if (isFuture) {
      state = DayState.locked;
    } else if (progress.isComplete) {
      state = DayState.done;
    } else {
      state = DayState.unveiled;
    }

    views.add(DayView(
      date: cursor,
      dayIndex: index,
      state: state,
      progress: progress,
      isToday: isToday,
      isOverdue: !isFuture && !isToday && !progress.isComplete,
      isPaused: false,
      unveiledSlotIndex:
          index % plan.intervalDays == 0 ? index ~/ plan.intervalDays : null,
    ));

    cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    index++;
  }

  return views;
}
