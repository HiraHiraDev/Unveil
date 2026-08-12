import 'dart:math';

import '../../data/challenge_repository.dart';
import '../catalog/catalog.dart';
import '../catalog/pool_resolver.dart';
import '../catalog/sequence_generator.dart';
import '../challenge/challenge_plan.dart';
import '../challenge/validation.dart';
import '../date_utils.dart';

/// Why creating a challenge did or did not work. A sealed result rather than
/// an exception: every failure here is something the setup screen must explain
/// to the user, not an error to swallow.
sealed class ChallengeCreationResult {
  const ChallengeCreationResult();
}

class ChallengeCreated extends ChallengeCreationResult {
  const ChallengeCreated({required this.challengeId, required this.seed});
  final String challengeId;
  final int seed;
}

/// Only one challenge may run at a time (SCOPE §3).
class ChallengeAlreadyRunning extends ChallengeCreationResult {
  const ChallengeAlreadyRunning();
}

class ChallengeRejected extends ChallengeCreationResult {
  const ChallengeRejected(this.reason);
  final ChallengeValidation reason;
}

/// The single entry point for starting a challenge.
///
/// Order matters and follows ADR-0007: resolve the pool *first*, because only
/// then is its size known, and validation has to check against that number —
/// not against the catalog length, and not against the 40-after-exclusions
/// figure.
class ChallengeCreationService {
  ChallengeCreationService({
    required ChallengeRepository repository,
    required Catalog catalog,
    String Function()? idFactory,
    Random? seedSource,
  })  : _repository = repository,
        _catalog = catalog,
        _idFactory = idFactory ?? _defaultId,
        _seedSource = seedSource ?? Random();

  final ChallengeRepository _repository;
  final Catalog _catalog;
  final String Function() _idFactory;
  final Random _seedSource;

  static String _defaultId() =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  Future<ChallengeCreationResult> create({
    required DateTime startDate,
    required int lengthDays,
    required int intervalDays,
    int? seed,
    DateTime? now,
  }) async {
    if (await _repository.loadActivePlan() != null) {
      return const ChallengeAlreadyRunning();
    }

    final chosenSeed = seed ?? _seedSource.nextInt(0x7FFFFFFF);

    // One Random threaded through resolution and generation, so the stored
    // seed reproduces the whole sequence (ADR-0008).
    final random = Random(chosenSeed);
    final pool = resolvePool(_catalog, random);

    final verdict = validateChallenge(
      lengthDays: lengthDays,
      intervalDays: intervalDays,
      resolvedPoolSize: pool.size,
    );
    if (verdict is! ChallengeValid) return ChallengeRejected(verdict);

    final activities = generateSequence(
      pool: pool,
      slotCount: verdict.slotCount,
      random: random,
    );

    final slots = [
      for (var i = 0; i < activities.length; i++)
        PlannedSlot(
          index: i,
          activityId: activities[i].id,
          label: activities[i].label,
          category: activities[i].category,
          weight: activities[i].weight,
        ),
    ];

    final id = _idFactory();
    await _repository.insertChallenge(
      id: id,
      startDate: dateOnly(startDate),
      lengthDays: lengthDays,
      intervalDays: intervalDays,
      seed: chosenSeed,
      slots: slots,
      createdAt: now ?? DateTime.now(),
    );

    return ChallengeCreated(challengeId: id, seed: chosenSeed);
  }

  /// Pool size for the currently-considered parameters, so the setup screen can
  /// show capacity before the user commits.
  ///
  /// Note this is a *sample*: the size depends on which diet the resolution
  /// phase draws (33–37). The guaranteed floor is what validation must trust.
  int guaranteedPoolSize() {
    var minimum = _catalog.size;
    for (var seed = 0; seed < 64; seed++) {
      minimum = min(minimum, resolvePool(_catalog, Random(seed)).size);
    }
    return minimum;
  }
}
