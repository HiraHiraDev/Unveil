import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/challenge_controller.dart';
import '../../providers/challenge_providers.dart';
import '../../theme/tokens.dart';

/// End of the run. Reached either by closing the final day or by the last day
/// passing — see `isChallengeOver`.
class ChallengeCompleteScreen extends ConsumerWidget {
  const ChallengeCompleteScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(challengeSummaryProvider(challengeId));
    if (summary == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Tokens.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                summary.isPerfect ? 'Komplet.' : 'Koniec.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Tokens.textHi,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${summary.lengthDays} dni za Tobą',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Tokens.textLo, fontSize: 15),
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat(value: '${summary.closedDays}', label: 'dni zamkniętych'),
                  _Stat(value: '${summary.unveilCount}', label: 'odsłon'),
                  _Stat(value: '${summary.longestStreak}', label: 'najdłuższa seria'),
                ],
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Tokens.active,
                  foregroundColor: Tokens.onActive,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () =>
                    ref.read(challengeControllerProvider).complete(challengeId),
                child: const Text('Zamknij i zapisz w historii'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Tokens.active,
            fontSize: 32,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Tokens.textLo, fontSize: 12)),
      ],
    );
  }
}
