/// One curated activity from the catalog. Immutable, read-only — the catalog
/// ships as an asset and is never mutated at runtime (custom activities are a
/// non-goal).
class CatalogActivity {
  const CatalogActivity({
    required this.id,
    required this.label,
    required this.category,
    required this.weight,
    this.exclusionGroup,
    this.suppresses = const [],
  });

  final String id;
  final String label;
  final String category;

  /// 1 = entry, 2 = mid, 3 = hard. Used only to shape the sequence, never as a
  /// runtime difficulty budget.
  final int weight;

  /// At most one activity from a given group may appear in a challenge
  /// (e.g. only one diet, only one wake time).
  final String? exclusionGroup;

  /// Activity ids this one makes redundant. When this activity is in the
  /// sequence, the listed ids are removed from the pool — a framework
  /// swallows its own component abstinences.
  final List<String> suppresses;

  factory CatalogActivity.fromJson(Map<String, dynamic> json) {
    return CatalogActivity(
      id: json['id'] as String,
      label: json['label'] as String,
      category: json['category'] as String,
      weight: json['weight'] as int,
      exclusionGroup: json['exclusionGroup'] as String?,
      suppresses:
          (json['suppresses'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }

  bool get isSuppressor => suppresses.isNotEmpty;

  @override
  String toString() => 'CatalogActivity($id, w$weight, $category)';
}
