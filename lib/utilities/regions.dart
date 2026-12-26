import 'package:caliva/models/cultural_entry.dart';

/// Regional calendar taxonomy for CALIVA.
///
/// Guide entries and planned events are grouped into broad cultural regions
/// so users can filter the calendar/guide to traditions relevant to them.
abstract final class Regions {
  static const String all = 'All regions';
  static const String indiaSouthAsia = 'India & South Asia';
  static const String asiaPacific = 'Asia-Pacific';
  static const String worldwide = 'Worldwide';
  static const String americas = 'Americas';
  static const String africaDiaspora = 'Africa & Diaspora';

  /// Region assigned to user-created plan items by default
  /// (personal tasks/milestones are not tied to a region).
  static const String general = 'General';

  /// Filter options shown in the calendar/guide region filter bars.
  /// (General plan items are always shown under [all]; pick a region to
  /// narrow to that region's festivals and tagged plan items.)
  static const List<String> filters = [
    all,
    indiaSouthAsia,
    asiaPacific,
    worldwide,
    americas,
    africaDiaspora,
  ];

  /// Regions a user can tag their own plan items with (form picker).
  static const List<String> assignable = [
    general,
    indiaSouthAsia,
    asiaPacific,
    worldwide,
    americas,
    africaDiaspora,
  ];

  /// Coarse region for a built-in guide entry, by its stable id.
  /// Kept explicit (not text-parsed) so categorisation stays predictable.
  static String regionForEntry(CulturalEntry entry) {
    if (entry.regionCategory != null) return entry.regionCategory!;
    return switch (entry.id) {
      'pongal' || 'holi' || 'onam' || 'diwali' => indiaSouthAsia,
      'lunar-new-year' || 'vesak' => asiaPacific,
      'eid-al-fitr' || 'hanukkah' || 'christmas' => worldwide,
      'kwanzaa' => africaDiaspora,
      'dia-de-muertos' || 'mardi-gras' => americas,
      _ => worldwide,
    };
  }

  /// Whether an item tagged [itemRegion] passes the active [filter].
  /// General (untagged) plan items pass only the unfiltered view.
  static bool matches(String filter, String itemRegion) =>
      filter == all || filter == itemRegion;
}
