import 'package:caliva/content/cultural_content_validator.dart';
import 'package:caliva/l10n/app_localizations.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:flutter/widgets.dart';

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

  String localizeEntryName(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    return switch (id) {
      'pongal' => 'பொங்கல்',
      'kolam' => 'கோலம்',
      _ => fallback,
    };
  }

  String localizeEntryRegion(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    return switch (id) {
      'pongal' => 'தமிழ்நாடு, இந்தியா',
      'kolam' => 'தமிழ்நாடு, இந்தியா',
      _ => fallback,
    };
  }

  String localizeEntryDescription(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    return switch (id) {
      'pongal' => 'அரிசிக்கும் கால்நடைகளுக்கும் சூரியனுக்கு நன்றி செலுத்தும் நான்கு நாள் அறுவடைத் திருவிழா. வீடுகளில் பொங்கல் பானை பொங்கி வழியும் வரை பொங்கல் சமைத்து, கால்நடைகளை அலங்கரித்து, வாசலில் கரும்பு கட்டுவர்.',
      'kolam' => 'வீடுகள் மற்றும் கோயில்களின் வாசலில் விடியற்காலையில் வரையப்படும் வடிவியல் கோலங்கள்; பாரம்பரியமாக அரிசி மாவால் புள்ளி வலையில் வரையப்படும். தென்னிந்தியாவின் பிற மாநிலங்களிலும் பிரபலமானது.',
      _ => fallback,
    };
  }

  String localizeEntrySignificance(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    return switch (id) {
      'pongal' => 'தமிழ் மாதமான தை தொடக்கத்தைக் குறித்து, அறுவடைக்குப் பிறகான செழிப்பை கொண்டாடுகிறது.',
      'kolam' => 'தமிழ் பண்பாட்டு அடையாளத்தின் சின்னமாகவும், செழிப்பைத் தரும் நல்ல தினசரி சடங்காகவும் கருதப்படுகிறது; அரிசி மாவு எறும்புகள் போன்ற சிறு உயிரினங்களுக்கும் உணவாகிறது.',
      _ => fallback,
    };
  }

  String localizeEntryObservedBy(String id, String fallback) {
    if (localeName != 'ta') return fallback;
    return switch (id) {
      'pongal' => 'உலகெங்கும் உள்ள தமிழ் இந்து சமூகங்கள்',
      'kolam' => 'தமிழ்நாடு மற்றும் புலம்பெயர் தமிழ் சமூகங்கள்',
      _ => fallback,
    };
  }

  String? localizeEntryHistorical(String id, String? fallback) {
    if (localeName != 'ta') return fallback;
    return switch (id) {
      'kolam' => 'காலையும் மாலையும் தளம் சுத்தம் செய்து, நீர் தெளித்து, அரிசி மாவால் வெள்ளை கோலம் வரையும் பாரம்பரிய சடங்கு, ஆண்டாளின் 9-ஆம் நூற்றாண்டு நாச்சியார் திருமொழியில் குறிப்பிடப்பட்டுள்ளது (The Hindu).',
      _ => fallback,
    };
  }

  String localizeFilter(String filter) => switch (filter) {
    'All' => filterAll,
    'Upcoming' => filterUpcoming,
    'Pending' => filterPending,
    'Completed' => filterCompleted,
    _ => localizeCategory(filter),
  };
}
