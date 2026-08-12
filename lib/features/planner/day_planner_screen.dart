import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/date_utils.dart';
import '../../providers/challenge_controller.dart';
import '../../providers/challenge_providers.dart';
import '../../theme/tokens.dart';
import 'widgets/progress_ring.dart';

/// The stacked checklist for one day.
///
/// The same screen serves today and any past day being closed retroactively
/// (ADR-0002) — only the date differs. By day 30 this holds 30 items, which is
/// why the sections collapse.
class DayPlannerScreen extends ConsumerStatefulWidget {
  const DayPlannerScreen({
    super.key,
    required this.challengeId,
    required this.date,
  });

  final String challengeId;
  final DateTime date;

  @override
  ConsumerState<DayPlannerScreen> createState() => _DayPlannerScreenState();
}

class _DayPlannerScreenState extends ConsumerState<DayPlannerScreen> {
  final _collapsed = <String>{};

  @override
  Widget build(BuildContext context) {
    final key = (challengeId: widget.challengeId, date: widget.date);
    final state = ref.watch(pathStateProvider(widget.challengeId));
    final grouped = ref.watch(groupedChecklistProvider(key));
    final progress = ref.watch(dayProgressProvider(key));

    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isToday = state.isEditable && dateOnly(widget.date) == state.today;
    final isOverdue = state.hasOverdue &&
        state.overdue.contains(dateOnly(widget.date));

    return Scaffold(
      appBar: AppBar(
        title: Text(isToday ? 'Dzisiaj' : dateKey(widget.date)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: ProgressRing(
                completed: progress.completed,
                required: progress.required,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (isOverdue)
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                'Zaległy — domknięcie nadal się liczy.',
                style: TextStyle(color: Tokens.textLo),
              ),
            ),
          for (final entry in grouped.entries)
            _CategorySection(
              category: entry.key,
              items: entry.value,
              collapsed: _collapsed.contains(entry.key),
              onToggleCollapse: () => setState(() {
                if (!_collapsed.remove(entry.key)) _collapsed.add(entry.key);
              }),
              // History is a record, not something to edit later (SCOPE §3).
              // Null here disables the checkbox outright rather than letting
              // the tap through and silently doing nothing.
              onToggleItem: !state.isEditable
                  ? null
                  : (item) =>
                  ref.read(challengeControllerProvider).toggleCompletion(
                        challengeId: state.plan.id,
                        activityId: item.slot.activityId,
                        date: widget.date,
                        isCompleted: !item.isCompleted,
                      ),
            ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.items,
    required this.collapsed,
    required this.onToggleCollapse,
    required this.onToggleItem,
  });

  final String category;
  final List<ChecklistItem> items;
  final bool collapsed;
  final VoidCallback onToggleCollapse;

  /// Null when the challenge is archived — the checkbox then renders disabled.
  final void Function(ChecklistItem)? onToggleItem;

  @override
  Widget build(BuildContext context) {
    final done = items.where((i) => i.isCompleted).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggleCollapse,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Icon(
                  collapsed ? Icons.chevron_right : Icons.expand_more,
                  size: 18,
                  color: Tokens.textLo,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category.toUpperCase(),
                    style: const TextStyle(
                      color: Tokens.textLo,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Text('$done/${items.length}',
                    style: const TextStyle(color: Tokens.textLo)),
              ],
            ),
          ),
        ),
        if (!collapsed)
          for (final item in items)
            CheckboxListTile(
              value: item.isCompleted,
              onChanged:
                  onToggleItem == null ? null : (_) => onToggleItem!(item),
              title: Text(
                item.slot.label,
                style: TextStyle(
                  color: item.isCompleted ? Tokens.textLo : Tokens.textHi,
                  // The row stays in place when checked — a list that
                  // reorders under the finger is hard to use with 30 items.
                  decoration:
                      item.isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
            ),
      ],
    );
  }
}
