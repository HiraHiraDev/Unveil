import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/challenge_controller.dart';
import '../../providers/history_providers.dart';
import '../../providers/challenge_providers.dart';
import '../../providers/clock_providers.dart';
import '../../theme/tokens.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final plan = ref.watch(activePlanProvider);
    final today = ref.watch(todayProvider);
    final isPaused = plan != null && today != null && plan.isPausedOn(today);

    return Scaffold(
      appBar: AppBar(title: const Text('Ustawienia')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (app) => ListView(
          children: [
            SwitchListTile(
              title: const Text('Poranne powiadomienie'),
              subtitle: const Text(
                'Odsłona czeka — bez tego trzeba pamiętać samemu',
                style: TextStyle(color: Tokens.textLo),
              ),
              value: app.notificationsEnabled,
              onChanged: (v) => ref
                  .read(appSettingsControllerProvider)
                  .setNotificationsEnabled(v),
            ),
            ListTile(
              enabled: app.notificationsEnabled,
              title: const Text('Pora'),
              subtitle: Text(
                '${app.notifyAtHour.toString().padLeft(2, '0')}:'
                '${app.notifyAtMinute.toString().padLeft(2, '0')}',
                style: const TextStyle(color: Tokens.textLo),
              ),
              trailing: const Icon(Icons.schedule, size: 20),
              onTap: !app.notificationsEnabled
                  ? null
                  : () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: app.notifyAtHour,
                          minute: app.notifyAtMinute,
                        ),
                      );
                      if (picked == null) return;
                      await ref
                          .read(appSettingsControllerProvider)
                          .setNotificationTime(
                            hour: picked.hour,
                            minute: picked.minute,
                          );
                    },
            ),
            const Divider(),
            if (plan != null && today != null) ...[
              ListTile(
                title: Text(isPaused ? 'Wznów challenge' : 'Wstrzymaj challenge'),
                subtitle: Text(
                  isPaused
                      ? 'Odsłony ruszą dalej od dziś'
                      : 'Odsłony stoją, termin przesuwa się o czas przerwy',
                  style: const TextStyle(color: Tokens.textLo),
                ),
                trailing: Icon(isPaused ? Icons.play_arrow : Icons.pause),
                onTap: () {
                  final controller = ref.read(challengeControllerProvider);
                  isPaused
                      ? controller.resume(plan.id, today)
                      : controller.pause(plan.id, today);
                },
              ),
              ListTile(
                title: const Text(
                  'Porzuć challenge',
                  style: TextStyle(color: Colors.redAccent),
                ),
                subtitle: const Text(
                  'Trafi do historii jako porzucony. Nie da się cofnąć.',
                  style: TextStyle(color: Tokens.textLo),
                ),
                onTap: () => _confirmAbandon(context, ref, plan.id),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAbandon(
    BuildContext context,
    WidgetRef ref,
    String challengeId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Porzucić challenge?'),
        content: const Text(
          'Postęp zostaje w historii, ale challenge się kończy. '
          'Tej operacji nie da się cofnąć.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Anuluj'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Porzuć',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(challengeControllerProvider).abandon(challengeId);
    if (context.mounted) Navigator.of(context).pop();
  }
}
