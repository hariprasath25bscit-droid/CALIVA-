import 'package:caliva/content/cultural_content_validator.dart';
import 'package:caliva/l10n/app_localizations.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:flutter/widgets.dart';

/// Neutral (stored) English text of the built-in first-launch sample plan
/// items. Storage keeps these values; Tamil text is applied at display time.
const Map<String, String> _seedPlanTitlesEn = {
  'seed-visit': 'Visit the cultural heritage exhibition',
  'seed-pongal-prep': 'Prepare traditional pongal dish',
  'seed-language': 'Learn 10 greetings in Tamil',
};
const Map<String, String> _seedPlanTitlesTa = {
  'seed-visit': 'கலாச்சார பாரம்பரிய கண்காட்சியைப் பார்வையிடுங்கள்',
  'seed-pongal-prep': 'பாரம்பரிய பொங்கல் உணவைத் தயாரிக்கவும்',
  'seed-language': '10 தமிழ் வாழ்த்துகளைக் கற்றுக்கொள்ளுங்கள்',
};
const Map<String, String> _seedPlanDescriptionsEn = {
  'seed-visit': 'Explore the textiles and crafts gallery with family.',
  'seed-pongal-prep':
      'Buy jaggery, rice and sugarcane for the harvest festival.',
  'seed-language': 'Milestone: practise with a friend for 15 minutes.',
};
const Map<String, String> _seedPlanDescriptionsTa = {
  'seed-visit': 'குடும்பத்துடன் ஜவுளி மற்றும் கைவினைப் பொருட்கள் காட்சியகத்தை ஆராயுங்கள்.',
  'seed-pongal-prep':
      'அறுவடைத் திருவிழாவிற்கு வெல்லம், அரிசி மற்றும் கரும்பு வாங்கவும்.',
  'seed-language': 'மைல்கல்: நண்பருடன் 15 நிமிடங்கள் பயிற்சி செய்யவும்.',
};

/// Returns the built-in seed entry for [id], or null for user-created entries.
CulturalEntry? _seedEntry(String id) {
  for (final e in CulturalRepository.seedEntries) {
    if (e.id == id) return e;
  }
  return null;
}

/// Convenience accessors used across screens: `context.l10n` for strings and
/// `context.localeCode` for passing the language to date formatting.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get localeCode => Localizations.localeOf(this).languageCode;
}

/// Maps internal constant keys (categories, regions, filters — stored in
/// data) to localized display labels. Data values stay language-neutral;
/// only presentation is localized.
extension AppLocalizationsLabels on AppLocalizations {
  /// Plan item categories (Task/Milestone/Festival/Community/Personal).
  String localizeCategory(String category) => switch (category) {
    'Task' => categoryTask,
    'Milestone' => categoryMilestone,
    'Festival' => categoryFestival,
    'Community' => categoryCommunity,
    'Personal' => categoryPersonal,
    _ => category,
  };

  /// Cultural repository categories (Festival/Tradition/Custom/Historical).
  String localizeCulturalCategory(String category) => switch (category) {
    'Festival' => categoryFestival,
    'Tradition' => culturalCategoryTradition,
    'Custom' => culturalCategoryCustom,
    'Historical' => culturalCategoryHistorical,
    _ => category,
  };

  String localizeRegion(String region) => switch (region) {
    Regions.all => regionAll,
    Regions.tamilNadu => regionTamilNadu,
    Regions.tamilDiaspora => regionTamilDiaspora,
    Regions.general => regionGeneral,
    _ => region,
  };

  /// Localized text for a coded [ContentIssue].
  String localizeIssue(ContentIssue issue) => switch (issue.code) {
    'empty' => issueEmpty(issue.param ?? issue.field),
    'slug' => issueSlug,
    'category' => issueCategory(issue.param ?? ''),
    'regionCategory' => issueRegionCategory,
    'monthRange' => issueMonthRange,
    'dayRange' => issueDayRange,
    'dayWithoutMonth' => issueDayWithoutMonth,
    'sourceRequired' => issueSourceRequired,
    'sourceUrl' => issueSourceUrl(issue.param ?? ''),
    'historicalSource' => issueHistoricalSource,
    'duplicateId' => issueDuplicateId,
    'duplicateName' => issueDuplicateName,
    'notFound' => issueNotFound,
    'jsonInvalid' => issueJsonInvalid,
    'jsonObject' => issueJsonObject,
    'entriesList' => issueEntriesList,
    'entryObject' => issueEntryObject,
    'malformedEntry' => issueMalformedEntry,
    _ => issue.displayMessage,
  };

