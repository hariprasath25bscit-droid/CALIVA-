import 'package:caliva/models/cultural_source.dart';

/// Content categories in the cultural repository.
/// New kinds of content can be added here without restructuring storage.
abstract final class CulturalCategory {
  static const String festival = 'Festival';
  static const String tradition = 'Tradition';
  static const String custom = 'Custom';
  static const String historical = 'Historical';

  static const List<String> all = [festival, tradition, custom, historical];
}

/// One entry in CALIVA's structured cultural information repository.
/// Pure Dart so repository content can be tested without Flutter.
///
/// Publishing rule: facts are only filled in when backed by [sources].
/// Optional fields ([historicalBackground]) stay null until verified —
/// the UI renders those as explicitly unavailable rather than guessing.
class CulturalEntry {
  const CulturalEntry({
    required this.id,
    required this.name,
    required this.region,
    required this.description,
    required this.significance,
    required this.typicalMonth,
    this.typicalDay,
    required this.observedBy,
    this.category = CulturalCategory.festival,
    this.regionCategory,
    this.historicalBackground,
    this.sources = const [],
  });

  /// Stable unique id (bookmarks and future sync key off this).
  final String id;
  final String name;

  /// Specific place/community, e.g. "Tamil Nadu, India".
  final String region;

  /// Coarse region for filtering (see Regions), e.g. "India & South Asia".
  /// Null only for legacy data; [Regions.regionForEntry] resolves it.
  final String? regionCategory;

  /// Festival, Tradition, Custom or Historical (see [CulturalCategory]).
  final String category;

  /// What happens / how it is celebrated or practised.
  final String description;

  /// Why it matters culturally.
  final String significance;

  /// Verified historical background, or null when not yet available.
  final String? historicalBackground;

  /// Usual month (1-12); many lunar festivals shift slightly each year.
  /// Null for year-round practices (daily customs, traditions) that have
  /// no fixed calendar date.
  final int? typicalMonth;

  /// Usual day-of-month when fixed, otherwise null.
  final int? typicalDay;

  final String observedBy;

  /// Reliable references backing the facts above (may be empty only
  /// while an entry is unpublished/incomplete — never shown as final).
  final List<CulturalSource> sources;

  CulturalEntry copyWith({
    String? name,
    String? region,
    String? regionCategory,
    String? category,
    String? description,
    String? significance,
    String? historicalBackground,
    int? typicalMonth,
    int? typicalDay,
    String? observedBy,
    List<CulturalSource>? sources,
  }) {
    return CulturalEntry(
      id: id,
      name: name ?? this.name,
      region: region ?? this.region,
      regionCategory: regionCategory ?? this.regionCategory,
      category: category ?? this.category,
      description: description ?? this.description,
      significance: significance ?? this.significance,
      historicalBackground: historicalBackground ?? this.historicalBackground,
      typicalMonth: typicalMonth ?? this.typicalMonth,
      typicalDay: typicalDay ?? this.typicalDay,
      observedBy: observedBy ?? this.observedBy,
      sources: sources ?? this.sources,
    );
  }

  bool get hasSources => sources.isNotEmpty;
  bool get hasHistoricalBackground =>
      historicalBackground != null && historicalBackground!.trim().isNotEmpty;

  /// Next plausible date of this entry on/after [from]
  /// (same month/day this year, or next year if already passed).
  /// Year-round practices ([typicalMonth] null) return [from]'s date —
  /// they can be planned any day.
  DateTime nextOccurrence({DateTime? from}) {
    final now = from ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final month = typicalMonth;
    if (month == null) return today;
    // Clamp the day to the month's actual length (e.g. day 29 in a
    // non-leap February becomes Feb 28 instead of rolling into March).
    int clampedDay(int year) {
      final lastDay = DateTime(year, month + 1, 0).day;
      return (typicalDay ?? 1).clamp(1, lastDay);
    }

    var candidate = DateTime(now.year, month, clampedDay(now.year));
    if (candidate.isBefore(today)) {
      candidate = DateTime(now.year + 1, month, clampedDay(now.year + 1));
    }
    return candidate;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'region': region,
    'regionCategory': regionCategory,
    'category': category,
    'description': description,
    'significance': significance,
    'historicalBackground': historicalBackground,
    'typicalMonth': typicalMonth,
    'typicalDay': typicalDay,
    'observedBy': observedBy,
    'sources': sources.map((s) => s.toJson()).toList(),
  };

  factory CulturalEntry.fromJson(Map<String, dynamic> json) {
    return CulturalEntry(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      regionCategory: json['regionCategory'] as String?,
      category: json['category'] as String? ?? CulturalCategory.festival,
      description: json['description'] as String? ?? '',
      significance: json['significance'] as String? ?? '',
      historicalBackground: json['historicalBackground'] as String?,
      typicalMonth: json['typicalMonth'] as int?,
      typicalDay: json['typicalDay'] as int?,
      observedBy: json['observedBy'] as String? ?? '',
      sources: (json['sources'] as List<dynamic>? ?? [])
          .map((e) => CulturalSource.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
