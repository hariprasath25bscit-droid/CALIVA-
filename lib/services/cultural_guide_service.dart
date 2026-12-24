import 'package:caliva/models/cultural_entry.dart';

/// Built-in cultural calendar guide data.
/// Curated reference content (months are the usual Gregorian placement;
/// lunar festivals shift a few weeks year to year — the app says so in-app).
abstract final class CulturalGuideService {
  static const List<CulturalEntry> entries = [
    CulturalEntry(
      id: 'pongal',
      name: 'Pongal',
      region: 'Tamil Nadu, India',
      description: 'A four-day harvest festival thanking the Sun God for rice and cattle. Homes cook pongal (sweet rice) in new pots, decorate cattle, and hang sugarcane at doorways.',
      significance: 'Marks the start of the Tamil month Thai and celebrates abundance after the harvest season.',
      typicalMonth: 1,
      typicalDay: 14,
      observedBy: 'Tamil Hindu communities worldwide',
    ),
    CulturalEntry(
      id: 'lunar-new-year',
      name: 'Lunar New Year',
      region: 'China and East / Southeast Asia',
      description: 'Families reunite for reunion dinners, exchange red envelopes (hongbao), clean homes to sweep away misfortune and watch lion and dragon dances.',
      significance: 'Begins the lunisolar calendar year; a time for renewal, family bonds and good fortune.',
      typicalMonth: 2,
      typicalDay: 10,
      observedBy: 'Chinese, Vietnamese, Korean and other Asian communities',
    ),
    CulturalEntry(
      id: 'holi',
      name: 'Holi',
      region: 'India and the Indian diaspora',
      description: 'The festival of colours: communities throw natural coloured powders and water, light bonfires the night before, and share festive sweets.',
      significance: 'Welcomes spring, celebrates the victory of good over evil, and strengthens social bonds.',
      typicalMonth: 3,
      typicalDay: 25,
      observedBy: 'Hindu communities worldwide',
    ),
    CulturalEntry(
      id: 'eid-al-fitr',
      name: 'Eid al-Fitr',
      region: 'Worldwide (Muslim communities)',
      description: 'Festival of breaking the fast at the end of Ramadan: special prayers, charity (zakat al-fitr), festive meals, new clothes and visiting family.',
      significance: 'Marks the end of the holy month of Ramadan and a renewed commitment to generosity.',
      typicalMonth: 4,
      typicalDay: 10,
      observedBy: 'Muslim communities worldwide',
    ),
    CulturalEntry(
      id: 'vesak',
      name: 'Vesak',
      region: 'Sri Lanka and Buddhist Asia',
      description: 'Lanterns are lit, temples decorated, alms given and meditation observed to commemorate the birth, enlightenment and passing of the Buddha.',
      significance: 'The most sacred day in the Buddhist calendar, focused on compassion and reflection.',
      typicalMonth: 5,
      typicalDay: 23,
      observedBy: 'Buddhist communities worldwide',
    ),
    CulturalEntry(
      id: 'onam',
      name: 'Onam',
      region: 'Kerala, India',
      description: 'Ten-day festival with pookalam flower carpets, the grand Onasadya feast on banana leaves, boat races (Vallamkali) and traditional dances.',
      significance: 'Honours the legendary King Mahabali and celebrates Kerala\'s harvest and cultural heritage.',
      typicalMonth: 9,
      typicalDay: 15,
      observedBy: 'Malayali communities worldwide',
    ),
    CulturalEntry(
      id: 'diwali',
      name: 'Diwali (Deepavali)',
      region: 'India and the Indian diaspora',
      description: 'The festival of lights: homes are lit with diyas and lanterns, rangoli drawn, sweets shared and Lakshmi puja performed for prosperity.',
      significance: 'Symbolises the victory of light over darkness and good over evil; a new financial year for many.',
      typicalMonth: 11,
      typicalDay: 1,
      observedBy: 'Hindu, Jain, Sikh and some Buddhist communities',
    ),
    CulturalEntry(
      id: 'hanukkah',
      name: 'Hanukkah',
      region: 'Jewish communities worldwide',
      description: 'An eight-night festival where a candle is added to the hanukkiah each night, with blessings, songs, dreidel games and foods fried in oil.',
      significance: 'Commemorates the rededication of the Second Temple and the miracle of the oil lasting eight days.',
      typicalMonth: 12,
      typicalDay: 18,
      observedBy: 'Jewish communities worldwide',
    ),
    CulturalEntry(
      id: 'christmas',
      name: 'Christmas',
      region: 'Worldwide',
      description: 'Church services, carols, decorated trees, gift-giving and Christmas meals shared with family and friends.',
      significance: 'Celebrates the birth of Jesus Christ; also a widely shared cultural season of generosity.',
      typicalMonth: 12,
      typicalDay: 25,
      observedBy: 'Christian communities and many others culturally',
    ),
    CulturalEntry(
      id: 'kwanzaa',
      name: 'Kwanzaa',
      region: 'African diaspora (USA and beyond)',
      description: 'A seven-day celebration lighting kinara candles, one per principle (unity, self-determination, work, cooperative economics, purpose, creativity, faith), with storytelling and feasting.',
      significance: 'Honours African heritage and values, created in 1966 to affirm family and community culture.',
      typicalMonth: 12,
      typicalDay: 26,
      observedBy: 'African-American and diaspora communities',
    ),
    CulturalEntry(
      id: 'dia-de-muertos',
      name: 'Día de los Muertos',
      region: 'Mexico',
      description: 'Altars (ofrendas) with marigolds, photos and favourite foods welcome loved ones who have passed; cemeteries fill with music and gatherings.',
      significance: 'Honours ancestors with remembrance rather than fear of death — a UNESCO Intangible Heritage.',
      typicalMonth: 11,
      typicalDay: 1,
      observedBy: 'Mexican communities worldwide',
    ),
    CulturalEntry(
      id: 'mardi-gras',
      name: 'Mardi Gras / Carnival',
      region: 'New Orleans, USA · Rio, Brazil · Caribbean',
      description: 'Parades, costumes, music and street celebrations in the days before Lent, ending with Fat Tuesday feasting.',
      significance: 'A pre-Lenten festival of joy and indulgence found across many cultures.',
      typicalMonth: 2,
      typicalDay: 17,
      observedBy: 'Catholic and broader Carnival traditions',
    ),
  ];

  /// Case-insensitive search across name, region, description and tradition.
  static List<CulturalEntry> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return entries;
    return entries
        .where(
          (e) =>
              e.name.toLowerCase().contains(q) ||
              e.region.toLowerCase().contains(q) ||
              e.description.toLowerCase().contains(q) ||
              e.significance.toLowerCase().contains(q) ||
              e.observedBy.toLowerCase().contains(q),
        )
        .toList();
  }
}
