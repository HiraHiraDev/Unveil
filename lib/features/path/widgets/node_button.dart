import 'package:flutter/material.dart';

import '../../../domain/challenge/day_state.dart';
import '../../../theme/tokens.dart';

/// One day on the path.
///
/// Three states (`locked` / `unveiled` / `done`) with two modifiers layered on
/// top — today and overdue. Overdue is deliberately *not* a fourth colour: a
/// banner saying "2 days to close" is useless if the user cannot see which
/// ones, but a fourth fill would blow out the state vocabulary (DESIGN.md §4).
class NodeButton extends StatelessWidget {
  const NodeButton({super.key, required this.day, this.onTap});

  static const double size = 72;
  static const double _lip = 6;

  final DayView day;
  final VoidCallback? onTap;

  Color get _fill => switch (day.state) {
        DayState.locked => Tokens.locked,
        DayState.unveiled => Tokens.active,
        DayState.done => Tokens.reward,
      };

  @override
  Widget build(BuildContext context) {
    final shadow = Color.lerp(_fill, Colors.black, 0.28)!;
    final label = day.state == DayState.locked
        ? Tokens.textLo
        : Tokens.onActive;

    return SizedBox(
      width: size + 16,
      height: size + _lip + 16,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (day.isToday)
            Container(
              width: size + 12,
              height: size + 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Tokens.active, width: 2),
              ),
            ),
          GestureDetector(
            onTap: day.state == DayState.locked ? null : onTap,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: _fill,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: shadow,
                    offset: const Offset(0, _lip),
                    blurRadius: 0,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: day.state == DayState.done
                  ? Icon(Icons.check, color: label)
                  : Text(
                      '${day.dayIndex + 1}',
                      style: TextStyle(
                        color: label,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
            ),
          ),
          if (day.isOverdue)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Tokens.active,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
