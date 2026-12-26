import 'package:caliva/models/cultural_entry.dart';

/// Regional calendar taxonomy for CALIVA (Tamil-culture focused).
abstract final class Regions {
  static const String all = 'All regions';
  static const String tamilNadu = 'Tamil Nadu';
  static const String tamilDiaspora = 'Tamil diaspora';

  /// Region assigned to user-created plan items by default
  /// (personal tasks/milestones are not tied to a region).
  static const String general = 'General';

  /// Filter options shown in the calendar/guide region filter bars.
  static const List<String> filters = [all, tamilNadu, tamilDiaspora];

  /// Regions a user can tag their own plan items with (form picker).
  static const List<String> assignable = [general, tamilNadu, tamilDiaspora];

  /// Regions a cultural catalog entry may belong to.
  static const List<String> culturalRegions = [tamilNadu, tamilDiaspora];

  /// Coarse region for a built-in guide entry, by its stable id.
  static String regionForEntry(CulturalEntry entry) {
    if (entry.regionCategory != null) return entry.regionCategory!;
    return switch (entry.id) {
      'pongal' ||
      'kolam' ||
      'mattu-pongal' ||
      'kaanum-pongal' ||
      'puthandu' ||
      'tamil-new-year' ||
      'thaipusam' ||
      'jallikattu' ||
      'karthigai-deepam' ||
      'aadi-perukku' ||
      'navaratri-golu' => tamilNadu,
      _ => tamilDiaspora,
    };
  }

  /// Whether an item tagged [itemRegion] passes the active [filter].
  /// General (untagged) plan items pass only the unfiltered view.
  static bool matches(String filter, String itemRegion) =>
      filter == all || filter == itemRegion;
}
