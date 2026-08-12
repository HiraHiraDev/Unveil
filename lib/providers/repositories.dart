import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_state_repository.dart';
import '../data/challenge_repository.dart';
import '../data/database.dart';
import '../domain/catalog/catalog.dart';
import '../domain/services/challenge_creation_service.dart';

/// Overridden once in `main()`, after the database is opened. The standard
/// pattern for a dependency that cannot be constructed synchronously.
final databaseProvider = Provider<UnveilDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final challengeRepositoryProvider = Provider<ChallengeRepository>(
  (ref) => ChallengeRepository(ref.watch(databaseProvider)),
);

final appStateRepositoryProvider = Provider<AppStateRepository>(
  (ref) => AppStateRepository(ref.watch(databaseProvider)),
);

/// The curated catalog, read once from the bundled asset.
///
/// Not a table: activities are read-only in MVP (custom activities are a
/// non-goal), so there is nothing to store and nothing to migrate.
final catalogProvider = FutureProvider<Catalog>((ref) async {
  final source = await rootBundle.loadString('assets/catalog.json');
  return Catalog.fromJsonString(source);
});

final challengeCreationServiceProvider =
    FutureProvider<ChallengeCreationService>((ref) async {
  return ChallengeCreationService(
    repository: ref.watch(challengeRepositoryProvider),
    catalog: await ref.watch(catalogProvider.future),
  );
});
