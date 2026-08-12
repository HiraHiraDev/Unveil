import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_routes.dart';
import '../../providers/challenge_providers.dart';
import '../../theme/tokens.dart';
import 'widgets/path_view.dart';

/// One challenge as a path of days — the running one or an archived one.
///
/// Nothing here knows which: everything comes from providers keyed by
/// [challengeId], and whether the days can still be edited is a property of
/// the challenge itself (`plan.isEditable`), not a flag passed in.
class PathScreen extends ConsumerWidget {
  const PathScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pathStateProvider(challengeId));
    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final todayIndex = state.days.indexWhere((d) => d.isToday);
    final title = state.isEditable && todayIndex >= 0
        ? 'Dzień ${todayIndex + 1} z ${state.plan.lengthDays}'
        : '${state.plan.lengthDays} dni';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (state.isEditable && state.streak > 0)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Text('🔥 ${state.streak}',
                    style: const TextStyle(fontSize: 16)),
              ),
            ),
          if (state.isEditable)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Ustawienia',
              onPressed: () => AppRoutes.openSettings(context),
            ),
        ],
      ),
      body: Column(
        children: [
          if (state.hasOverdue)
            _OverdueBanner(
              count: state.overdue.length,
              onTap: () => AppRoutes.openPlanner(
                  context, challengeId, state.overdue.first),
            ),
          Expanded(
            child: PathView(
              days: state.days,
              onTapDay: (day) =>
                  AppRoutes.openPlanner(context, challengeId, day.date),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tapping the banner jumps to the oldest unclosed day — the banner has to be
/// actionable, not just informative.
class _OverdueBanner extends StatelessWidget {
  const _OverdueBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.schedule, size: 18, color: Tokens.active),
              const SizedBox(width: 12),
              Expanded(
                // No blame language: closing a late day is a normal action,
                // not a penalty (ADR-0002).
                child: Text(
                  count == 1
                      ? '1 dzień do domknięcia'
                      : '$count dni do domknięcia',
                  style: const TextStyle(color: Tokens.textHi),
                ),
              ),
              const Icon(Icons.chevron_right, color: Tokens.textLo),
            ],
          ),
        ),
      ),
    );
  }
}
