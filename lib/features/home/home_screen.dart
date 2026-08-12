import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_routes.dart';
import '../../domain/challenge/challenge_plan.dart';
import '../../domain/challenge/schedule.dart';
import '../../domain/date_utils.dart';
import '../../providers/challenge_providers.dart';
import '../../providers/history_providers.dart';
import '../../theme/tokens.dart';

/// Root of the app. Always reachable — everything else is pushed on top, so
/// the back gesture returns here without any extra machinery.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeId = ref.watch(activeChallengeIdProvider).value;
    final history = ref.watch(historyProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Unveil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (activeId != null)
            _ActiveTile(challengeId: activeId)
          else
            const _NewChallengeTile(),
          if (history.isNotEmpty) ...[
            const SizedBox(height: 32),
            const Text(
              'MINIONE',
              style: TextStyle(
                color: Tokens.textLo,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            for (final plan in history) _PastTile(plan: plan),
          ],
        ],
      ),
    );
  }
}

/// The running challenge.
///
/// Carries the reveal signal. Since the home screen now sits in front of the
/// unveil (ADR-0009), this badge is the only thing stopping the moment from
/// being missed — it is a requirement, not decoration.
class _ActiveTile extends ConsumerWidget {
  const _ActiveTile({required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pathStateProvider(challengeId));
    final pending = ref.watch(pendingRevealsProvider(challengeId));
    final isOver = ref.watch(challengeOverProvider(challengeId));

    if (state == null) {
      return const _Tile(child: Center(child: CircularProgressIndicator()));
    }

    final dayIndex = state.days.indexWhere((d) => d.isToday);
    final isPaused = state.plan.isPausedOn(state.today);

    return _Tile(
      accent: pending.isNotEmpty,
      onTap: () {
        if (isOver) {
          AppRoutes.openChallengeSummary(context, challengeId);
        } else if (pending.isNotEmpty) {
          AppRoutes.openReveal(context, challengeId);
        } else {
          AppRoutes.openChallenge(context, challengeId);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isOver
                      ? 'Challenge dobiegł końca'
                      : isPaused
                          ? 'Wstrzymany'
                          : 'Dzień ${dayIndex + 1} z ${state.plan.lengthDays}',
                  style: const TextStyle(
                    color: Tokens.textHi,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (state.streak > 0)
                Text('🔥 ${state.streak}',
                    style: const TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 12),
          if (pending.isNotEmpty)
            _RevealBadge(count: pending.length)
          else if (isOver)
            const _Hint('Podsumuj i zapisz w historii')
          else if (state.hasOverdue)
            _Hint('${state.overdue.length} dni do domknięcia')
          else
            const _Hint('Wszystko odsłonięte na dziś'),
        ],
      ),
    );
  }
}

class _RevealBadge extends StatelessWidget {
  const _RevealBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Tokens.active,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        count == 1 ? 'Czeka nowa odsłona' : 'Czeka $count odsłon',
        style: const TextStyle(
          color: Tokens.onActive,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NewChallengeTile extends StatelessWidget {
  const _NewChallengeTile();

  @override
  Widget build(BuildContext context) {
    return _Tile(
      onTap: () => AppRoutes.openNewChallenge(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nowy challenge',
            style: TextStyle(
              color: Tokens.textHi,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const _Hint('Wybierz długość i tempo odsłon'),
        ],
      ),
    );
  }
}

class _PastTile extends ConsumerWidget {
  const _PastTile({required this.plan});

  final ChallengePlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(challengeSummaryProvider(plan.id));
    final end = projectedEndDate(plan, plan.startDate);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Tile(
        compact: true,
        onTap: () => AppRoutes.openChallenge(context, plan.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${plan.lengthDays} dni · co ${plan.intervalDays} d',
              style: const TextStyle(
                color: Tokens.textHi,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            _Hint(
              '${dateKey(plan.startDate)} → ${dateKey(end)}'
              '${summary == null ? '' : ' · ${summary.closedDays}/${summary.lengthDays} zamkniętych'}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.child,
    this.onTap,
    this.accent = false,
    this.compact = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(compact ? 16 : 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accent ? Tokens.active : Tokens.border,
              width: accent ? 2 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(color: Tokens.textLo, fontSize: 13));
}
