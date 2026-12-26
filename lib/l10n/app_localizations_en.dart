// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CALIVA';

  @override
  String get navHome => 'Home';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navPlan => 'My Plan';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navSaved => 'Saved';

  @override
  String get navSettings => 'Settings';

  @override
  String get yourCulturalCalendar => 'Your Tamil cultural calendar';

  @override
  String get homeSubtitle =>
      'Discover traditions, plan dated tasks and milestones, and track what you have completed.';

  @override
  String get statToday => 'Today';

  @override
  String get statWeek => 'This week';

  @override
  String get statOverdue => 'Overdue';

  @override
  String get statDone => 'Done';

  @override
  String get guideTeaserTitle => 'Cultural calendar guide';

  @override
  String get guideTeaserBody =>
      'Pongal, Kolam, Puthandu and more â€” discover, understand, preserve.';

  @override
  String get guideTooltip => 'Cultural guide';

  @override
  String get todaySection => 'Today';

  @override
  String get comingUp => 'Coming up';

  @override
  String get viewPlan => 'View plan';

  @override
  String get nothingPlannedTitle => 'Nothing planned yet';

  @override
  String get nothingPlannedMessage =>
      'Add a dated task, milestone or festival to start building your cultural calendar plan.';

  @override
  String get addPlanItem => 'Add plan item';

  @override
  String get calendarTitle => 'Tamil Cultural Calendar';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get todayButton => 'Today';

  @override
  String get legendPlan => 'Your plan';

  @override
  String get legendObservance => 'Cultural observance';

  @override
  String get nothingOnDayTitle => 'Nothing on this day';

  @override
  String get nothingOnDayMessage =>
      'Tap + to plan a task, milestone or festival here.';

  @override
  String get addItemOnDay => 'Add item on this day';

  @override
  String get culturalObservances => 'Cultural observances';

  @override
  String culturalObservancesInMonth(String month) {
    return 'Cultural observances in $month';
  }

  @override
  String get todaySuffix => ', today';

  @override
  String plannedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planned items',
      one: '1 planned item',
    );
    return '$_temp0';
  }

  @override
  String observanceItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cultural observances',
      one: '1 cultural observance',
    );
    return '$_temp0';
  }

  @override
  String get myPlanTitle => 'My Plan';

  @override
  String planSummary(int pending, int completed) {
    return '$pending pending Â· $completed completed';
  }

  @override
  String planOverdueSuffix(int count) {
    return ' Â· $count overdue';
  }

  @override
  String get listTab => 'List';

  @override
  String get calendarTab => 'Calendar';

  @override
  String get filterAll => 'All';

  @override
  String get filterUpcoming => 'Upcoming';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get categoryTask => 'Task';

  @override
  String get categoryMilestone => 'Milestone';

  @override
  String get categoryFestival => 'Festival';

  @override
  String get categoryCommunity => 'Community';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get culturalCategoryTradition => 'Tradition';

  @override
  String get culturalCategoryCustom => 'Custom';

  @override
  String get culturalCategoryHistorical => 'Historical';

  @override
  String get regionAll => 'All regions';

  @override
  String get regionGeneral => 'General';

  @override
  String get planEmptyTitle => 'No plans yet';

  @override
  String planNothingUnder(String filter) {
    return 'Nothing under â€œ$filterâ€';
  }

  @override
  String get planEmptyMessage =>
      'Add a festival preparation, tradition, or cultural milestone to get started.';

  @override
  String get formNewItem => 'New plan item';

  @override
  String get formEditItem => 'Edit plan item';

  @override
  String get titleLabel => 'Title *';

  @override
  String get titleHint => 'e.g. Prepare pongal dish';

  @override
  String get titleRequired => 'Please give this item a title.';

  @override
  String get titleTooLong => 'Keep the title under 80 characters.';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String get notesHint => 'What to buy, who to invite, where...';

  @override
  String get descTooLong => 'Keep the description under 500 characters.';

  @override
  String get categoryLabel => 'Category';

  @override
  String get regionLabel => 'Region';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get addToMyPlan => 'Add to my plan';

  @override
  String get deleteItem => 'Delete';

  @override
  String get deleteConfirmTitle => 'Delete this item?';

  @override
  String deleteConfirmMessage(String title) {
    return 'â€œ$titleâ€ will be removed from your plan.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get undo => 'Undo';

  @override
  String deletedMessage(String title) {
    return 'Deleted â€œ$titleâ€';
  }

  @override
  String get addedToPlanDialog => 'Added to your plan';

  @override
  String get changesSavedDialog => 'Changes saved to your plan';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String reminderAt(String dateTime) {
    return 'Reminder: $dateTime';
  }

  @override
  String get reminderPastError => 'The reminder time must be in the future.';

  @override
  String get discoverTitle => 'Discover Tamil culture';

  @override
  String get searchHint => 'Search festivals, traditions, regions...';

  @override
  String get allCategories => 'All categories';

  @override
  String get recommendedForYou => 'Recommended for you';

  @override
  String becauseSaved(String name) {
    return 'Because you saved $name';
  }

  @override
  String get relatedToPlan => 'Related to festivals in your plan';

  @override
  String comingUpOn(String date) {
    return 'Coming up Â· $date';
  }

  @override
  String exploreActivitiesCount(int count) {
    return 'Explore cultural activities Â· $count';
  }

  @override
  String get exploreActivities => 'Explore cultural activities';

  @override
  String get noMatchesTitle => 'No matches found';

  @override
  String get noMatchesMessage =>
      'Try another search term, category or region â€” for example â€œharvestâ€, â€œIndiaâ€ or â€œlightsâ€.';

  @override
  String get yearRoundPractice => 'year-round practice';

  @override
  String nextDateLabel(String date) {
    return 'Next: $date';
  }

  @override
  String typicallyInMonth(String month) {
    return 'typically $month';
  }

  @override
  String bookmarkEntry(String name) {
    return 'Bookmark $name';
  }

  @override
  String removeBookmarkEntry(String name) {
    return 'Remove $name bookmark';
  }

  @override
  String get savedTitle => 'Saved';

  @override
  String yourBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your bookmarks Â· $count',
      one: 'Your bookmarks Â· 1',
    );
    return '$_temp0';
  }

  @override
  String get noBookmarksTitle => 'No bookmarks yet';

  @override
  String get noBookmarksMessage =>
      'Tap the bookmark icon on any cultural entry in Discover to save it here for quick access.';

  @override
  String get exploreActivitiesButton => 'Explore cultural activities';

  @override
  String get howCelebrated => 'How it is celebrated';

  @override
  String get whyItMatters => 'Why it matters';

  @override
  String get historicalBackgroundLabel => 'Historical background';

  @override
  String get sourcesLabel => 'Sources';

  @override
  String historicalUnavailable(String name) {
    return 'Historical background for $name is not yet available. CALIVA publishes only verified information and will show this section once a reliable source has been added.';
  }

  @override
  String sourceUnavailable(String name) {
    return 'A source reference for $name is not yet available. CALIVA publishes only verified information and will show this section once a reliable source has been added.';
  }

  @override
  String get couldNotOpenSource => 'Could not open the source in your browser.';

  @override
  String get yearRoundNoFixedDate => 'Year-round practice Â· no fixed date';

  @override
  String get observedByPrefix => 'Observed by';

  @override
  String get bookmarkThisInfo => 'Bookmark this information';

  @override
  String get bookmarkedTapRemove => 'Bookmarked â€” tap to remove';

  @override
  String addNamedToPlan(String name) {
    return 'Add $name to my plan';
  }

  @override
  String addedNamedToPlan(String name, String date) {
    return 'Added â€œ$nameâ€ to My Plan for $date';
  }

  @override
  String get lunarNote =>
      'Note: lunar and lunisolar festivals shift by a few weeks each year. CALIVA stores the usual Gregorian date â€” adjust it in My Plan if needed.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get matchDevice => 'Match device';

  @override
  String get matchDeviceSub => 'Follow your Android system setting';

  @override
  String get lightTheme => 'Light';

  @override
  String get lightThemeSub => 'Always use the light theme';

  @override
  String get darkTheme => 'Dark';

  @override
  String get darkThemeSub => 'Always use the dark theme';

  @override
  String get languageSection => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'Tamil';

  @override
  String get languageSub =>
      'Language of the complete interface, dates and reminders';

  @override
  String get myPlanSection => 'My Plan';

  @override
  String get clearCompletedItems => 'Clear completed items';

  @override
  String completedCountSub(int count) {
    return '$count completed';
  }

  @override
  String get clearCompletedConfirmTitle => 'Clear completed items?';

  @override
  String clearCompletedConfirmMessage(int count) {
    return '$count completed item(s) will be removed from your plan.';
  }

  @override
  String get clearAction => 'Clear';

  @override
  String get clearCompletedDone => 'Completed items cleared.';

  @override
  String get noCompletedToClear => 'No completed items to clear.';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get notifAllowed => 'Allowed';

  @override
  String get notifDenied => 'Not allowed';

  @override
  String get notifPermissionTitle => 'Notifications permission';

  @override
  String get notifPermissionSubGranted => 'Reminders can be delivered';

  @override
  String get notifPermissionSubDenied => 'Tap to allow reminder notifications';

  @override
  String get exactAlarmsTitle => 'Exact alarms';

  @override
  String get exactAlarmsSubGranted => 'Reminders fire at the exact time';

  @override
  String get exactAlarmsSubDenied => 'Tap to allow exact-time reminders';

  @override
  String get aboutSection => 'About CALIVA';

  @override
  String get aboutBody =>
      'CALIVA is your guide to cultural calendars â€” helping you discover, understand and preserve cultural heritage. Create a plan with dated tasks and milestones, review upcoming activities, and track completion.\n\nAll of your plan data stays on this device (offline-first).\n\nVersion 1.0.0';

  @override
  String get loadingPlanSemantics => 'Loading your cultural calendar plan';

  @override
  String markDone(String name) {
    return 'Mark $name as done';
  }

  @override
  String markNotDone(String name) {
    return 'Mark $name as not done';
  }

  @override
  String get doneLabel => 'Done';

  @override
  String get notifChannelName => 'Plan reminders';

  @override
  String get notifChannelDesc => 'Reminders for planned activities';

  @override
  String get notifTitleFallback => 'Plan reminder';

  @override
  String notifDueTodayAt(String time) {
    return 'Due today at $time';
  }

  @override
  String notifDueTomorrowAt(String time) {
    return 'Due tomorrow at $time';
  }

  @override
  String notifDueOn(String date, String time) {
    return 'On $date at $time';
  }

  @override
  String get pleaseWait => 'Please waitâ€¦';

  @override
  String get culturalContentSection => 'Tamil cultural content';

  @override
  String get manageContentTitle => 'Manage cultural content';

  @override
  String get manageContentSub =>
      'Catalog structure, verification status and sources for Tamil cultural content';

  @override
  String get verifiedLabel => 'Verified';

  @override
  String get incompleteLabel => 'Incomplete';

  @override
  String verifiedCountLabel(int count) {
    return 'Verified ($count)';
  }

  @override
  String incompleteCountLabel(int count) {
    return 'Incomplete ($count)';
  }

  @override
  String get noVerifiedEntries => 'No verified entries.';

  @override
  String get allVerifiedMessage =>
      'Every entry currently passes publishing validation.';

  @override
  String get exportCatalogTooltip => 'Export catalog JSON';

  @override
  String editEntryTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String removeEntryTooltip(String name) {
    return 'Remove $name';
  }

  @override
  String get removeEntryTitle => 'Remove this entry?';

  @override
  String removeEntryMessage(String name) {
    return 'â€œ$nameâ€ will be removed from the cultural catalog. Bookmarks pointing to it will no longer resolve.';
  }

  @override
  String get removeEntryAction => 'Remove';

  @override
  String removedEntryMessage(String name) {
    return 'Removed â€œ$nameâ€';
  }

  @override
  String get addEntry => 'Add entry';

  @override
  String catalogCopied(int version, int count) {
    return 'Catalog JSON copied (version $version, $count entries)';
  }

  @override
  String catalogSummary(int version, int count, int verified) {
    return 'Catalog v$version Â· $count entries Â· $verified verified';
  }

  @override
  String get catalogAuditNote =>
      'Verified entries pass all publishing checks (required fields, controlled category/region, valid dates, and at least one reliable source). Incomplete entries are never presented as final content. Duplicate ids and names are rejected.';

  @override
  String get cannotSaveTitle => 'Cannot save this entry';

  @override
  String get backAction => 'Back';

  @override
  String get okAction => 'OK';

  @override
  String savedEntryMessage(String name) {
    return 'Saved â€œ$nameâ€';
  }

  @override
  String get editCulturalEntry => 'Edit cultural entry';

  @override
  String get addCulturalEntry => 'Add cultural entry';

  @override
  String get fieldName => 'Name *';

  @override
  String get fieldNameHint => 'e.g. Pongal';

  @override
  String get entryIdLabel => 'Entry ID *';

  @override
  String get entryIdHint => 'auto from name, lowercase slug';

  @override
  String get regionSpecificLabel => 'Region (specific) *';

  @override
  String get regionSpecificHint => 'e.g. Tamil Nadu, India';

  @override
  String get descriptionField => 'Description *';

  @override
  String get descriptionFieldHint => 'How it is celebrated / practised';

  @override
  String get significanceField => 'Significance *';

  @override
  String get significanceFieldHint => 'Why it matters culturally';

  @override
  String get historicalOptionalLabel => 'Historical background (optional)';

  @override
  String get historicalOptionalHint =>
      'Only verified facts, backed by a source below. Leave empty if not verified.';

  @override
  String get usualMonthLabel => 'Usual month';

  @override
  String get yearRoundLabel => 'Year-round';

  @override
  String get dayOptionalLabel => 'Day (optional)';

  @override
  String get observedByField => 'Observed by *';

  @override
  String get observedByFieldHint => 'e.g. Tamil communities worldwide';

  @override
  String get sourcesRequiredLabel => 'Sources *';

  @override
  String get sourcesRequiredNote =>
      'At least one reliable source (https) is required. Entries without a source cannot be saved.';

  @override
  String sourceNumber(int number) {
    return 'Source $number';
  }

  @override
  String get removeSourceTooltip => 'Remove source';

  @override
  String get sourceTitleLabel => 'Source title';

  @override
  String get sourceTitleHint => 'e.g. Pongal | Britannica';

  @override
  String get publisherLabel => 'Publisher';

  @override
  String get publisherHint => 'e.g. Encyclopaedia Britannica';

  @override
  String get sourceUrlLabel => 'URL (https)';

  @override
  String get addAnotherSource => 'Add another source';

  @override
  String get fixingIssuesNote =>
      'Note: fixing validation issues and saving will update this entry in the catalog.';

  @override
  String aroundDay(int day) {
    return '(around day $day)';
  }

  @override
  String get reminderOff => 'No reminder';

  @override
  String get reminderOn => 'Remind me';

  @override
  String get reminderWhen => 'Reminder time';

  @override
  String get reminderPickTime => 'Pick reminder time';

  @override
  String get reminderNeedsPermission =>
      'Notification permission is needed to schedule reminders.';

  @override
  String get reminderPast =>
      'Reminder time is in the past; it will not be scheduled.';

  @override
  String get fieldRequired => 'Required';

  @override
  String issueEmpty(String field) {
    return '$field must not be empty';
  }

  @override
  String get issueSlug => 'ID must be a lowercase slug (a-z, 0-9, -)';

  @override
  String issueCategory(String options) {
    return 'Category must be one of $options';
  }

  @override
  String get issueRegionCategory => 'Region category must be a known region';

  @override
  String get issueMonthRange => 'Month must be between 1 and 12';

  @override
  String get issueDayRange => 'Day must be between 1 and 31';

  @override
  String get issueDayWithoutMonth =>
      'Enter a usual month to set a day, or leave the day empty for year-round practices';

  @override
  String get issueSourceRequired => 'At least one source reference is required';

  @override
  String issueSourceUrl(String url) {
    return 'Source URL must be a valid https URL: $url';
  }

  @override
  String get issueHistoricalSource =>
      'Historical information requires a source reference';

  @override
  String get issueDuplicateId => 'Duplicate ID in catalog';

  @override
  String get issueDuplicateName => 'Duplicate name in catalog';

  @override
  String get issueNotFound => 'Entry not found in catalog';

  @override
  String get issueJsonInvalid => 'Not valid JSON';

  @override
  String get issueJsonObject => 'Expected an object with entries';

  @override
  String get issueEntriesList => 'Entries must be a list';

  @override
  String get issueEntryObject => 'Each entry must be an object';

  @override
  String get issueMalformedEntry => 'Malformed entry object';

  @override
  String get regionTamilNadu => 'Tamil Nadu';

  @override
  String get regionTamilDiaspora => 'Tamil diaspora';

  @override
  String get homeHeadline => 'Your Tamil cultural calendar';

  @override
  String get regionalFilters => 'Tamil region filters';

  @override
  String get regionalFiltersSub =>
      'Show observances for Tamil Nadu or the Tamil diaspora.';

  @override
  String get culturalEventsTitle => 'Tamil cultural observances';

  @override
  String noEventsForMonth(Object month) {
    return 'No Tamil cultural observances for $month.';
  }

  @override
  String get homeUpcoming => 'Upcoming Tamil observances';

  @override
  String get homeNoEvents => 'No cultural observances in the next few weeks.';

  @override
  String get discoverSub =>
      'Explore verified Tamil traditions, festivals, and customs.';

  @override
  String get discoverSearchHint =>
      'Search Tamil traditions, festivals, customs...';

  @override
  String get guideTitle => 'Cultural Guide';

  @override
  String get guideHeadline => 'Explore Tamil culture';

  @override
  String get guideSub =>
      'Traditions, festivals, customs and history — backed by sources.';

  @override
  String get planTitle => 'My Cultural Plan';

  @override
  String get planHeadline => 'Plan your Tamil cultural activities';

  @override
  String get planSub =>
      'Create tasks and milestones, track what\'s done, and stay ready for upcoming observances.';

  @override
  String get emptyHomeTitle => 'No Tamil observances this month';

  @override
  String get emptyHomeMessage =>
      'Try another region or add your own cultural activity to the plan.';

  @override
  String get upcomingEvents => 'Upcoming Tamil observances';

  @override
  String get noUpcomingEvents =>
      'No cultural observances in the next few weeks.';

  @override
  String get homeEmptyTitle => 'No Tamil observances this month';

  @override
  String get homeEmptyBody =>
      'Try another region or add your own cultural activity to the plan.';

  @override
  String get planEmptyBody =>
      'Add a festival preparation, tradition, or cultural milestone to get started.';

  @override
  String get calendarRegionalFiltersTitle => 'Tamil region filters';

  @override
  String get calendarRegionalFiltersSub =>
      'Show observances for Tamil Nadu or the Tamil diaspora.';

  @override
  String get culturalEvents => 'Tamil cultural observances';

  @override
  String sourceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInPlan => 'This observance is already in your plan.';
}
