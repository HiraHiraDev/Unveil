import 'dart:math';

import 'package:flutter/material.dart';

import '../../../domain/challenge/day_state.dart';
import 'node_button.dart';

/// The serpentine node path.
///
/// Day 1 sits at the bottom and the path grows upward, so progress reads as
/// climbing. The list is reversed rather than sorted differently, keeping
/// `days` in natural order everywhere else.
class PathView extends StatefulWidget {
  const PathView({super.key, required this.days, required this.onTapDay});

  final List<DayView> days;
  final void Function(DayView) onTapDay;

  @override
  State<PathView> createState() => _PathViewState();
}

class _PathViewState extends State<PathView> {
  static const double _rowHeight = 104;
  static const double _amplitude = 64;
  static const double _frequency = 0.9;

  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    // Open on today rather than at the start — by day 20 the interesting node
    // is far from both ends.
    final todayIndex = widget.days.indexWhere((d) => d.isToday);
    final fromBottom =
        todayIndex < 0 ? 0 : widget.days.length - 1 - todayIndex;
    _controller = ScrollController(
      initialScrollOffset: max(0, (fromBottom - 2) * _rowHeight),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reversed = widget.days.reversed.toList();

    return ListView.builder(
      controller: _controller,
      padding: const EdgeInsets.symmetric(vertical: 24),
      itemCount: reversed.length,
      itemBuilder: (context, i) {
        final day = reversed[i];
        final dx = _amplitude * sin(day.dayIndex * _frequency);
        return SizedBox(
          height: _rowHeight,
          child: Center(
            child: Transform.translate(
              offset: Offset(dx, 0),
              child: NodeButton(
                day: day,
                onTap: () => widget.onTapDay(day),
              ),
            ),
          ),
        );
      },
    );
  }
}
