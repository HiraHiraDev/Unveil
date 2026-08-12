import 'dart:math';

import 'package:flutter/material.dart';

import '../../../theme/tokens.dart';

/// Ring showing how much of a day's stack is checked off.
///
/// A day only counts when it is entirely done (ADR-0005), so the ring never
/// implies partial success — it reads as distance left, not credit earned.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.completed,
    required this.required,
    this.size = 28,
  });

  final int completed;
  final int required;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fraction = required == 0 ? 0.0 : completed / required;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(fraction),
        child: Center(
          child: Text(
            '$completed/$required',
            style: TextStyle(fontSize: size * 0.28, color: Tokens.textLo),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Tokens.border;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = fraction >= 1 ? Tokens.reward : Tokens.active;

    canvas.drawArc(rect.deflate(2), 0, 2 * pi, false, track);
    if (fraction > 0) {
      canvas.drawArc(rect.deflate(2), -pi / 2, 2 * pi * fraction, false, fill);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}