  // Built-in Tamil content is applied only while the stored field still holds
  // the original seed value. If the user edits a built-in entry in Manage
  // Cultural Content, their edited text is shown in BOTH languages instead of
  // silently reverting to the built-in translation.
  String localizeEntryName(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    final seed = _seedEntry(id);
    if (seed == null || seed.name != fallback) return fallback;
    return switch (id) {
      'pongal' => 'பொங்கல்',
      'kolam' => 'கோலம்',
      'mattu-pongal' => 'மாட்டுப் பொங்கல்',
      'kaanum-pongal' => 'காணும் பொங்கல்',
      'puthandu' => 'புத்தாண்டு (தமிழ் புத்தாண்டு)',
      'aadi-perukku' => 'ஆடிப் பெருக்கு (ஆடி 18)',
      _ => fallback,
    };
  }

  String localizeEntryRegion(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    final seed = _seedEntry(id);
    if (seed == null || seed.region != fallback) return fallback;
    return switch (id) {
      'pongal' ||
      'kolam' ||
      'mattu-pongal' ||
      'kaanum-pongal' ||
      'puthandu' ||
      'aadi-perukku' => 'தமிழ்நாடு, இந்தியா',
      _ => fallback,
    };
  }

  String localizeEntryDescription(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    final seed = _seedEntry(id);
    if (seed == null || seed.description != fallback) return fallback;
    return switch (id) {
      'pongal' => 'அரிசிக்கும் கால்நடைகளுக்கும் சூரியனுக்கு நன்றி செலுத்தும் நான்கு நாள் அறுவடைத் திருவிழா. வீடுகளில் பொங்கல் பானை பொங்கி வழியும் வரை பொங்கல் சமைத்து, கால்நடைகளை அலங்கரித்து, வாசலில் கரும்பு கட்டுவர்.',
      'kolam' => 'வீடுகள் மற்றும் கோயில்களின் வாசலில் விடியற்காலையில் வரையப்படும் வடிவியல் கோலங்கள்; பாரம்பரியமாக அரிசி மாவால் புள்ளி வலையில் வரையப்படும். தென்னிந்தியாவின் பிற மாநிலங்களிலும் பிரபலமானது.',
      'mattu-pongal' => 'நான்கு நாள் பொங்கல் திருவிழாவின் மூன்றாம் நாள், கால்நடைகளுக்கு அர்ப்பணிக்கப்பட்டது. பசுக்களும் காளைகளும் குளிக்கவைக்கப்பட்டு, மாலைகளால் அலங்கரிக்கப்பட்டு, கொம்புகளில் வண்ணம் பூசி, விவசாயத்தில் அவற்றின் பங்கிற்காக வணங்கப்படுகின்றன; தமிழ்நாட்டின் சில பகுதிகளில் ஜல்லிக்கட்டு போட்டிகள் நடத்தப்படுகின்றன.',
      'kaanum-pongal' => 'பொங்கலின் நான்காம் மற்றும் இறுதி நாள், சமூக உறவுகளுக்கும் குடும்பச் சந்திப்புகளுக்கும் முக்கியத்துவம் தருகிறது. குடும்பங்கள் ஒன்றாக விருந்துண்டு, பெண்கள் சகோதரர்களின் நலனுக்காக வேண்டுதல் செய்து, பறவைகளுக்கு அரிசி வழங்கி, மயிலாட்டம், கோலாட்டம் போன்ற நாட்டுப்புற நடனங்களை ஆடுவர்; சில பகுதிகளில் இது திருவள்ளுவர் தினமாகக் கொண்டாடப்படுகிறது.',
      'puthandu' => 'தமிழ் மாதமான சித்திரையின் முதல் நாள் மற்றும் தமிழ்ப் புத்தாண்டு, ஏப்ரல் 14 அன்று கொண்டாடப்படுகிறது. மக்கள் வீடுகளைச் சுத்தம் செய்து, கோலம் இட்டு, புத்தாடை அணிந்து, கோயில்களுக்குச் சென்று, வேம்பு பூ மற்றும் வெல்லம் சேர்த்த மாங்காய் பச்சடி தயாரித்து, “புத்தாண்டு வாழ்த்துகள்” என வாழ்த்துக் கொள்வர்.',
      'aadi-perukku' => 'தமிழ் மாதமான ஆடியின் 18-ஆம் நாள், பொதுவாக ஆகஸ்ட் 3 அன்று கொண்டாடப்படுகிறது. பக்தர்கள் ஆறுகளின் கரைகளிலும், குறிப்பாக காவிரிக் கரையிலும் கூடி, நீருக்காகவும் பருவமழைக்காகவும் நன்றி செலுத்தி, காணிக்கைகளை மிதக்கவிட்டு, குடும்ப நலனுக்காக வேண்டுவர்.',
      _ => fallback,
    };
  }

