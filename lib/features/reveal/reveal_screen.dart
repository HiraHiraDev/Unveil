import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/challenge/challenge_plan.dart';
import '../../domain/challenge/reveal.dart';
import '../../providers/challenge_controller.dart';
import '../../providers/challenge_providers.dart';
import '../../theme/tokens.dart';

/// The unveil moment — the product's core, shown before anything else.
///
/// Morning entry is reveal first, planner second (ADR-0002): the reveal is not
/// hidden behind "did you finish yesterday?". After an absence the missed
/// reveals are replayed one at a time rather than appearing silently in a list.
class RevealScreen extends ConsumerStatefulWidget {
  const RevealScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  ConsumerState<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends ConsumerState<RevealScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Captured once, on entry. The queue must not shrink under the user as
  /// each reveal is marked seen — that would end the sequence early.
  late final List<PlannedSlot> _pending;
  int _index = 0;

  PlannedSlot get _current => _pending[_index];
  bool get _isLast => _index == _pending.length - 1;

  @override
  void initState() {
    super.initState();
    _pending = List.of(ref.read(pendingRevealsProvider(widget.challengeId)));
    _controller = AnimationController(
      vsync: this,
      duration: revealPace(_pending.length),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _advance() async {
    // Persist as we go, not only at the end: a queue interrupted halfway
    // should not replay the reveals already watched.
    await ref
        .read(challengeControllerProvider)
        .markRevealsSeen(widget.challengeId, _current.index);

    if (!mounted) return;
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _index++);
    _controller
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final total = _pending.length;
    if (_pending.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Tokens.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: _controller,
                  curve: Curves.easeOutBack,
                ),
                child: FadeTransition(
                  opacity: _controller,
                  child: Column(
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Tokens.active,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Tokens.active.withValues(alpha: 0.35),
                              blurRadius: 48,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${_current.index + 1}',
                          style: const TextStyle(
                            color: Tokens.onActive,
                            fontSize: 44,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        'DZIEŃ ${_current.index + 1}',
                        style: const TextStyle(
                          color: Tokens.textLo,
                          fontSize: 13,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _current.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Tokens.textHi,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _current.category,
                        style: const TextStyle(
                          color: Tokens.textLo,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (total > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    '${_index + 1} z $total',
                    style: const TextStyle(color: Tokens.textLo, fontSize: 13),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _advance,
                  style: FilledButton.styleFrom(
                    backgroundColor: Tokens.active,
                    foregroundColor: Tokens.onActive,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(_isLast ? 'Dorzucam do stosu' : 'Dalej'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
