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
    Regions.indiaSouthAsia => regionIndiaSouthAsia,
    Regions.asiaPacific => regionAsiaPacific,
    Regions.worldwide => regionWorldwide,
    Regions.americas => regionAmericas,
    Regions.africaDiaspora => regionAfricaDiaspora,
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

  String localizeFilter(String filter) => switch (filter) {
    'All' => filterAll,
    'Upcoming' => filterUpcoming,
    'Pending' => filterPending,
    'Completed' => filterCompleted,
    _ => localizeCategory(filter),
  };
}
