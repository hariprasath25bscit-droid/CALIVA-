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
      regionCategory: Regions.indiaSouthAsia,
      category: CulturalCategory.festival,
      description: 'A four-day harvest festival thanking the Sun God for rice and cattle. Homes cook pongal dish in pots until it boils over, decorate cattle, and hang sugarcane at doorways.',
      significance: 'Marks the start of the Tamil month Thai and celebrates abundance after the harvest season.',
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
      id: 'lunar-new-year',
      name: 'Lunar New Year',
      region: 'China and East / Southeast Asia',
      regionCategory: Regions.asiaPacific,
      category: CulturalCategory.festival,
      description: 'Families reunite for reunion dinners, exchange red envelopes (lai see), clean homes to sweep away bad luck and watch lion and dragon dances.',
      significance: 'Begins the lunisolar calendar year; a time for renewal, family bonds and good fortune.',
      typicalMonth: 2,
      typicalDay: 10,
      observedBy: 'Chinese, Vietnamese, Korean and other Asian communities',
      sources: [
        CulturalSource(
          title: 'Lunar New Year | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Lunar-New-Year',
        ),
      ],
    ),
    CulturalEntry(
      id: 'holi',
      name: 'Holi',
      region: 'India and the Indian diaspora',
      regionCategory: Regions.indiaSouthAsia,
      category: CulturalCategory.festival,
      description: 'The festival of colours: communities throw coloured powders and water, light bonfires the night before, and share festive sweets.',
      significance: 'Welcomes spring, celebrates the victory of good over evil, and strengthens social bonds.',
      typicalMonth: 3,
      typicalDay: 25,
      observedBy: 'Hindu communities worldwide',
      sources: [
        CulturalSource(
          title: 'Holi | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Holi',
        ),
      ],
    ),
    CulturalEntry(
      id: 'eid-al-fitr',
      name: 'Eid al-Fitr',
      region: 'Worldwide (Muslim communities)',
      regionCategory: Regions.worldwide,
      category: CulturalCategory.festival,
      description: 'Festival of breaking the fast at the end of Ramadan: communal prayer, almsgiving, festive meals, new clothes and visiting family.',
      significance: 'Marks the end of the holy month of Ramadan and a renewed commitment to generosity.',
      typicalMonth: 4,
      typicalDay: 10,
      observedBy: 'Muslim communities worldwide',
      sources: [
        CulturalSource(
          title: 'Eid al-Fitr | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Eid-al-Fitr',
        ),
      ],
    ),
    CulturalEntry(
      id: 'vesak',
      name: 'Vesak',
      region: 'Sri Lanka and Buddhist Asia',
      regionCategory: Regions.asiaPacific,
      category: CulturalCategory.festival,
      description: 'Lanterns are lit, temples decorated, alms given and meditation observed to commemorate the birth, enlightenment and passing of the Buddha.',
      significance: 'A major Buddhist festival focused on compassion, reflection and merit-making.',
      typicalMonth: 5,
      typicalDay: 23,
      observedBy: 'Buddhist communities worldwide',
      sources: [
        CulturalSource(
          title: 'Vesak | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Vesak',
        ),
      ],
    ),
    CulturalEntry(
      id: 'onam',
      name: 'Onam',
      region: 'Kerala, India',
      regionCategory: Regions.indiaSouthAsia,
      category: CulturalCategory.festival,
      description: 'Ten-day festival with pookalam flower carpets, the grand Onasadya feast on banana leaves, boat races (Vallamkali) and traditional dances.',
      significance: "Honours the legendary King Mahabali and celebrates Kerala's harvest and cultural heritage.",
      typicalMonth: 9,
      typicalDay: 15,
      observedBy: 'Malayali communities worldwide',
      sources: [
        CulturalSource(
          title: 'Onam | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Onam',
        ),
      ],
    ),
    CulturalEntry(
      id: 'diwali',
      name: 'Diwali (Deepavali)',
      region: 'India and the Indian diaspora',
      regionCategory: Regions.indiaSouthAsia,
      category: CulturalCategory.festival,
      description: 'The festival of lights: homes are lit with diyas and lanterns, rangoli drawn, sweets shared and Lakshmi puja performed for prosperity.',
      significance: 'Symbolises the victory of light over darkness and good over evil; the fourth day begins the Vikrama calendar new year for many communities.',
      historicalBackground: "In northern India, Diwali commemorates the homecoming of Rama, Sita and Lakshmana to Ayodhya after Rama's exile, marking the beginning of his righteous rule (Britannica). For Sikhs, since the 18th century it also marks Guru Hargobind's release, celebrated as Bandi Chhor Divas (Britannica).",
      typicalMonth: 11,
      typicalDay: 1,
      observedBy: 'Hindu, Jain, Sikh and some Buddhist communities',
      sources: [
        CulturalSource(
          title: 'Diwali | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Diwali-Hindu-festival',
        ),
      ],
    ),
    CulturalEntry(
      id: 'hanukkah',
      name: 'Hanukkah',
      region: 'Jewish communities worldwide',
      regionCategory: Regions.worldwide,
      category: CulturalCategory.festival,
      description: 'An eight-night festival where a candle is added to the hanukkiah each night, with blessings, songs, dreidel games and foods fried in oil.',
      significance: 'Commemorates the rededication of the Second Temple and the miracle of the oil lasting eight days.',
      historicalBackground: "Hanukkah commemorates the rededication of the Second Temple of Jerusalem by the Maccabees in 164 BCE after it was reclaimed from the Seleucids (Britannica). The story of one day's oil burning for eight days is recorded in the Talmud (c. 450–550 CE), centuries after the revolt (Britannica).",
      typicalMonth: 12,
      typicalDay: 18,
      observedBy: 'Jewish communities worldwide',
      sources: [
        CulturalSource(
          title: 'Hanukkah | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Hanukkah',
        ),
      ],
    ),
    CulturalEntry(
      id: 'christmas',
      name: 'Christmas',
      region: 'Worldwide',
      regionCategory: Regions.worldwide,
      category: CulturalCategory.festival,
      description: 'Church services, carols, decorated trees, gift-giving and Christmas meals shared with family and friends.',
      significance: 'Celebrates the birth of Jesus Christ; also a widely shared cultural season of generosity.',
      typicalMonth: 12,
      typicalDay: 25,
      observedBy: 'Christian communities and many others culturally',
      sources: [
        CulturalSource(
          title: 'Christmas | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Christmas',
        ),
      ],
    ),
    CulturalEntry(
      id: 'kwanzaa',
      name: 'Kwanzaa',
      region: 'African diaspora (USA and beyond)',
      regionCategory: Regions.africaDiaspora,
      category: CulturalCategory.tradition,
      description: 'A seven-day celebration lighting kinara candles, one per principle (unity, self-determination, work, cooperative economics, purpose, creativity, faith), with storytelling and feasting.',
      significance: 'Honours African heritage and values, created in 1966 to affirm family and community culture.',
      historicalBackground: 'Kwanzaa was created in 1966 by Maulana Karenga, a professor of Africana studies at California State University, Long Beach. The name adapts "kwanza" from the Swahili phrase matunda ya kwanza ("first fruits"), and the concept draws on southern African first-fruits celebrations (Britannica).',
      typicalMonth: 12,
      typicalDay: 26,
      observedBy: 'African-American and diaspora communities',
      sources: [
        CulturalSource(
          title: 'Kwanzaa | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Kwanzaa',
        ),
      ],
    ),
    CulturalEntry(
      id: 'dia-de-muertos',
      name: 'Día de los Muertos',
      region: 'Mexico',
      regionCategory: Regions.americas,
      category: CulturalCategory.tradition,
      description: 'Altars (ofrendas) with marigolds, photos and favourite foods welcome loved ones who have passed; cemeteries fill with music and gatherings.',
      significance: 'Honours ancestors with remembrance rather than fear of death, treating death as a natural continuation of life.',
      typicalMonth: 11,
      typicalDay: 1,
      observedBy: 'Mexican communities worldwide',
      sources: [
        CulturalSource(
          title: 'Day of the Dead | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Day-of-the-Dead',
        ),
      ],
    ),
    CulturalEntry(
      id: 'mardi-gras',
      name: 'Mardi Gras / Carnival',
      region: 'New Orleans, USA · Rio, Brazil · Caribbean',
      regionCategory: Regions.americas,
      category: CulturalCategory.festival,
      description: 'Parades, costumes, music and street celebrations in the days before Lent, ending with Fat Tuesday feasting.',
      significance: 'A pre-Lenten festival of joy and indulgence found across many cultures.',
      typicalMonth: 2,
      typicalDay: 17,
      observedBy: 'Catholic and broader Carnival traditions',
      sources: [
        CulturalSource(
          title: 'Mardi Gras | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Mardi-Gras-carnival',
        ),
      ],
    ),
    CulturalEntry(
      id: 'japanese-tea-ceremony',
      name: 'Japanese tea ceremony (Chanoyu)',
      region: 'Japan',
      regionCategory: Regions.asiaPacific,
      category: CulturalCategory.tradition,
      description: 'A ritualized practice of preparing and serving matcha powdered green tea with codified procedures. The host welcomes guests, offers sweets, and prepares tea with specific utensils in a tea house or special room.',
      significance: 'Rooted in Zen Buddhism, it emphasises harmony, respect, cleanliness and tranquility, and treating the serving of tea as an art form.',
      historicalBackground: 'Matcha was brought to Japan in the 1100s by a Zen Buddhist monk returning from China, where "the way of tea" developed (Britannica). Sen Rikyu (1522–1591) later perfected the tea ceremony and raised it to the level of an art (Britannica).',
      typicalMonth: null,
      observedBy: 'Practitioners in Japan and worldwide',
      sources: [
        CulturalSource(
          title: 'Tea ceremony | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/tea-ceremony',
        ),
        CulturalSource(
          title: 'The Japanese Tea Ceremony',
          publisher: 'The Metropolitan Museum of Art',
          url: 'https://www.metmuseum.org/essays/the-japanese-tea-ceremony',
        ),
      ],
    ),
    CulturalEntry(
      id: 'kolam',
      name: 'Kolam',
      region: 'Tamil Nadu, India',
      regionCategory: Regions.indiaSouthAsia,
      category: CulturalCategory.custom,
      description: 'Geometric threshold designs drawn at dawn entrances of homes and temples, traditionally with rice flour over a dot grid, following sweeping and sprinkling the ground. Also popular in other South Indian states.',
      significance: 'An auspicious daily ritual and a symbol of Tamil cultural identity, considered to bring prosperity; the rice flour also offers food to ants and small creatures.',
      historicalBackground: 'The traditional morning and evening kolam ritual — cleaning the floor, sprinkling water, and drawing a white pattern with rice flour — is described in the 9th-century Nachiar Thirumozhi of Andal (The Hindu).',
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
    CulturalEntry(
      id: 'gregorian-calendar',
      name: 'Introduction of the Gregorian calendar (1582)',
      region: 'Rome and Catholic Europe, later worldwide',
      regionCategory: Regions.worldwide,
      category: CulturalCategory.historical,
      description: 'In October 1582, 10 days were omitted (October 4 was followed by October 15) to realign the calendar with the seasons, and the leap-year rule was revised: century years are leap years only when exactly divisible by 400.',
      significance: 'The Gregorian calendar is the solar dating system now in general use around the world; adoption by different regions took place gradually over subsequent centuries.',
      historicalBackground: 'Pope Gregory XIII issued the papal bull Inter gravissimas in February 1582, reforming the Julian calendar created under Julius Caesar in 46 BCE, whose year was about 11 minutes longer than the tropical year and had drifted about 10 days by the 1500s (Britannica).',
      typicalMonth: 10,
      typicalDay: 15,
      observedBy:
          'Historical milestone; anniversary observed in calendar history',
      sources: [
        CulturalSource(
          title: 'Gregorian calendar | Britannica',
          publisher: 'Encyclopaedia Britannica',
          url: 'https://www.britannica.com/topic/Gregorian-calendar',
        ),
      ],
    ),
  ];
}