  String localizeEntrySignificance(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    final seed = _seedEntry(id);
    if (seed == null || seed.significance != fallback) return fallback;
    return switch (id) {
      'pongal' => 'தமிழ் மாதமான தை தொடக்கத்தைக் குறித்து, அறுவடைக்குப் பிறகான செழிப்பை கொண்டாடுகிறது.',
      'kolam' => 'தமிழ் பண்பாட்டு அடையாளத்தின் சின்னமாகவும், செழிப்பைத் தரும் நல்ல தினசரி சடங்காகவும் கருதப்படுகிறது; அரிசி மாவு எறும்புகள் போன்ற சிறு உயிரினங்களுக்கும் உணவாகிறது.',
      'mattu-pongal' => 'விவசாயத்திற்கும் நல்ல அறுவடைக்கும் கால்நடைகளின் முக்கியப் பங்கைப் போற்றுகிறது.',
      'kaanum-pongal' => 'குடும்ப மற்றும் சமூக உறவுகளை வலுப்படுத்தி, அறுவடை விழாவை ஒன்றாக உணவு உண்டு மகிழ்ந்து நிறைவு செய்கிறது.',
      'puthandu' => 'தமிழ் சூரிய நாட்காட்டி ஆண்டின் தொடக்கத்தையும் சித்திரை மாதத்தையும் குறிக்கிறது; புதிய தொடக்கங்களுக்கும் குடும்ப ஆசிகளுக்கும் ஏற்ற நாள்.',
      'aadi-perukku' => 'ஆறுகளின் உயிர் தரும் நீரையும் பருவமழை விதைப்புப் பருவத்தின் தொடக்கத்தையும் கொண்டாடுகிறது; திருமண வாழ்வின் நலனுக்காகவும் வேண்டுதல் செய்யப்படும் நாள்.',
      _ => fallback,
    };
  }

  String localizeEntryObservedBy(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    final seed = _seedEntry(id);
    if (seed == null || seed.observedBy != fallback) return fallback;
    return switch (id) {
      'pongal' => 'உலகெங்கும் உள்ள தமிழ் இந்து சமூகங்கள்',
      'kolam' => 'தமிழ்நாடு மற்றும் புலம்பெயர் தமிழ் சமூகங்கள்',
      'mattu-pongal' ||
      'kaanum-pongal' => 'தமிழ்நாடு மற்றும் புலம்பெயர் தமிழ் சமூகங்கள்',
      'puthandu' => 'தமிழ்நாடு மற்றும் உலகெங்கும் உள்ள தமிழ் சமூகங்கள்',
      'aadi-perukku' =>
        'தமிழ்நாடு, குறிப்பாக காவிரி படுகை மற்றும் புலம்பெயர் தமிழ் சமூகங்கள்',
      _ => fallback,
    };
  }

  String? localizeEntryHistorical(String id, String? fallback) {
    if (localeName != 'ta') return fallback;
    final seed = _seedEntry(id);
    if (seed == null || seed.historicalBackground != fallback) return fallback;
    return switch (id) {
      'kolam' => 'காலையும் மாலையும் தளம் சுத்தம் செய்து, நீர் தெளித்து, அரிசி மாவால் வெள்ளை கோலம் வரையும் பாரம்பரிய சடங்கு, ஆண்டாளின் 9-ஆம் நூற்றாண்டு நாச்சியார் திருமொழியில் குறிப்பிடப்பட்டுள்ளது (The Hindu).',
      _ => fallback,
    };
  }

  /// Built-in first-launch sample plan items are stored with neutral English
  /// text; in Tamil they are displayed keyed by their stable seed id.
  String localizePlanTitle(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    if (_seedPlanTitlesEn[id] != fallback) return fallback;
    return _seedPlanTitlesTa[id] ?? fallback;
  }

  String localizePlanDescription(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    if (_seedPlanDescriptionsEn[id] != fallback) return fallback;
    return _seedPlanDescriptionsTa[id] ?? fallback;
  }

  /// Maps the built-in Tamil title of a sample plan item back to its neutral
  /// stored English text before saving, so language switching never leaves an
  /// English UI showing Tamil text (or vice versa). Edited text is kept as-is.
  String normalizePlanTitle(String id, String value) {
    if (_seedPlanTitlesTa[id] == value) return _seedPlanTitlesEn[id] ?? value;
    return value;
  }

  String normalizePlanDescription(String id, String value) {
    if (_seedPlanDescriptionsTa[id] == value) {
      return _seedPlanDescriptionsEn[id] ?? value;
    }
    return value;
  }

  String localizeFilter(String filter) => switch (filter) {
    'All' => filterAll,
    'Upcoming' => filterUpcoming,
    'Pending' => filterPending,
    'Completed' => filterCompleted,
    _ => localizeCategory(filter),
  };
}
