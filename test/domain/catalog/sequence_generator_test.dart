import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/catalog/catalog.dart';
import 'package:unveil/domain/catalog/catalog_activity.dart';
import 'package:unveil/domain/catalog/pool_resolver.dart';
import 'package:unveil/domain/catalog/sequence_generator.dart';

Catalog loadRealCatalog() =>
    Catalog.fromJsonString(File('assets/catalog.json').readAsStringSync());

/// Runs the full pipeline the way the app will: one Random threaded through
/// resolution and generation, exactly as ADR-0008 specifies.
({ResolvedPool pool, List<CatalogActivity> sequence}) run(
  Catalog catalog,
  int seed,
  int slotCount,
) {
  final random = Random(seed);
  final pool = resolvePool(catalog, random);
  final sequence =
      generateSequence(pool: pool, slotCount: slotCount, random: random);
  return (pool: pool, sequence: sequence);
}

void main() {
  late Catalog catalog;
  setUp(() => catalog = loadRealCatalog());

  // Every invariant is checked across many seeds. A single seed proves
  // nothing about a randomised algorithm.
  const seeds = 200;

  group('ADR-0007 — resolution phase', () {
    test('pool size depends only on the diet drawn', () {
      const expected = {'keto': 37, 'paleo': 34, 'whole30': 33};
      for (var seed = 0; seed < seeds; seed++) {
        final pool = resolvePool(catalog, Random(seed));
        expect(pool.size, expected[pool.groupPicks['diet']],
            reason: 'seed $seed drew ${pool.groupPicks['diet']}');
      }
    });

    test('guaranteed minimum pool is 33, above the 30-unveil maximum', () {
      var minimum = 999;
      for (var seed = 0; seed < seeds; seed++) {
        minimum = min(minimum, resolvePool(catalog, Random(seed)).size);
      }
      expect(minimum, 33);
    });

    test('never keeps two members of the same exclusion group', () {
      for (var seed = 0; seed < seeds; seed++) {
        final pool = resolvePool(catalog, Random(seed));
        final groups = pool.activities
            .where((a) => a.exclusionGroup != null)
            .map((a) => a.exclusionGroup)
            .toList();
        expect(groups.toSet().length, groups.length, reason: 'seed $seed');
      }
    });

    test('never keeps an activity suppressed by one that stayed', () {
      for (var seed = 0; seed < seeds; seed++) {
        final pool = resolvePool(catalog, Random(seed));
        final present = pool.activities.map((a) => a.id).toSet();
        for (final a in pool.activities) {
          for (final target in a.suppresses) {
            expect(present.contains(target), isFalse,
                reason: 'seed $seed: ${a.id} suppresses $target, both present');
          }
        }
      }
    });
  });

  group('ADR-0008 — determinism', () {
    test('same seed and catalog produce an identical sequence', () {
      for (var seed = 0; seed < 20; seed++) {
        final a = run(catalog, seed, 30).sequence.map((e) => e.id).toList();
        final b = run(catalog, seed, 30).sequence.map((e) => e.id).toList();
        expect(a, b, reason: 'seed $seed');
      }
    });

    test('different seeds produce different sequences', () {
      final seen = <String>{};
      for (var seed = 0; seed < 50; seed++) {
        seen.add(run(catalog, seed, 30).sequence.map((e) => e.id).join(','));
      }
      expect(seen.length, greaterThan(45),
          reason: 'sequences should not collapse onto a few outcomes');
    });
  });

  group('ADR-0008 — ordering invariants (30 days, interval 1)', () {
    test('day 1 is never a weight-3 activity', () {
      for (var seed = 0; seed < seeds; seed++) {
        expect(run(catalog, seed, 30).sequence.first.weight, lessThanOrEqualTo(2),
            reason: 'seed $seed');
      }
    });

    test('no two adjacent activities share a category', () {
      for (var seed = 0; seed < seeds; seed++) {
        final s = run(catalog, seed, 30).sequence;
        for (var i = 1; i < s.length; i++) {
          expect(s[i].category, isNot(s[i - 1].category),
              reason: 'seed $seed, slots ${i - 1}/$i');
        }
      }
    });

    test('no two adjacent activities are both weight 3', () {
      for (var seed = 0; seed < seeds; seed++) {
        final s = run(catalog, seed, 30).sequence;
        for (var i = 1; i < s.length; i++) {
          expect(s[i].weight == 3 && s[i - 1].weight == 3, isFalse,
              reason: 'seed $seed, slots ${i - 1}/$i');
        }
      }
    });

    test('average weight escalates from the early third to the late third', () {
      // The envelope from ADR-0008 — checked on the mean across seeds, since
      // any single sequence is allowed local noise.
      var early = 0.0, middle = 0.0, late = 0.0;
      for (var seed = 0; seed < seeds; seed++) {
        final s = run(catalog, seed, 30).sequence;
        double mean(int from, int to) =>
            s.sublist(from, to).map((a) => a.weight).reduce((a, b) => a + b) /
            (to - from);
        early += mean(0, 10);
        middle += mean(10, 20);
        late += mean(20, 30);
      }
      expect(early / seeds, lessThan(middle / seeds));
      expect(middle / seeds, lessThan(late / seeds));
    });

    test('the opening five days stay light', () {
      // Where dropout actually lives: marginal load is only felt while the
      // stack is small.
      for (var seed = 0; seed < seeds; seed++) {
        final s = run(catalog, seed, 30).sequence;
        final load = s.take(5).map((a) => a.weight).reduce((a, b) => a + b);
        expect(load, lessThanOrEqualTo(9), reason: 'seed $seed had load $load');
      }
    });

    test('produces exactly the requested number of distinct activities', () {
      for (var seed = 0; seed < seeds; seed++) {
        final s = run(catalog, seed, 30).sequence;
        expect(s, hasLength(30), reason: 'seed $seed');
        expect(s.map((a) => a.id).toSet(), hasLength(30), reason: 'seed $seed');
      }
    });
  });

  group('ADR-0008 — selection invariants (short challenges)', () {
    test('a 7-slot challenge covers 7 distinct categories', () {
      for (var seed = 0; seed < seeds; seed++) {
        final s = run(catalog, seed, 7).sequence;
        expect(s.map((a) => a.category).toSet(), hasLength(7),
            reason: 'seed $seed');
      }
    });

    test('no category exceeds ceil(N/3) slots', () {
      for (final slots in [7, 10, 15]) {
        final cap = (slots / 3).ceil();
        for (var seed = 0; seed < 50; seed++) {
          final s = run(catalog, seed, slots).sequence;
          final counts = <String, int>{};
          for (final a in s) {
            counts[a.category] = (counts[a.category] ?? 0) + 1;
          }
          for (final entry in counts.entries) {
            expect(entry.value, lessThanOrEqualTo(cap),
                reason: 'seed $seed, $slots slots, ${entry.key}');
          }
        }
      }
    });

    test('short challenges are not dominated by food restrictions', () {
      for (var seed = 0; seed < seeds; seed++) {
        final s = run(catalog, seed, 7).sequence;
        final food = s.where((a) => a.category == 'food').length;
        expect(food, lessThanOrEqualTo(3), reason: 'seed $seed');
      }
    });
  });

  group('guard rails', () {
    test('refuses to generate more slots than the pool holds', () {
      final random = Random(1);
      final pool = resolvePool(catalog, random);
      expect(
        () => generateSequence(
            pool: pool, slotCount: pool.size + 1, random: random),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('handles a slot count equal to the whole pool', () {
      final random = Random(7);
      final pool = resolvePool(catalog, random);
      final s =
          generateSequence(pool: pool, slotCount: pool.size, random: random);
      expect(s, hasLength(pool.size));
      expect(s.map((a) => a.id).toSet(), hasLength(pool.size));
    });
  });
}
