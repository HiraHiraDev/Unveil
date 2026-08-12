import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/challenge/schedule.dart';
import '../../domain/challenge/validation.dart';
import '../../domain/services/challenge_creation_service.dart';
import '../../providers/repositories.dart';
import '../../theme/tokens.dart';

/// Setup: start date, length, cadence. The only screen that can create a
/// challenge, and the only place the pool capacity matters.
class CreateChallengeScreen extends ConsumerStatefulWidget {
  const CreateChallengeScreen({super.key});

  @override
  ConsumerState<CreateChallengeScreen> createState() =>
      _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends ConsumerState<CreateChallengeScreen> {
  DateTime _startDate = DateTime.now();
  int _lengthDays = 30;
  int _intervalDays = 1;
  bool _busy = false;
  String? _error;

  int get _slotCount =>
      slotCountFor(lengthDays: _lengthDays, intervalDays: _intervalDays);

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: now.subtract(const Duration(days: 7)),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final service = await ref.read(challengeCreationServiceProvider.future);
    final result = await service.create(
      startDate: _startDate,
      lengthDays: _lengthDays,
      intervalDays: _intervalDays,
    );

    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = switch (result) {
        ChallengeCreated() => null,
        ChallengeAlreadyRunning() => 'A challenge is already running.',
        ChallengeRejected(reason: final r) => _describe(r),
      };
    });
  }

  String _describe(ChallengeValidation reason) => switch (reason) {
        LengthOutOfRange(lengthDays: final d) =>
          '$d days is outside the allowed $minChallengeLengthDays–'
              '$maxChallengeLengthDays.',
        IntervalNotAllowed(intervalDays: final i) =>
          'Interval $i is not one of 1, 2 or 3.',
        NotEnoughActivities(slotCount: final s, poolSize: final p) =>
          'Needs $s activities, the catalogue offers $p.',
        ChallengeValid() => '',
      };

  @override
  Widget build(BuildContext context) {
    final poolAsync = ref.watch(challengeCreationServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('New challenge')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Start date'),
            subtitle: Text(
              '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}'
              '-${_startDate.day.toString().padLeft(2, '0')}',
              style: const TextStyle(color: Tokens.textLo),
            ),
            trailing: const Icon(Icons.calendar_today, size: 20),
            onTap: _pickStartDate,
          ),
          const Divider(),
          _LengthStepper(
            value: _lengthDays,
            onChanged: (v) => setState(() => _lengthDays = v),
          ),
          const Divider(),
          _IntervalSelector(
            value: _intervalDays,
            onChanged: (v) => setState(() => _intervalDays = v),
          ),
          const SizedBox(height: 24),
          poolAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Catalogue failed to load: $e'),
            data: (service) => _PoolCapacityHint(
              slotCount: _slotCount,
              poolSize: service.guaranteedPoolSize(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Colors.redAccent)),
          ],
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _busy ? null : _start,
            child: Text(_busy ? 'Starting…' : 'Start'),
          ),
        ],
      ),
    );
  }
}

class _LengthStepper extends StatelessWidget {
  const _LengthStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Text('Length')),
        IconButton(
          onPressed: value > minChallengeLengthDays
              ? () => onChanged(value - 1)
              : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 64,
          child: Text('$value d', textAlign: TextAlign.center),
        ),
        IconButton(
          onPressed: value < maxChallengeLengthDays
              ? () => onChanged(value + 1)
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _IntervalSelector extends StatelessWidget {
  const _IntervalSelector({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Text('Unveil every')),
        SegmentedButton<int>(
          segments: [
            for (final i in allowedIntervals)
              ButtonSegment(value: i, label: Text('$i d')),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.first),
        ),
      ],
    );
  }
}

/// Shows how many activities the challenge needs against what the catalogue
/// can guarantee. Uses the floor, not a sample: the pool size depends on which
/// diet the resolution phase happens to draw (ADR-0007).
class _PoolCapacityHint extends StatelessWidget {
  const _PoolCapacityHint({required this.slotCount, required this.poolSize});

  final int slotCount;
  final int poolSize;

  @override
  Widget build(BuildContext context) {
    final fits = slotCount <= poolSize;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Tokens.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            fits ? Icons.check_circle_outline : Icons.error_outline,
            color: fits ? Tokens.reward : Colors.redAccent,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$slotCount unveils · catalogue guarantees $poolSize',
              style: const TextStyle(color: Tokens.textLo),
            ),
          ),
        ],
      ),
    );
  }
}
