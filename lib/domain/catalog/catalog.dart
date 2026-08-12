import 'dart:convert';

import 'catalog_activity.dart';

/// Thrown when catalog.json is structurally valid JSON but describes something
/// the generator could never work with (dangling suppress target, duplicate
/// id, weight out of range). Better to fail loudly at startup than to hand the
/// generator a pool it will silently mis-resolve.
class CatalogFormatException implements Exception {
  CatalogFormatException(this.message);
  final String message;
  @override
  String toString() => 'CatalogFormatException: $message';
}

/// The curated activity catalog, loaded once from the bundled asset.
class Catalog {
  Catalog._(this.activities, this._byId);

  final List<CatalogActivity> activities;
  final Map<String, CatalogActivity> _byId;

  CatalogActivity? byId(String id) => _byId[id];

  int get size => activities.length;

  /// Activities belonging to some exclusion group, keyed by group name.
  Map<String, List<CatalogActivity>> get exclusionGroups {
    final groups = <String, List<CatalogActivity>>{};
    for (final a in activities) {
      final g = a.exclusionGroup;
      if (g != null) groups.putIfAbsent(g, () => []).add(a);
    }
    return groups;
  }

  /// Suppressors that are *not* in any exclusion group. These are the ones
  /// whose presence can't be inferred from group selection, so the resolution
  /// phase has to decide them explicitly (ADR-0007).
  List<CatalogActivity> get freeSuppressors => activities
      .where((a) => a.isSuppressor && a.exclusionGroup == null)
      .toList();

  Set<String> get categories => activities.map((a) => a.category).toSet();

  factory Catalog.fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw CatalogFormatException('Root must be an object.');
    }
    final raw = decoded['activities'];
    if (raw is! List) {
      throw CatalogFormatException('Missing "activities" array.');
    }

    final parsed = raw
        .map((e) => CatalogActivity.fromJson(e as Map<String, dynamic>))
        .toList();

    return Catalog.fromActivities(parsed);
  }

  /// Also the entry point for tests, which build small hand-made catalogs
  /// rather than loading the real asset.
  factory Catalog.fromActivities(List<CatalogActivity> activities) {
    final byId = <String, CatalogActivity>{};
    for (final a in activities) {
      if (byId.containsKey(a.id)) {
        throw CatalogFormatException('Duplicate activity id "${a.id}".');
      }
      if (a.weight < 1 || a.weight > 3) {
        throw CatalogFormatException(
          'Activity "${a.id}" has weight ${a.weight}; expected 1, 2 or 3.',
        );
      }
      byId[a.id] = a;
    }

    for (final a in activities) {
      for (final target in a.suppresses) {
        if (!byId.containsKey(target)) {
          throw CatalogFormatException(
            'Activity "${a.id}" suppresses unknown id "$target".',
          );
        }
        if (target == a.id) {
          throw CatalogFormatException('Activity "${a.id}" suppresses itself.');
        }
      }
    }

    return Catalog._(List.unmodifiable(activities), byId);
  }
}
