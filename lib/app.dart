import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/home/home_screen.dart';
import 'providers/clock_providers.dart';
import 'theme/tokens.dart';

class UnveilApp extends ConsumerStatefulWidget {
  const UnveilApp({super.key});

  @override
  ConsumerState<UnveilApp> createState() => _UnveilAppState();
}

class _UnveilAppState extends ConsumerState<UnveilApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Timers do not survive backgrounding, so a phone that slept across
    // midnight would come back showing yesterday. Re-reading the clock on
    // resume is what keeps "today" honest on a real device.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(clockProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unveil',
      theme: Tokens.theme(),
      // Routing is no longer a cascade of conditions over "the active
      // challenge" — the home screen is the root and everything else is pushed
      // on top (ADR-0009). That is what makes "you can always get back to the
      // home screen" true for free.
      home: const HomeScreen(),
    );
  }
}
