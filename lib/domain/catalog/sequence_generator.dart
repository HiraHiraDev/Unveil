import 'dart:math';

import 'catalog_activity.dart';
import 'pool_resolver.dart';

/// Target weight mix per third of the challenge (ADR-0008). A wish, not a
/// guarantee — when a weight bucket runs dry we fall back to the nearest
/// available class.
const _thirdMixes = <Map<int, double>>[
  {1: 0.60, 2: 0.35, 3: 0.05}, // early — gentle, this is where dropout lives
  {1: 0.25, 2: 0.55, 3: 0.20}, // middle
  {1: 0.10, 2: 0.45, 3: 0.45}, // late — heavy, for drama not for load
];

/// Builds the full `slot -> activity` sequence for a new challenge.
///
/// Two phases (ADR-0008), both driven by the same [random] so the whole thing
/// is reproducible from the stored seed:
///
///  * **Selection** decides *which* activities take part. Only bites when the
///    pool is meaningfully larger than the slot count — at 30 days / interval 1
///    we take 30 of ~33, so there is almost nothing to select.
///  * **Ordering** decides *when* each one appears. This is the real lever, and
///    the one that carries the product's escalation.
List<CatalogActivity> generateSequence({
  required ResolvedPool pool,
  required int slotCount,
  required Random random,
}) {
  if (slotCount <= 0) return const [];
  if (slotCount > pool.size) {
    throw ArgumentError(
      'Need $slotCount slots but the resolved pool holds only ${pool.size}.',
    );
  }

  final selected = _select(pool.activities, slotCount, random);
  return _order(selected, random);
}

/// Round-robin across categories: every category contributes one activity
/// before any contributes a second. Guarantees breadth on short challenges,
/// where a naive draw could hand the user a week of nothing but food
/// restrictions.
List<CatalogActivity> _select(
  List<CatalogActivity> pool,
  int n,
  Random random,
) {
  if (n >= pool.length) return List.of(pool)..shuffle(random);

  final byCategory = <String, List<CatalogActivity>>{};
  for (final a in pool) {
    byCategory.putIfAbsent(a.category, () => []).add(a);
  }
  for (final bucket in byCategory.values) {
    bucket.shuffle(random);
  }

  final categories = byCategory.keys.toList()..shuffle(random);
  final cap = (n / 3).ceil();
  final taken = <String, int>{};
  final chosen = <CatalogActivity>[];

  bool drawRound({required bool respectCap}) {
    var progressed = false;
    for (final category in categories) {
      if (chosen.length >= n) break;
      final bucket = byCategory[category]!;
      if (bucket.isEmpty) continue;
      if (respectCap && (taken[category] ?? 0) >= cap) continue;
      chosen.add(bucket.removeLast());
      taken[category] = (taken[category] ?? 0) + 1;
      progressed = true;
    }
    return progressed;
  }

  while (chosen.length < n && drawRound(respectCap: true)) {}
  // A very lopsided catalog could starve us before the slots are full; filling
  // the challenge matters more than the per-category cap.
  while (chosen.length < n && drawRound(respectCap: false)) {}

  return chosen;
}

/// Lays the selected activities onto slots: a deterministic difficulty
/// envelope across thirds, full randomness inside each third.
///
/// That split is the whole design. The envelope makes the challenge *feel*
/// like it escalates; the local randomness keeps tomorrow genuinely unknown.
List<CatalogActivity> _order(List<CatalogActivity> items, Random random) {
  if (items.length <= 2) return List.of(items)..shuffle(random);

  final buckets = <int, List<CatalogActivity>>{1: [], 2: [], 3: []};
  for (final a in items) {
    buckets[a.weight]!.add(a);
  }
  for (final bucket in buckets.values) {
    bucket.shuffle(random);
  }

  final sizes = _thirdSizes(items.length);
  final sequence = <CatalogActivity>[];

  for (var t = 0; t < 3; t++) {
    final wanted = _desiredCounts(_thirdMixes[t], sizes[t]);
    final third = <CatalogActivity>[];

    for (final weight in const [1, 2, 3]) {
      for (var i = 0; i < wanted[weight]!; i++) {
        final picked = _takeNearest(buckets, weight);
        if (picked != null) third.add(picked);
      }
    }
    // Rounding and empty buckets can leave the third short.
    final preference = t == 0 ? 1 : (t == 1 ? 2 : 3);
    while (third.length < sizes[t]) {
      final picked = _takeNearest(buckets, preference);
      if (picked == null) break;
      third.add(picked);
    }

    third.shuffle(random);
    sequence.addAll(third);
  }

  for (final bucket in buckets.values) {
    sequence.addAll(bucket);
  }

  _ensureGentleFirstDay(sequence);
  _separateNeighbours(sequence);
  return sequence;
}

