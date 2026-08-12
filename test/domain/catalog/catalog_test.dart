import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unveil/domain/catalog/catalog.dart';
import 'package:unveil/domain/catalog/catalog_activity.dart';

/// Loads the real shipped asset from disk rather than through the asset
/// bundle, so the catalog is verified as authored — not as bundled.
Catalog loadRealCatalog() =>
    Catalog.fromJsonString(File('assets/catalog.json').readAsStringSync());

void main() {
  group('catalog.json (real asset)', () {
    late Catalog catalog;

    setUp(() => catalog = loadRealCatalog());

    test('parses and holds 43 activities', () {
      expect(catalog.size, 43);
    });

    test('weight distribution matches SCOPE §4 (13 entry / 23 mid / 7 hard)',
        () {
      int countWeight(int w) =>
          catalog.activities.where((a) => a.weight == w).length;
      expect(countWeight(1), 13);
      expect(countWeight(2), 23);
      expect(countWeight(3), 7);
    });

    test('declares exactly the two documented exclusion groups', () {
      final groups = catalog.exclusionGroups;
      expect(groups.keys.toSet(), {'diet', 'wake'});
      expect(groups['diet']!.map((a) => a.id).toSet(),
          {'paleo', 'keto', 'whole30'});
      expect(groups['wake']!.map((a) => a.id).toSet(), {'wake_5', 'wake_6'});
    });

    test('every suppress target resolves to a real activity', () {
      for (final a in catalog.activities) {
        for (final target in a.suppresses) {
          expect(catalog.byId(target), isNotNull,
              reason: '${a.id} suppresses missing $target');
        }
      }
    });

    test('has exactly two free suppressors — the ADR-0007 margin depends on it',
        () {
      // Each free suppressor costs one slot off the guaranteed minimum pool.
      // A third one would push the minimum from 33 down to 32, below the
      // 30-unveil maximum plus its margin.
      expect(catalog.freeSuppressors.map((a) => a.id).toSet(),
          {'everything_shower', 'dopamine_detox'});
    });

    test('covers 8 categories', () {
      expect(catalog.categories.length, 8);
    });
  });

  group('validation', () {
    CatalogActivity a(String id,
            {int weight = 1, List<String> suppresses = const []}) =>
        CatalogActivity(
          id: id,
          label: id,
          category: 'test',
          weight: weight,
          suppresses: suppresses,
        );

    test('rejects duplicate ids', () {
      expect(
        () => Catalog.fromActivities([a('x'), a('x')]),
        throwsA(isA<CatalogFormatException>()),
      );
    });

    test('rejects a dangling suppress target', () {
      expect(
        () => Catalog.fromActivities([a('x', suppresses: ['ghost'])]),
        throwsA(isA<CatalogFormatException>()),
      );
    });

    test('rejects self-suppression', () {
      expect(
        () => Catalog.fromActivities([a('x', suppresses: ['x'])]),
        throwsA(isA<CatalogFormatException>()),
      );
    });

    test('rejects a weight outside 1..3', () {
      expect(
        () => Catalog.fromActivities([a('x', weight: 4)]),
        throwsA(isA<CatalogFormatException>()),
      );
    });
  });
}
