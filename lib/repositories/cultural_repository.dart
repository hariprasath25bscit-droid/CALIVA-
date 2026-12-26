import 'dart:convert';

import 'package:caliva/content/cultural_catalog.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/models/cultural_source.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:caliva/utilities/regions.dart';

/// Structured cultural information repository.
///
/// CONTENT POLICY (enforced by review of this file):
/// - Every published fact is backed by at least one [CulturalSource] whose
///   URL was verified to exist when the entry was added.
/// - Optional fields (e.g. historicalBackground) stay null until verified;
///   the UI shows those as "not yet available" instead of guessing.
/// - Months are the usual Gregorian placement; lunar/lunisolar festivals
///   shift a few weeks year to year (stated in-app).
/// - Future expansion: add entries to [seedEntries] or manage them through
///   [CulturalCatalog] (validated add/update/import/export) — bookmarks key
///   off the stable entry id, so content can grow safely.
///
/// This class is the query API screens use; storage/validation rules live
/// in [CulturalCatalog] + CulturalContentValidator.
class CulturalRepository {
  CulturalRepository([
    List<CulturalEntry>? entries,
    CulturalCatalog? catalog,
    LocalStorage? storage,
  ]) : _catalog = catalog ?? CulturalCatalog(entries ?? seedEntries),
       _storage = storage {
    _catalog.onChanged = _save;
  }

  static const storageKey = 'caliva.cultural_catalog_v1';

  final CulturalCatalog _catalog;
  final LocalStorage? _storage;

  /// The underlying managed catalog (for content management/admin flows).
  CulturalCatalog get catalog => _catalog;

  List<CulturalEntry> get all => _catalog.entries;

  CulturalEntry? byId(String id) => _catalog.byId(id);

  /// Loads a previously saved catalog (if any). Seed data remains when there
  /// is no saved catalog or the saved data is invalid.
  Future<void> load() async {
    final raw = await _storage?.read(storageKey);
    if (raw == null || raw.isEmpty) return;
    final parsed = _parseCatalog(raw);
    if (parsed == null || parsed.isEmpty) return;
    final prev = _catalog.onChanged;
    _catalog.onChanged = null;
    _catalog.replaceAll(parsed);
    _catalog.onChanged = prev ?? _save;
  }

  Future<void> _save() async {
    final storage = _storage;
    if (storage == null) return;
    final payload = jsonEncode(
      _catalog.entries.map((e) => e.toJson()).toList(growable: false),
    );
    await storage.write(storageKey, payload);
  }

  static List<CulturalEntry>? _parseCatalog(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      final out = <CulturalEntry>[];
      for (final item in decoded) {
        if (item is! Map) return null;
        out.add(CulturalEntry.fromJson(Map<String, Object?>.from(item)));
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  /// Entries in a content category ('All' = everything).
  List<CulturalEntry> byCategory(String category) =>
      _catalog.byCategory(category);

  /// Entries in a coarse region (see [Regions.filters]).
  List<CulturalEntry> byRegion(String region) => _catalog.byRegion(region);

  /// Combined search + category + region filtering.
  List<CulturalEntry> query({
    String search = '',
    String category = 'All',
    String region = Regions.all,
  }) => _catalog.query(search: search, category: category, region: region);

  /// Entries whose ids are in [ids] (e.g. the user's bookmarks), catalog order.
  List<CulturalEntry> bookmarked(Set<String> ids) => _catalog.bookmarked(ids);

  /// Plain text search across the catalog.
  List<CulturalEntry> searchEntries(String text) =>
      _catalog.searchEntries(text);

  static const List<CulturalEntry> seedEntries = [
    CulturalEntry(
      id: 'pongal',
      name: 'Pongal',
      region: 'Tamil Nadu, India',
      regionCategory: Regions.tamilNadu,
      category: CulturalCategory.festival,
      description:
          'A four-day harvest festival thanking the Sun God for rice and cattle. Homes cook pongal dish in pots until it boils over, decorate cattle, and hang sugarcane at doorways.',
      significance:
          'Marks the start of the Tamil month Thai and celebrates abundance after the harvest season.',
      typicalMonth: 1,
      typicalDay: 14,
      observedBy: 'Tamil Hindu communities worldwide',
      sources: [
        CulturalSource(
          title: 'Pongal | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Pongal',
        ),
      ],
    ),
    CulturalEntry(
      id: 'kolam',
      name: 'Kolam',
      region: 'Tamil Nadu, India',
      regionCategory: Regions.tamilNadu,
      category: CulturalCategory.custom,
      description:
          'Geometric threshold designs drawn at dawn entrances of homes and temples, traditionally with rice flour over a dot grid, following sweeping and sprinkling the ground. Also popular in other South Indian states.',
      significance:
          'An auspicious daily ritual and a symbol of Tamil cultural identity, considered to bring prosperity; the rice flour also offers food to ants and small creatures.',
      historicalBackground:
          'The traditional morning and evening kolam ritual — cleaning the floor, sprinkling water, and drawing a white pattern with rice flour — is described in the 9th-century Nachiar Thirumozhi of Andal (The Hindu).',
      typicalMonth: null,
      observedBy: 'Tamil communities in Tamil Nadu and the diaspora',
      sources: [
        CulturalSource(
          title: 'Kolam | Tamil Nadu Tourism',
          publisher: 'Tamil Nadu Tourism (Govt. of Tamil Nadu)',
          url: 'https://www.tamilnadutourism.tn.gov.in/experiences/kolam',
        ),
        CulturalSource(
          title: 'Significance of Kolam in Tamil Culture',
          publisher: 'Sahapedia',
          url: 'https://www.sahapedia.org/significance-of-kolam-tamil-culture',
        ),
        CulturalSource(
          title: 'This Tamil New Year, we look at the evolution of the kolam',
          publisher: 'The Hindu',
          url: 'https://www.thehindu.com/life-and-style/this-tamil-new-year-we-look-at-the-evolution-of-the-kolam/article65314440.ece',
        ),
      ],
    ),
  ];
}