List<int> _thirdSizes(int n) {
  final base = n ~/ 3;
  final remainder = n % 3;
  // Extra slots go to the later thirds, so the gentle opening stays gentle.
  return [base, base + (remainder > 1 ? 1 : 0), base + (remainder > 0 ? 1 : 0)];
}

/// Turns a proportional mix into integer counts summing exactly to [size],
/// giving leftovers to the largest fractional parts.
Map<int, int> _desiredCounts(Map<int, double> mix, int size) {
  final exact = {for (final e in mix.entries) e.key: e.value * size};
  final counts = {for (final e in exact.entries) e.key: e.value.floor()};

  var assigned = counts.values.fold(0, (a, b) => a + b);
  final byRemainder = exact.keys.toList()
    ..sort((a, b) => (exact[b]! - counts[b]!).compareTo(exact[a]! - counts[a]!));

  var i = 0;
  while (assigned < size && byRemainder.isNotEmpty) {
    counts[byRemainder[i % byRemainder.length]] =
        counts[byRemainder[i % byRemainder.length]]! + 1;
    assigned++;
    i++;
  }
  return counts;
}

/// Takes an activity of [weight] if available, otherwise the closest weight
/// class that still has one.
CatalogActivity? _takeNearest(
  Map<int, List<CatalogActivity>> buckets,
  int weight,
) {
  for (final candidate in [weight, weight - 1, weight + 1, 1, 2, 3]) {
    final bucket = buckets[candidate];
    if (bucket != null && bucket.isNotEmpty) return bucket.removeLast();
  }
  return null;
}

/// The first unveil is the moment the user commits. Never open on a weight-3.
void _ensureGentleFirstDay(List<CatalogActivity> sequence) {
  if (sequence.isEmpty || sequence.first.weight <= 2) return;
  final swapWith = sequence.indexWhere((a) => a.weight <= 2);
  if (swapWith <= 0) return; // nothing gentler exists; nothing to do
  final tmp = sequence[0];
  sequence[0] = sequence[swapWith];
  sequence[swapWith] = tmp;
}

bool _clashes(List<CatalogActivity> sequence, int i) {
  if (i <= 0 || i >= sequence.length) return false;
  final previous = sequence[i - 1];
  final current = sequence[i];
  return previous.category == current.category ||
      (previous.weight == 3 && current.weight == 3);
}

/// Best-effort repair pass: pulls apart same-category neighbours and back-to-
/// back weight-3 days by swapping with the nearest slot that accepts the move.
///
/// Deliberately not guaranteed. If one category ever dominates the pool, some
/// clashes become unavoidable — and the invariant tests failing is then a
/// signal about the catalog, not about this function.
void _separateNeighbours(List<CatalogActivity> sequence) {
  for (var i = 1; i < sequence.length; i++) {
    if (!_clashes(sequence, i)) continue;

    search:
    for (var distance = 1; distance < sequence.length; distance++) {
      for (final j in [i + distance, i - distance]) {
        if (j < 1 || j >= sequence.length) continue;

        final tmp = sequence[i];
        sequence[i] = sequence[j];
        sequence[j] = tmp;

        final settled = !_clashes(sequence, i) &&
            !_clashes(sequence, i + 1) &&
            !_clashes(sequence, j) &&
            !_clashes(sequence, j + 1) &&
            sequence.first.weight <= 2;
        if (settled) break search;

        sequence[j] = sequence[i];
        sequence[i] = tmp;
      }
    }
  }
}
