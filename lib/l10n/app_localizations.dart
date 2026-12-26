import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CALIVA'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'My Plan'**
  String get navPlan;

  /// No description provided for @navDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get navDiscover;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @yourCulturalCalendar.
  ///
  /// In en, this message translates to:
  /// **'Your Tamil cultural calendar'**
  String get yourCulturalCalendar;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover traditions, plan dated tasks and milestones, and track what you have completed.'**
  String get homeSubtitle;

  /// No description provided for @statToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statToday;

  /// No description provided for @statWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statWeek;

  /// No description provided for @statOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statOverdue;

  /// No description provided for @statDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statDone;

  /// No description provided for @guideTeaserTitle.
  ///
  /// In en, this message translates to:
  /// **'Cultural calendar guide'**
  String get guideTeaserTitle;

  /// No description provided for @guideTeaserBody.
  ///
  /// In en, this message translates to:
  /// **'Pongal, Kolam, Puthandu and more â€” discover, understand, preserve.'**
  String get guideTeaserBody;

  /// No description provided for @guideTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cultural guide'**
  String get guideTooltip;

  /// No description provided for @todaySection.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySection;

  /// No description provided for @comingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get comingUp;

  /// No description provided for @viewPlan.
  ///
  /// In en, this message translates to:
  /// **'View plan'**
  String get viewPlan;

  /// No description provided for @nothingPlannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get nothingPlannedTitle;

  /// No description provided for @nothingPlannedMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a dated task, milestone or festival to start building your cultural calendar plan.'**
  String get nothingPlannedMessage;

  /// No description provided for @addPlanItem.
  ///
  /// In en, this message translates to:
  /// **'Add plan item'**
  String get addPlanItem;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Tamil Cultural Calendar'**
  String get calendarTitle;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @todayButton.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayButton;

  /// No description provided for @legendPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get legendPlan;

  /// No description provided for @legendObservance.
  ///
  /// In en, this message translates to:
  /// **'Cultural observance'**
  String get legendObservance;

  /// No description provided for @nothingOnDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get nothingOnDayTitle;

  /// No description provided for @nothingOnDayMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap + to plan a task, milestone or festival here.'**
  String get nothingOnDayMessage;

  /// No description provided for @addItemOnDay.
  ///
  /// In en, this message translates to:
  /// **'Add item on this day'**
  String get addItemOnDay;

  /// No description provided for @culturalObservances.
  ///
  /// In en, this message translates to:
  /// **'Cultural observances'**
  String get culturalObservances;

  /// No description provided for @culturalObservancesInMonth.
  ///
  /// In en, this message translates to:
  /// **'Cultural observances in {month}'**
  String culturalObservancesInMonth(String month);

  /// No description provided for @todaySuffix.
  ///
  /// In en, this message translates to:
  /// **', today'**
  String get todaySuffix;

  /// No description provided for @plannedItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 planned item} other{{count} planned items}}'**
  String plannedItems(int count);

  /// No description provided for @observanceItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cultural observance} other{{count} cultural observances}}'**
  String observanceItems(int count);

  /// No description provided for @myPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'My Plan'**
  String get myPlanTitle;

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{pending} pending Â· {completed} completed'**
  String planSummary(int pending, int completed);

  /// No description provided for @planOverdueSuffix.
  ///
  /// In en, this message translates to:
  /// **' Â· {count} overdue'**
  String planOverdueSuffix(int count);

  /// No description provided for @listTab.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listTab;

  /// No description provided for @calendarTab.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTab;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get filterUpcoming;

  /// No description provided for @filterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterPending;

  /// No description provided for @filterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// No description provided for @categoryTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get categoryTask;

  /// No description provided for @categoryMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get categoryMilestone;

  /// No description provided for @categoryFestival.
  ///
  /// In en, this message translates to:
  /// **'Festival'**
  String get categoryFestival;

  /// No description provided for @categoryCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get categoryCommunity;

  /// No description provided for @categoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// No description provided for @culturalCategoryTradition.
  ///
  /// In en, this message translates to:
  /// **'Tradition'**
  String get culturalCategoryTradition;

  /// No description provided for @culturalCategoryCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get culturalCategoryCustom;

  /// No description provided for @culturalCategoryHistorical.
  ///
  /// In en, this message translates to:
  /// **'Historical'**
  String get culturalCategoryHistorical;

  /// No description provided for @regionAll.
  ///
  /// In en, this message translates to:
  /// **'All regions'**
  String get regionAll;

  /// No description provided for @regionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get regionGeneral;

  /// No description provided for @planEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No plans yet'**
  String get planEmptyTitle;

  /// No description provided for @planNothingUnder.
  ///
  /// In en, this message translates to:
  /// **'Nothing under â€œ{filter}â€'**
  String planNothingUnder(String filter);

  /// No description provided for @planEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a festival preparation, tradition, or cultural milestone to get started.'**
  String get planEmptyMessage;

  /// No description provided for @formNewItem.
  ///
  /// In en, this message translates to:
  /// **'New plan item'**
  String get formNewItem;

  /// No description provided for @formEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit plan item'**
  String get formEditItem;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get titleLabel;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Prepare pongal dish'**
  String get titleHint;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please give this item a title.'**
  String get titleRequired;

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the title under 80 characters.'**
  String get titleTooLong;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesLabel;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'What to buy, who to invite, where...'**
  String get notesHint;

  /// No description provided for @descTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the description under 500 characters.'**
  String get descTooLong;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @regionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get regionLabel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @addToMyPlan.
  ///
  /// In en, this message translates to:
  /// **'Add to my plan'**
  String get addToMyPlan;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteItem;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'â€œ{title}â€ will be removed from your plan.'**
  String deleteConfirmMessage(String title);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @deletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Deleted â€œ{title}â€'**
  String deletedMessage(String title);

  /// No description provided for @addedToPlanDialog.
  ///
  /// In en, this message translates to:
  /// **'Added to your plan'**
  String get addedToPlanDialog;

  /// No description provided for @changesSavedDialog.
  ///
  /// In en, this message translates to:
  /// **'Changes saved to your plan'**
  String get changesSavedDialog;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {dateTime}'**
  String reminderAt(String dateTime);

  /// No description provided for @reminderPastError.
  ///
  /// In en, this message translates to:
  /// **'The reminder time must be in the future.'**
  String get reminderPastError;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover Tamil culture'**
  String get discoverTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search festivals, traditions, regions...'**
  String get searchHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get recommendedForYou;

  /// No description provided for @becauseSaved.
  ///
  /// In en, this message translates to:
  /// **'Because you saved {name}'**
  String becauseSaved(String name);

  /// No description provided for @relatedToPlan.
  ///
  /// In en, this message translates to:
  /// **'Related to festivals in your plan'**
  String get relatedToPlan;

  /// No description provided for @comingUpOn.
  ///
  /// In en, this message translates to:
  /// **'Coming up Â· {date}'**
  String comingUpOn(String date);

  /// No description provided for @exploreActivitiesCount.
  ///
  /// In en, this message translates to:
  /// **'Explore cultural activities Â· {count}'**
  String exploreActivitiesCount(int count);

  /// No description provided for @exploreActivities.
  ///
  /// In en, this message translates to:
  /// **'Explore cultural activities'**
  String get exploreActivities;

  /// No description provided for @noMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noMatchesTitle;

  /// No description provided for @noMatchesMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another search term, category or region â€” for example â€œharvestâ€, â€œIndiaâ€ or â€œlightsâ€.'**
  String get noMatchesMessage;

  /// No description provided for @yearRoundPractice.
  ///
  /// In en, this message translates to:
  /// **'year-round practice'**
  String get yearRoundPractice;

  /// No description provided for @nextDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String nextDateLabel(String date);

  /// No description provided for @typicallyInMonth.
  ///
  /// In en, this message translates to:
  /// **'typically {month}'**
  String typicallyInMonth(String month);

  /// No description provided for @bookmarkEntry.
  ///
  /// In en, this message translates to:
  /// **'Bookmark {name}'**
  String bookmarkEntry(String name);

  /// No description provided for @removeBookmarkEntry.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} bookmark'**
  String removeBookmarkEntry(String name);

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @yourBookmarks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your bookmarks Â· 1} other{Your bookmarks Â· {count}}}'**
  String yourBookmarks(int count);

  /// No description provided for @noBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get noBookmarksTitle;

  /// No description provided for @noBookmarksMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any cultural entry in Discover to save it here for quick access.'**
  String get noBookmarksMessage;

  /// No description provided for @exploreActivitiesButton.
  ///
  /// In en, this message translates to:
  /// **'Explore cultural activities'**
  String get exploreActivitiesButton;

  /// No description provided for @howCelebrated.
  ///
  /// In en, this message translates to:
  /// **'How it is celebrated'**
  String get howCelebrated;

  /// No description provided for @whyItMatters.
  ///
  /// In en, this message translates to:
  /// **'Why it matters'**
  String get whyItMatters;

  /// No description provided for @historicalBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Historical background'**
  String get historicalBackgroundLabel;

  /// No description provided for @sourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesLabel;

  /// No description provided for @historicalUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Historical background for {name} is not yet available. CALIVA publishes only verified information and will show this section once a reliable source has been added.'**
  String historicalUnavailable(String name);

  /// No description provided for @sourceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A source reference for {name} is not yet available. CALIVA publishes only verified information and will show this section once a reliable source has been added.'**
  String sourceUnavailable(String name);

  /// No description provided for @couldNotOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Could not open the source in your browser.'**
  String get couldNotOpenSource;

  /// No description provided for @yearRoundNoFixedDate.
  ///
  /// In en, this message translates to:
  /// **'Year-round practice Â· no fixed date'**
  String get yearRoundNoFixedDate;

  /// No description provided for @observedByPrefix.
  ///
  /// In en, this message translates to:
  /// **'Observed by'**
  String get observedByPrefix;

  /// No description provided for @bookmarkThisInfo.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this information'**
  String get bookmarkThisInfo;

  /// No description provided for @bookmarkedTapRemove.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked â€” tap to remove'**
  String get bookmarkedTapRemove;

  /// No description provided for @addNamedToPlan.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to my plan'**
  String addNamedToPlan(String name);

  /// No description provided for @addedNamedToPlan.
  ///
  /// In en, this message translates to:
  /// **'Added â€œ{name}â€ to My Plan for {date}'**
  String addedNamedToPlan(String name, String date);

  /// No description provided for @lunarNote.
  ///
  /// In en, this message translates to:
  /// **'Note: lunar and lunisolar festivals shift by a few weeks each year. CALIVA stores the usual Gregorian date â€” adjust it in My Plan if needed.'**
  String get lunarNote;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceLabel;

  /// No description provided for @matchDevice.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get matchDevice;

  /// No description provided for @matchDeviceSub.
  ///
  /// In en, this message translates to:
  /// **'Follow your Android system setting'**
  String get matchDeviceSub;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @lightThemeSub.
  ///
  /// In en, this message translates to:
  /// **'Always use the light theme'**
  String get lightThemeSub;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @darkThemeSub.
  ///
  /// In en, this message translates to:
  /// **'Always use the dark theme'**
  String get darkThemeSub;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get languageTamil;

  /// No description provided for @languageSub.
  ///
  /// In en, this message translates to:
  /// **'Language of the complete interface, dates and reminders'**
  String get languageSub;

  /// No description provided for @myPlanSection.
  ///
  /// In en, this message translates to:
  /// **'My Plan'**
  String get myPlanSection;

  /// No description provided for @clearCompletedItems.
  ///
  /// In en, this message translates to:
  /// **'Clear completed items'**
  String get clearCompletedItems;

  /// No description provided for @completedCountSub.
  ///
  /// In en, this message translates to:
  /// **'{count} completed'**
  String completedCountSub(int count);

  /// No description provided for @clearCompletedConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear completed items?'**
  String get clearCompletedConfirmTitle;

  /// No description provided for @clearCompletedConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} completed item(s) will be removed from your plan.'**
  String clearCompletedConfirmMessage(int count);

  /// No description provided for @clearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAction;

  /// No description provided for @clearCompletedDone.
  ///
  /// In en, this message translates to:
  /// **'Completed items cleared.'**
  String get clearCompletedDone;

  /// No description provided for @noCompletedToClear.
  ///
  /// In en, this message translates to:
  /// **'No completed items to clear.'**
  String get noCompletedToClear;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @notifAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get notifAllowed;

  /// No description provided for @notifDenied.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get notifDenied;

  /// No description provided for @notifPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications permission'**
  String get notifPermissionTitle;

  /// No description provided for @notifPermissionSubGranted.
  ///
  /// In en, this message translates to:
  /// **'Reminders can be delivered'**
  String get notifPermissionSubGranted;

  /// No description provided for @notifPermissionSubDenied.
  ///
  /// In en, this message translates to:
  /// **'Tap to allow reminder notifications'**
  String get notifPermissionSubDenied;

  /// No description provided for @exactAlarmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms'**
  String get exactAlarmsTitle;

  /// No description provided for @exactAlarmsSubGranted.
  ///
  /// In en, this message translates to:
  /// **'Reminders fire at the exact time'**
  String get exactAlarmsSubGranted;

  /// No description provided for @exactAlarmsSubDenied.
  ///
  /// In en, this message translates to:
  /// **'Tap to allow exact-time reminders'**
  String get exactAlarmsSubDenied;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About CALIVA'**
  String get aboutSection;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'CALIVA is your guide to cultural calendars â€” helping you discover, understand and preserve cultural heritage. Create a plan with dated tasks and milestones, review upcoming activities, and track completion.\n\nAll of your plan data stays on this device (offline-first).\n\nVersion 1.0.0'**
  String get aboutBody;

  /// No description provided for @loadingPlanSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading your cultural calendar plan'**
  String get loadingPlanSemantics;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as done'**
  String markDone(String name);

  /// No description provided for @markNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as not done'**
  String markNotDone(String name);

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Plan reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders for planned activities'**
  String get notifChannelDesc;

  /// No description provided for @notifTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Plan reminder'**
  String get notifTitleFallback;

  /// No description provided for @notifDueTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Due today at {time}'**
  String notifDueTodayAt(String time);

  /// No description provided for @notifDueTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow at {time}'**
  String notifDueTomorrowAt(String time);

  /// No description provided for @notifDueOn.
  ///
  /// In en, this message translates to:
  /// **'On {date} at {time}'**
  String notifDueOn(String date, String time);

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please waitâ€¦'**
  String get pleaseWait;

  /// No description provided for @culturalContentSection.
  ///
  /// In en, this message translates to:
  /// **'Tamil cultural content'**
  String get culturalContentSection;

  /// No description provided for @manageContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage cultural content'**
  String get manageContentTitle;

  /// No description provided for @manageContentSub.
  ///
  /// In en, this message translates to:
  /// **'Catalog structure, verification status and sources for Tamil cultural content'**
  String get manageContentSub;

  /// No description provided for @verifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedLabel;

  /// No description provided for @incompleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get incompleteLabel;

  /// No description provided for @verifiedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified ({count})'**
  String verifiedCountLabel(int count);

  /// No description provided for @incompleteCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Incomplete ({count})'**
  String incompleteCountLabel(int count);

  /// No description provided for @noVerifiedEntries.
  ///
  /// In en, this message translates to:
  /// **'No verified entries.'**
  String get noVerifiedEntries;

  /// No description provided for @allVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Every entry currently passes publishing validation.'**
  String get allVerifiedMessage;

  /// No description provided for @exportCatalogTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export catalog JSON'**
  String get exportCatalogTooltip;

  /// No description provided for @editEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editEntryTooltip(String name);

  /// No description provided for @removeEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeEntryTooltip(String name);

  /// No description provided for @removeEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this entry?'**
  String get removeEntryTitle;

  /// No description provided for @removeEntryMessage.
  ///
  /// In en, this message translates to:
  /// **'â€œ{name}â€ will be removed from the cultural catalog. Bookmarks pointing to it will no longer resolve.'**
  String removeEntryMessage(String name);

  /// No description provided for @removeEntryAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeEntryAction;

  /// No description provided for @removedEntryMessage.
  ///
  /// In en, this message translates to:
  /// **'Removed â€œ{name}â€'**
  String removedEntryMessage(String name);

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntry;

  /// No description provided for @catalogCopied.
  ///
  /// In en, this message translates to:
  /// **'Catalog JSON copied (version {version}, {count} entries)'**
  String catalogCopied(int version, int count);

  /// No description provided for @catalogSummary.
  ///
  /// In en, this message translates to:
  /// **'Catalog v{version} Â· {count} entries Â· {verified} verified'**
  String catalogSummary(int version, int count, int verified);

  /// No description provided for @catalogAuditNote.
  ///
  /// In en, this message translates to:
  /// **'Verified entries pass all publishing checks (required fields, controlled category/region, valid dates, and at least one reliable source). Incomplete entries are never presented as final content. Duplicate ids and names are rejected.'**
  String get catalogAuditNote;

  /// No description provided for @cannotSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot save this entry'**
  String get cannotSaveTitle;

  /// No description provided for @backAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// No description provided for @okAction.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okAction;

  /// No description provided for @savedEntryMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved â€œ{name}â€'**
  String savedEntryMessage(String name);

  /// No description provided for @editCulturalEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit cultural entry'**
  String get editCulturalEntry;

  /// No description provided for @addCulturalEntry.
  ///
  /// In en, this message translates to:
  /// **'Add cultural entry'**
  String get addCulturalEntry;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get fieldName;

  /// No description provided for @fieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pongal'**
  String get fieldNameHint;

  /// No description provided for @entryIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Entry ID *'**
  String get entryIdLabel;

  /// No description provided for @entryIdHint.
  ///
  /// In en, this message translates to:
  /// **'auto from name, lowercase slug'**
  String get entryIdHint;

  /// No description provided for @regionSpecificLabel.
  ///
  /// In en, this message translates to:
  /// **'Region (specific) *'**
  String get regionSpecificLabel;

  /// No description provided for @regionSpecificHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tamil Nadu, India'**
  String get regionSpecificHint;

  /// No description provided for @descriptionField.
  ///
  /// In en, this message translates to:
  /// **'Description *'**
  String get descriptionField;

  /// No description provided for @descriptionFieldHint.
  ///
  /// In en, this message translates to:
  /// **'How it is celebrated / practised'**
  String get descriptionFieldHint;

  /// No description provided for @significanceField.
  ///
  /// In en, this message translates to:
  /// **'Significance *'**
  String get significanceField;

  /// No description provided for @significanceFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Why it matters culturally'**
  String get significanceFieldHint;

  /// No description provided for @historicalOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Historical background (optional)'**
  String get historicalOptionalLabel;

  /// No description provided for @historicalOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Only verified facts, backed by a source below. Leave empty if not verified.'**
  String get historicalOptionalHint;

  /// No description provided for @usualMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Usual month'**
  String get usualMonthLabel;

  /// No description provided for @yearRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Year-round'**
  String get yearRoundLabel;

  /// No description provided for @dayOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Day (optional)'**
  String get dayOptionalLabel;

  /// No description provided for @observedByField.
  ///
  /// In en, this message translates to:
  /// **'Observed by *'**
  String get observedByField;

  /// No description provided for @observedByFieldHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tamil communities worldwide'**
  String get observedByFieldHint;

  /// No description provided for @sourcesRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources *'**
  String get sourcesRequiredLabel;

  /// No description provided for @sourcesRequiredNote.
  ///
  /// In en, this message translates to:
  /// **'At least one reliable source (https) is required. Entries without a source cannot be saved.'**
  String get sourcesRequiredNote;

  /// No description provided for @sourceNumber.
  ///
  /// In en, this message translates to:
  /// **'Source {number}'**
  String sourceNumber(int number);

  /// No description provided for @removeSourceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove source'**
  String get removeSourceTooltip;

  /// No description provided for @sourceTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Source title'**
  String get sourceTitleLabel;

  /// No description provided for @sourceTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pongal | Britannica'**
  String get sourceTitleHint;

  /// No description provided for @publisherLabel.
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get publisherLabel;

  /// No description provided for @publisherHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Encyclopaedia Britannica'**
  String get publisherHint;

  /// No description provided for @sourceUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'URL (https)'**
  String get sourceUrlLabel;

  /// No description provided for @addAnotherSource.
  ///
  /// In en, this message translates to:
  /// **'Add another source'**
  String get addAnotherSource;

  /// No description provided for @fixingIssuesNote.
  ///
  /// In en, this message translates to:
  /// **'Note: fixing validation issues and saving will update this entry in the catalog.'**
  String get fixingIssuesNote;

  /// No description provided for @aroundDay.
  ///
  /// In en, this message translates to:
  /// **'(around day {day})'**
  String aroundDay(int day);

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get reminderOff;

  /// No description provided for @reminderOn.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get reminderOn;

  /// No description provided for @reminderWhen.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderWhen;

  /// No description provided for @reminderPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick reminder time'**
  String get reminderPickTime;

  /// No description provided for @reminderNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is needed to schedule reminders.'**
  String get reminderNeedsPermission;

  /// No description provided for @reminderPast.
  ///
  /// In en, this message translates to:
  /// **'Reminder time is in the past; it will not be scheduled.'**
  String get reminderPast;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @issueEmpty.
  ///
  /// In en, this message translates to:
  /// **'{field} must not be empty'**
  String issueEmpty(String field);

  /// No description provided for @issueSlug.
  ///
  /// In en, this message translates to:
  /// **'ID must be a lowercase slug (a-z, 0-9, -)'**
  String get issueSlug;

  /// No description provided for @issueCategory.
  ///
  /// In en, this message translates to:
  /// **'Category must be one of {options}'**
  String issueCategory(String options);

  /// No description provided for @issueRegionCategory.
  ///
  /// In en, this message translates to:
  /// **'Region category must be a known region'**
  String get issueRegionCategory;

  /// No description provided for @issueMonthRange.
  ///
  /// In en, this message translates to:
  /// **'Month must be between 1 and 12'**
  String get issueMonthRange;

  /// No description provided for @issueDayRange.
  ///
  /// In en, this message translates to:
  /// **'Day must be between 1 and 31'**
  String get issueDayRange;

  /// No description provided for @issueDayWithoutMonth.
  ///
  /// In en, this message translates to:
  /// **'Enter a usual month to set a day, or leave the day empty for year-round practices'**
  String get issueDayWithoutMonth;

  /// No description provided for @issueSourceRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one source reference is required'**
  String get issueSourceRequired;

  /// No description provided for @issueSourceUrl.
  ///
  /// In en, this message translates to:
  /// **'Source URL must be a valid https URL: {url}'**
  String issueSourceUrl(String url);

  /// No description provided for @issueHistoricalSource.
  ///
  /// In en, this message translates to:
  /// **'Historical information requires a source reference'**
  String get issueHistoricalSource;

  /// No description provided for @issueDuplicateId.
  ///
  /// In en, this message translates to:
  /// **'Duplicate ID in catalog'**
  String get issueDuplicateId;

  /// No description provided for @issueDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'Duplicate name in catalog'**
  String get issueDuplicateName;

  /// No description provided for @issueNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry not found in catalog'**
  String get issueNotFound;

  /// No description provided for @issueJsonInvalid.
  ///
  /// In en, this message translates to:
  /// **'Not valid JSON'**
  String get issueJsonInvalid;

  /// No description provided for @issueJsonObject.
  ///
  /// In en, this message translates to:
  /// **'Expected an object with entries'**
  String get issueJsonObject;

  /// No description provided for @issueEntriesList.
  ///
  /// In en, this message translates to:
  /// **'Entries must be a list'**
  String get issueEntriesList;

  /// No description provided for @issueEntryObject.
  ///
  /// In en, this message translates to:
  /// **'Each entry must be an object'**
  String get issueEntryObject;

  /// No description provided for @issueMalformedEntry.
  ///
  /// In en, this message translates to:
  /// **'Malformed entry object'**
  String get issueMalformedEntry;

  /// No description provided for @regionTamilNadu.
  ///
  /// In en, this message translates to:
  /// **'Tamil Nadu'**
  String get regionTamilNadu;

  /// No description provided for @regionTamilDiaspora.
  ///
  /// In en, this message translates to:
  /// **'Tamil diaspora'**
  String get regionTamilDiaspora;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your Tamil cultural calendar'**
  String get homeHeadline;

  /// No description provided for @regionalFilters.
  ///
  /// In en, this message translates to:
  /// **'Tamil region filters'**
  String get regionalFilters;

  /// No description provided for @regionalFiltersSub.
  ///
  /// In en, this message translates to:
  /// **'Show observances for Tamil Nadu or the Tamil diaspora.'**
  String get regionalFiltersSub;

  /// No description provided for @culturalEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tamil cultural observances'**
  String get culturalEventsTitle;

  /// No description provided for @noEventsForMonth.
  ///
  /// In en, this message translates to:
  /// **'No Tamil cultural observances for {month}.'**
  String noEventsForMonth(Object month);

  /// No description provided for @homeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Tamil observances'**
  String get homeUpcoming;

  /// No description provided for @homeNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No cultural observances in the next few weeks.'**
  String get homeNoEvents;

  /// No description provided for @discoverSub.
  ///
  /// In en, this message translates to:
  /// **'Explore verified Tamil traditions, festivals, and customs.'**
  String get discoverSub;

  /// No description provided for @discoverSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Tamil traditions, festivals, customs...'**
  String get discoverSearchHint;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Cultural Guide'**
  String get guideTitle;

  /// No description provided for @guideHeadline.
  ///
  /// In en, this message translates to:
  /// **'Explore Tamil culture'**
  String get guideHeadline;

  /// No description provided for @guideSub.
  ///
  /// In en, this message translates to:
  /// **'Traditions, festivals, customs and history — backed by sources.'**
  String get guideSub;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'My Cultural Plan'**
  String get planTitle;

  /// No description provided for @planHeadline.
  ///
  /// In en, this message translates to:
  /// **'Plan your Tamil cultural activities'**
  String get planHeadline;

  /// No description provided for @planSub.
  ///
  /// In en, this message translates to:
  /// **'Create tasks and milestones, track what\'s done, and stay ready for upcoming observances.'**
  String get planSub;

  /// No description provided for @emptyHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'No Tamil observances this month'**
  String get emptyHomeTitle;

  /// No description provided for @emptyHomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another region or add your own cultural activity to the plan.'**
  String get emptyHomeMessage;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Tamil observances'**
  String get upcomingEvents;

  /// No description provided for @noUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'No cultural observances in the next few weeks.'**
  String get noUpcomingEvents;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Tamil observances this month'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another region or add your own cultural activity to the plan.'**
  String get homeEmptyBody;

  /// No description provided for @planEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a festival preparation, tradition, or cultural milestone to get started.'**
  String get planEmptyBody;

  /// No description provided for @calendarRegionalFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Tamil region filters'**
  String get calendarRegionalFiltersTitle;

  /// No description provided for @calendarRegionalFiltersSub.
  ///
  /// In en, this message translates to:
  /// **'Show observances for Tamil Nadu or the Tamil diaspora.'**
  String get calendarRegionalFiltersSub;

  /// No description provided for @culturalEvents.
  ///
  /// In en, this message translates to:
  /// **'Tamil cultural observances'**
  String get culturalEvents;

  /// No description provided for @sourceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source} other{{count} sources}}'**
  String sourceCount(int count);

  /// No description provided for @alreadyInPlan.
  ///
  /// In en, this message translates to:
  /// **'This observance is already in your plan.'**
  String get alreadyInPlan;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
