import 'dart:math';

import 'catalog.dart';
import 'catalog_activity.dart';

/// The pool a challenge will actually draw from, after every relationship in
/// the catalog has been settled (ADR-0007).
class ResolvedPool {
  const ResolvedPool({
    required this.activities,
    required this.groupPicks,
    required this.presentSuppressors,
  });

  final List<CatalogActivity> activities;

  /// Which activity won each exclusion group, e.g. `{'diet': 'whole30'}`.
  final Map<String, String> groupPicks;

  /// Free suppressors the coin flip decided to keep.
  final Set<String> presentSuppressors;

  int get size => activities.length;
}

/// Runs the ADR-0007 resolution phase: settle *everything* that affects the
/// pool's composition before any slot is filled.
///
/// The ordering matters and is the whole point of the ADR. `suppresses` can
/// only be applied once we know whether the suppressing activity is in the
/// sequence at all — so we decide that up front rather than discovering it
/// mid-draw. Afterwards the pool size is exact, and validation can be a hard
/// check instead of an optimistic guess.
///
/// A free suppressor costs exactly one slot either way: kept, it removes its
/// target; dropped, it removes itself. That is why the pool size ends up
/// depending only on which diet was drawn.
ResolvedPool resolvePool(Catalog catalog, Random random) {
  final pool = {for (final a in catalog.activities) a.id: a};
  final groupPicks = <String, String>{};

  // 1. One winner per exclusion group; the losers leave the pool.
  for (final entry in catalog.exclusionGroups.entries) {
    final members = entry.value;
    final winner = members[random.nextInt(members.length)];
    groupPicks[entry.key] = winner.id;
    for (final loser in members) {
      if (loser.id != winner.id) pool.remove(loser.id);
    }
    for (final target in winner.suppresses) {
      pool.remove(target);
    }
  }

  // 2. Free suppressors — those outside any group — get an explicit
  //    present/absent decision, because nothing else determines it.
  final presentSuppressors = <String>{};
  for (final suppressor in catalog.freeSuppressors) {
    // May already be gone if a group winner suppressed it.
    if (!pool.containsKey(suppressor.id)) continue;

    if (random.nextBool()) {
      presentSuppressors.add(suppressor.id);
      for (final target in suppressor.suppresses) {
        pool.remove(target);
      }
    } else {
      pool.remove(suppressor.id);
    }
  }

  return ResolvedPool(
    activities: List.unmodifiable(pool.values),
    groupPicks: Map.unmodifiable(groupPicks),
    presentSuppressors: Set.unmodifiable(presentSuppressors),
  );
}
