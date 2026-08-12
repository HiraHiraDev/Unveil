import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../domain/challenge/challenge_plan.dart';
import 'repositories.dart';

/// Finished and abandoned challenges, newest first.
///
/// Only the list lives here. Anything *about* one challenge — its plan, log,
/// summary, day states — comes from the family providers in
/// `challenge_providers.dart`, which do not care whether it is running or
/// archived. That is what lets a past challenge open as a path.
final historyProvider = FutureProvider<List<ChallengePlan>>(
  (ref) => ref.watch(challengeRepositoryProvider).loadHistory(),
);

final appStateProvider = StreamProvider<AppState>(
  (ref) => ref.watch(appStateRepositoryProvider).watch(),
);
