// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'CALIVA';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navCalendar => 'நாட்காட்டி';

  @override
  String get navPlan => 'என் திட்டம்';

  @override
  String get navDiscover => 'கண்டறி';

  @override
  String get navSaved => 'சேமித்தவை';

  @override
  String get navSettings => 'அமைப்புகள்';

  @override
  String get yourCulturalCalendar => 'உங்கள் தமிழ் பண்பாட்டு நாட்காட்டி';

  @override
  String get homeSubtitle =>
      'கலாச்சார மரபுகளைக் கண்டறிந்து, தேதியிட்ட பணிகள் மற்றும் மைல்கற்களைத் திட்டமிட்டு, நிறைவைக் கண்காணியுங்கள்.';

  @override
  String get statToday => 'இன்று';

  @override
  String get statWeek => 'இந்த வாரம்';

  @override
  String get statOverdue => 'தாமதம்';

  @override
  String get statDone => 'முடிந்தவை';

  @override
  String get guideTeaserTitle => 'கலாச்சார நாட்காட்டி வழிகாட்டி';

  @override
  String get guideTeaserBody =>
      'பொங்கல், கோலம், புத்தாண்டு மற்றும் பல — கண்டறியுங்கள், புரிந்துகொள்ளுங்கள், பாதுகாப்புங்கள்.';

  @override
  String get guideTooltip => 'கலாச்சார வழிகாட்டி';

  @override
  String get todaySection => 'இன்று';

  @override
  String get comingUp => 'வரவிருப்பவை';

  @override
  String get viewPlan => 'திட்டத்தைக் காண்';

  @override
  String get nothingPlannedTitle => 'இதுவரை எதுவும் திட்டமிடப்படவில்லை';

  @override
  String get nothingPlannedMessage =>
      'தேதியிட்ட பணி, மைல்கல் அல்லது பண்டிகையைச் சேர்த்து உங்கள் கலாச்சார நாட்காட்டித் திட்டத்தைத் தொடங்குங்கள்.';

  @override
  String get addPlanItem => 'திட்ட உருப்படியைச் சேர்';

  @override
  String get calendarTitle => 'தமிழ் பண்பாட்டு நாட்காட்டி';

  @override
  String get previousMonth => 'முந்தைய மாதம்';

  @override
  String get nextMonth => 'அடுத்த மாதம்';

  @override
  String get todayButton => 'இன்று';

  @override
  String get legendPlan => 'உங்கள் திட்டம்';

  @override
  String get legendObservance => 'கலாச்சார நிகழ்வு';

  @override
  String get nothingOnDayTitle => 'இந்த நாளில் எதுவுமில்லை';

  @override
  String get nothingOnDayMessage =>
      'இங்கே பணி, மைல்கல் அல்லது பண்டிகையைத் திட்டமிட + ஐத் தட்டவும்.';

  @override
  String get addItemOnDay => 'இந்த நாளில் உருப்படியைச் சேர்';

  @override
  String get culturalObservances => 'கலாச்சார நிகழ்வுகள்';

  @override
  String culturalObservancesInMonth(String month) {
    return '$month இல் கலாச்சார நிகழ்வுகள்';
  }

  @override
  String get todaySuffix => ', இன்று';

  @override
  String plannedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count திட்டமிடப்பட்ட உருப்படிகள்',
    );
    return '$_temp0';
  }

  @override
  String observanceItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கலாச்சார நிகழ்வுகள்',
    );
    return '$_temp0';
  }

  @override
  String get myPlanTitle => 'என் திட்டம்';

  @override
  String planSummary(int pending, int completed) {
    return '$pending நிலுவையில் · $completed முடிந்தன';
  }

  @override
  String planOverdueSuffix(int count) {
    return ' · $count தாமதம்';
  }

  @override
  String get listTab => 'பட்டியல்';

  @override
  String get calendarTab => 'நாட்காட்டி';

  @override
  String get filterAll => 'அனைத்தும்';

  @override
  String get filterUpcoming => 'வரவிருப்பவை';

  @override
  String get filterPending => 'நிலுவையில்';

  @override
  String get filterCompleted => 'முடிந்தவை';

  @override
  String get categoryTask => 'பணி';

  @override
  String get categoryMilestone => 'மைல்கல்';

  @override
  String get categoryFestival => 'பண்டிகை';

  @override
  String get categoryCommunity => 'சமூகம்';

  @override
  String get categoryPersonal => 'தனிப்பட்ட';

  @override
  String get culturalCategoryTradition => 'மரபு';

  @override
  String get culturalCategoryCustom => 'வழக்கம்';

  @override
  String get culturalCategoryHistorical => 'வரலாற்று';

  @override
  String get regionAll => 'அனைத்துப் பகுதிகள்';

  @override
  String get regionGeneral => 'பொது';

  @override
  String get planEmptyTitle => 'இன்னும் திட்டங்கள் இல்லை';

  @override
  String planNothingUnder(String filter) {
    return '“$filter” இன் கீழ் எதுவுமில்லை';
  }

  @override
  String get planEmptyMessage =>
      'தொடங்க ஒரு திருவிழா தயாரிப்பு, மரபு அல்லது பண்பாட்டு மைல்கல்லைச் சேர்க்கவும்.';

  @override
  String get formNewItem => 'புதிய திட்ட உருப்படி';

  @override
  String get formEditItem => 'திட்ட உருப்படியைத் திருத்து';

  @override
  String get titleLabel => 'தலைப்பு *';

  @override
  String get titleHint => 'எ.கா. பொங்கல் உணவு தயாரிக்கவும்';

  @override
  String get titleRequired =>
      'தயவுசெய்து இந்த உருப்படிக்குத் தலைப்பு கொடுக்கவும்.';

  @override
  String get titleTooLong => 'தலைப்பை 80 எழுத்துகளுக்குக் குறைவாக வைக்கவும்.';

  @override
  String get notesLabel => 'குறிப்புகள் (விருப்பமானது)';

  @override
  String get notesHint => 'வாங்க வேண்டியவை, அழைக்க வேண்டியவர்கள், இடம்...';

  @override
  String get descTooLong =>
      'விளக்கத்தை 500 எழுத்துகளுக்குக் குறைவாக வைக்கவும்.';

  @override
  String get categoryLabel => 'வகை';

  @override
  String get regionLabel => 'பகுதி';

  @override
  String get saveChanges => 'மாற்றங்களைச் சேமி';

  @override
  String get addToMyPlan => 'என் திட்டத்தில் சேர்';

  @override
  String get deleteItem => 'நீக்கு';

  @override
  String get deleteConfirmTitle => 'இந்த உருப்படியை நீக்கவா?';

  @override
  String deleteConfirmMessage(String title) {
    return '“$title” உங்கள் திட்டத்திலிருந்து நீக்கப்படும்.';
  }

  @override
  String get cancel => 'ரத்து';

  @override
  String get confirm => 'உறுதிப்படுத்து';

  @override
  String get undo => 'மீட்டமை';

  @override
  String deletedMessage(String title) {
    return '“$title” நீக்கப்பட்டது';
  }

  @override
  String get addedToPlanDialog => 'உங்கள் திட்டத்தில் சேர்க்கப்பட்டது';

  @override
  String get changesSavedDialog => 'மாற்றங்கள் திட்டத்தில் சேமிக்கப்பட்டன';

  @override
  String get reminderLabel => 'நினைவூட்டல்';

  @override
  String reminderAt(String dateTime) {
    return 'நினைவூட்டல்: $dateTime';
  }

  @override
  String get reminderPastError =>
      'நினைவூட்டல் நேரம் எதிர்காலத்தில் இருக்க வேண்டும்.';

  @override
  String get discoverTitle => 'தமிழ் பண்பாட்டை கண்டறி';

  @override
  String get searchHint => 'பண்டிகைகள், மரபுகள், பகுதிகளைத் தேடவும்...';

  @override
  String get allCategories => 'அனைத்து வகைகள்';

  @override
  String get recommendedForYou => 'உங்களுக்குப் பரிந்துரைக்கப்பட்டவை';

  @override
  String becauseSaved(String name) {
    return '$name ஐச் சேமித்ததால்';
  }

  @override
  String get relatedToPlan => 'உங்கள் திட்டத்தിലെ பண்டிகைகளுடன் தொடர்புடையது';

  @override
  String comingUpOn(String date) {
    return 'வரவிருப்பது · $date';
  }

  @override
  String exploreActivitiesCount(int count) {
    return 'கலாச்சார செயல்களை ஆராயுங்கள் · $count';
  }

  @override
  String get exploreActivities => 'கலாச்சார செயல்களை ஆராயுங்கள்';

  @override
  String get noMatchesTitle => 'பொருத்தங்கள் எதுவும் இல்லை';

  @override
  String get noMatchesMessage =>
      'வேறு தேடல் சொல், வகை அல்லது பகுதியை முயற்சிக்கவும் — எடுத்துக்காட்டாக “அறுவடை”, “இந்தியா” அல்லது “விளக்குகள்”.';

  @override
  String get yearRoundPractice => 'ஆண்டு முழுவதும் நடைமுறை';

  @override
  String nextDateLabel(String date) {
    return 'அடுத்து: $date';
  }

  @override
  String typicallyInMonth(String month) {
    return 'வழக்கமாக $month இல்';
  }

  @override
  String bookmarkEntry(String name) {
    return '$name ஐப் புத்தகக்குறியிடு';
  }

  @override
  String removeBookmarkEntry(String name) {
    return '$name புத்தகக்குறியை நீக்கு';
  }

  @override
  String get savedTitle => 'சேமித்தவை';

  @override
  String yourBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'உங்கள் புத்தகக்குறிகள் · $count',
    );
    return '$_temp0';
  }

  @override
  String get noBookmarksTitle => 'இதுவரை புத்தகக்குறிகள் இல்லை';

  @override
  String get noBookmarksMessage =>
      'விரைவாக அணுக, கண்டறி பகுதியில் எந்த கலாச்சார உள்ளீட்டிலும் புத்தகக்குறி ஐகானைத் தட்டி இங்கே சேமிக்கவும்.';

  @override
  String get exploreActivitiesButton => 'கலாச்சார செயல்களை ஆராயுங்கள்';

  @override
  String get howCelebrated => 'இது எவ்வாறு கொண்டாடப்படுகிறது';

  @override
  String get whyItMatters => 'ஏன் முக்கியம்';

  @override
  String get historicalBackgroundLabel => 'வரலாற்றுப் பின்னணி';

  @override
  String get sourcesLabel => 'ஆதாரங்கள்';

  @override
  String historicalUnavailable(String name) {
    return '$name பற்றிய வரலாற்றுப் பின்னணி இன்னும் கிடைக்கவில்லை. CALIVA சரிபார்க்கப்பட்ட தகவல்களை மட்டுமே வெளியிடுகிறது; நம்பகமான ஆதாரம் சேர்க்கப்பட்டவுடன் இந்தப் பகுதி தோன்றும்.';
  }

  @override
  String sourceUnavailable(String name) {
    return '$name க்கான ஆதாரக் குறிப்பு இன்னும் கிடைக்கவில்லை. CALIVA சரிபார்க்கப்பட்ட தகவல்களை மட்டுமே வெளியிடுகிறது; நம்பகமான ஆதாரம் சேர்க்கப்பட்டவுடன் இந்தப் பகுதி தோன்றும்.';
  }

  @override
  String get couldNotOpenSource =>
      'மூலத்தை உங்கள் உலாவியில் திறக்க முடியவில்லை.';

  @override
  String get yearRoundNoFixedDate => 'ஆண்டு முழுவதும் · நிலையான தேதி இல்லை';

  @override
  String get observedByPrefix => 'பின்பற்றுவோர்';

  @override
  String get bookmarkThisInfo => 'இந்தத் தகவலைப் புத்தகக்குறியிடு';

  @override
  String get bookmarkedTapRemove =>
      'புத்தகக்குறியிடப்பட்டது — நீக்கத் தட்டவும்';

  @override
  String addNamedToPlan(String name) {
    return '$name ஐ என் திட்டத்தில் சேர்';
  }

  @override
  String addedNamedToPlan(String name, String date) {
    return '“$name” $date க்கு என் திட்டத்தில் சேர்க்கப்பட்டது';
  }

  @override
  String get lunarNote =>
      'குறிப்பு: சந்திர மற்றும் சந்திர-சூரிய பண்டிகைகள் ஒவ்வொரு ஆண்டும் சில வாரங்கள் மாறும். CALIVA வழக்கமான கிரெகோரியன் தேதியைச் சேமிக்கிறது — தேவைப்பட்டால் என் திட்டத்தில் சரிசெய்யவும்.';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get appearanceLabel => 'தோற்றம்';

  @override
  String get matchDevice => 'சாதனத்துடன் பொருத்து';

  @override
  String get matchDeviceSub => 'உங்கள் Android அமைப்பைப் பின்பற்றவும்';

  @override
  String get lightTheme => 'வெளிச்சம்';

  @override
  String get lightThemeSub =>
      'எப்போதும் வெளிச்சக் கருப்பொருளைப் பயன்படுத்தவும்';

  @override
  String get darkTheme => 'இருள்';

  @override
  String get darkThemeSub => 'எப்போதும் இருள் கருப்பொருளைப் பயன்படுத்தவும்';

  @override
  String get languageSection => 'மொழி';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get languageSub =>
      'முழு இடைமுகம், தேதிகள் மற்றும் நினைவூட்டல்களின் மொழி';

  @override
  String get myPlanSection => 'என் திட்டம்';

  @override
  String get clearCompletedItems => 'முடிந்த உருப்படிகளை அழி';

  @override
  String completedCountSub(int count) {
    return '$count முடிந்தவை';
  }

  @override
  String get clearCompletedConfirmTitle => 'முடிந்த உருப்படிகளை அழிக்கவா?';

  @override
  String clearCompletedConfirmMessage(int count) {
    return '$count முடிந்த உருப்படி(கள்) உங்கள் திட்டத்திலிருந்து நீக்கப்படும்.';
  }

  @override
  String get clearAction => 'அழி';

  @override
  String get clearCompletedDone => 'முடிந்த உருப்படிகள் அழிக்கப்பட்டன.';

  @override
  String get noCompletedToClear => 'அழிக்க முடிந்த உருப்படிகள் இல்லை.';

  @override
  String get notificationsSection => 'அறிவிப்புகள்';

  @override
  String get notifAllowed => 'அனுமதிக்கப்பட்டது';

  @override
  String get notifDenied => 'அனுமதி இல்லை';

  @override
  String get notifPermissionTitle => 'அறிவிப்பு அனுமதி';

  @override
  String get notifPermissionSubGranted => 'நினைவூட்டல்கள் வழங்கப்படும்';

  @override
  String get notifPermissionSubDenied =>
      'நினைவூட்டல் அறிவிப்புகளை அனுமதிக்கத் தட்டவும்';

  @override
  String get exactAlarmsTitle => 'சரியான நேர அலாரங்கள்';

  @override
  String get exactAlarmsSubGranted => 'நினைவூட்டல்கள் சரியான நேரத்தில் வரும்';

  @override
  String get exactAlarmsSubDenied =>
      'சரியான நேர நினைவூட்டல்களை அனுமதிக்கத் தட்டவும்';

  @override
  String get aboutSection => 'CALIVA பற்றி';

  @override
  String get aboutBody =>
      'CALIVA உங்கள் கலாச்சார நாட்காட்டிகளுக்கான வழிகாட்டி — கலாச்சார பாரம்பரியத்தைக் கண்டறிய, புரிந்துகொள்ள மற்றும் பாதுகாக்க உதவுகிறது. தேதியிட்ட பணிகள் மற்றும் மைல்கற்களுடன் திட்டத்தை உருவாக்குங்கள், வரவிருக்கும் செயல்களை மதிப்பாய்வு செய்யுங்கள், நிறைவைக் கண்காணியுங்கள்.\n\nஉங்கள் திட்டத் தரவு அனைத்தும் இந்தச் சாதனத்திலேயே இருக்கும் (முதலில் சாதனத்தில்).\n\nபதிப்பு 1.0.0';

  @override
  String get loadingPlanSemantics =>
      'உங்கள் கலாச்சார நாட்காட்டித் திட்டம் ஏற்றப்படுகிறது';

  @override
  String markDone(String name) {
    return '$name ஐ முடிந்ததாகக் குறி';
  }

  @override
  String markNotDone(String name) {
    return '$name ஐ முடியவில்லை எனக் குறி';
  }

  @override
  String get doneLabel => 'முடிந்தது';

  @override
  String get notifChannelName => 'திட்ட நினைவூட்டல்கள்';

  @override
  String get notifChannelDesc => 'திட்டமிடப்பட்ட செயல்களுக்கான நினைவூட்டல்கள்';

  @override
  String get notifTitleFallback => 'திட்ட நினைவூட்டல்';

  @override
  String notifDueTodayAt(String time) {
    return 'இன்று $time க்கு';
  }

  @override
  String notifDueTomorrowAt(String time) {
    return 'நாளை $time க்கு';
  }

  @override
  String notifDueOn(String date, String time) {
    return '$date அன்று $time க்கு';
  }

  @override
  String get pleaseWait => 'தயவுசெய்து காத்திருக்கவும்…';

  @override
  String get culturalContentSection => 'தமிழ் பண்பாட்டு உள்ளடக்கம்';

  @override
  String get manageContentTitle => 'கலாச்சார உள்ளடக்கத்தை நிர்வகி';

  @override
  String get manageContentSub =>
      'தமிழ் பண்பாட்டு உள்ளடக்கத்தின் பட்டியல் அமைப்பு, சரிபார்ப்பு நிலை மற்றும் ஆதாரங்கள்';

  @override
  String get verifiedLabel => 'சரிபார்க்கப்பட்டது';

  @override
  String get incompleteLabel => 'முழுமையற்றது';

  @override
  String verifiedCountLabel(int count) {
    return 'சரிபார்க்கப்பட்டவை ($count)';
  }

  @override
  String incompleteCountLabel(int count) {
    return 'முழுமையற்றவை ($count)';
  }

  @override
  String get noVerifiedEntries => 'சரிபார்க்கப்பட்ட உள்ளீடுகள் இல்லை.';

  @override
  String get allVerifiedMessage =>
      'ஒவ்வொரு உள்ளீடும் வெளியீட்டுச் சரிபார்ப்பில் தேர்ச்சி பெற்றுள்ளது.';

  @override
  String get exportCatalogTooltip => 'பட்டியல் JSON ஐ ஏற்றுமதி செய்';

  @override
  String editEntryTooltip(String name) {
    return '$name ஐத் திருத்து';
  }

  @override
  String removeEntryTooltip(String name) {
    return '$name ஐ நீக்கு';
  }

  @override
  String get removeEntryTitle => 'இந்த உள்ளீட்டை நீக்கவா?';

  @override
  String removeEntryMessage(String name) {
    return '“$name” கலாச்சாரப் பட்டியலிலிருந்து நீக்கப்படும். அதைச் சுட்டும் புத்தகக்குறிகள் இனி செயல்படாது.';
  }

  @override
  String get removeEntryAction => 'நீக்கு';

  @override
  String removedEntryMessage(String name) {
    return '“$name” நீக்கப்பட்டது';
  }

  @override
  String get addEntry => 'உள்ளீட்டைச் சேர்';

  @override
  String catalogCopied(int version, int count) {
    return 'பட்டியல் JSON நகலெடுக்கப்பட்டது (பதிப்பு $version, $count உள்ளீடுகள்)';
  }

  @override
  String catalogSummary(int version, int count, int verified) {
    return 'பட்டியல் v$version · $count உள்ளீடுகள் · $verified சரிபார்க்கப்பட்டவை';
  }

  @override
  String get catalogAuditNote =>
      'சரிபார்க்கப்பட்ட உள்ளீடுகள் அனைத்து வெளியீட்டுச் சோதனைகளிலும் தேர்ச்சி பெறும் (தேவையான புலங்கள், கட்டுப்படுத்தப்பட்ட வகை/பகுதி, செல்லுபடியாகும் தேதிகள், குறைந்தது ஒரு நம்பகமான ஆதாரம்). முழுமையற்ற உள்ளீடுகள் இறுதி உள்ளடக்கமாகக் காட்டப்படாது. நகல் ஐடிகள் மற்றும் பெயர்கள் நிராகரிக்கப்படும்.';

  @override
  String get cannotSaveTitle => 'இந்த உள்ளீட்டைச் சேமிக்க முடியாது';

  @override
  String get backAction => 'பின்செல்';

  @override
  String get okAction => 'சரி';

  @override
  String savedEntryMessage(String name) {
    return '“$name” சேமிக்கப்பட்டது';
  }

  @override
  String get editCulturalEntry => 'கலாச்சார உள்ளீட்டைத் திருத்து';

  @override
  String get addCulturalEntry => 'கலாச்சார உள்ளீட்டைச் சேர்';

  @override
  String get fieldName => 'பெயர் *';

  @override
  String get fieldNameHint => 'எ.கா. பொங்கல்';

  @override
  String get entryIdLabel => 'உள்ளீட்டு ஐடி *';

  @override
  String get entryIdHint => 'பெயரிலிருந்து தானாக, சிறிய எழுத்து ஸ்லக்';

  @override
  String get regionSpecificLabel => 'பகுதி (குறிப்பிட்டது) *';

  @override
  String get regionSpecificHint => 'எ.கா. தமிழ் நாடு, இந்தியா';

  @override
  String get descriptionField => 'விளக்கம் *';

  @override
  String get descriptionFieldHint =>
      'இது எவ்வாறு கொண்டாடப்படுகிறது / நடைமுறைப்படுத்தப்படுகிறது';

  @override
  String get significanceField => 'முக்கியத்துவம் *';

  @override
  String get significanceFieldHint => 'இது கலாச்சார ரீதியாக ஏன் முக்கியம்';

  @override
  String get historicalOptionalLabel => 'வரலாற்றுப் பின்னணி (விருப்பமானது)';

  @override
  String get historicalOptionalHint =>
      'கீழுள்ள ஆதாரம் ஆதரிக்கும் சரிபார்க்கப்பட்ட உண்மைகள் மட்டும். சரிபார்க்கப்படவில்லை எனில் காலியாக விடவும்.';

  @override
  String get usualMonthLabel => 'வழக்கமான மாதம்';

  @override
  String get yearRoundLabel => 'ஆண்டு முழுவதும்';

  @override
  String get dayOptionalLabel => 'நாள் (விருப்பமானது)';

  @override
  String get observedByField => 'பின்பற்றுவோர் *';

  @override
  String get observedByFieldHint => 'எ.கா. உலகம் முழுவதும் தமிழ் சமூகங்கள்';

  @override
  String get sourcesRequiredLabel => 'ஆதாரங்கள் *';

  @override
  String get sourcesRequiredNote =>
      'குறைந்தது ஒரு நம்பகமான ஆதாரம் (https) தேவை. ஆதாரம் இல்லாத உள்ளீடுகளைச் சேமிக்க முடியாது.';

  @override
  String sourceNumber(int number) {
    return 'ஆதாரம் $number';
  }

  @override
  String get removeSourceTooltip => 'ஆதாரத்தை நீக்கு';

  @override
  String get sourceTitleLabel => 'ஆதாரத் தலைப்பு';

  @override
  String get sourceTitleHint => 'எ.கா. பொங்கல் | Britannica';

  @override
  String get publisherLabel => 'வெளியீட்டாளர்';

  @override
  String get publisherHint => 'எ.கா. Encyclopaedia Britannica';

  @override
  String get sourceUrlLabel => 'URL (https)';

  @override
  String get addAnotherSource => 'மற்றொரு ஆதாரத்தைச் சேர்';

  @override
  String get fixingIssuesNote =>
      'குறிப்பு: சரிபார்ப்புப் பிரச்சினைகளைச் சரிசெய்து சேமிப்பது இந்த உள்ளீட்டைப் பட்டியலில் புதுப்பிக்கும்.';

  @override
  String aroundDay(int day) {
    return '(சுமார் $day ஆம் நாள்)';
  }

  @override
  String get reminderOff => 'நினைவூட்டல் இல்லை';

  @override
  String get reminderOn => 'எனக்கு நினைவூட்டு';

  @override
  String get reminderWhen => 'நினைவூட்டல் நேரம்';

  @override
  String get reminderPickTime => 'நினைவூட்டல் நேரத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get reminderNeedsPermission =>
      'நினைவூட்டல்களை திட்டமிட அறிவிப்பு அனுமதி தேவை.';

  @override
  String get reminderPast =>
      'நினைவூட்டல் நேரம் கடந்துவிட்டது; அது திட்டமிடப்படாது.';

  @override
  String get fieldRequired => 'தேவை';

  @override
  String issueEmpty(String field) {
    return '$field காலியாக இருக்கக்கூடாது';
  }

  @override
  String get issueSlug =>
      'ஐடி சிறிய எழுத்து ஸ்லக்காக இருக்க வேண்டும் (a-z, 0-9, -)';

  @override
  String issueCategory(String options) {
    return 'வகை பின்வருவனவற்றில் ஒன்றாக இருக்க வேண்டும்: $options';
  }

  @override
  String get issueRegionCategory =>
      'பகுதி வகை அறியப்பட்ட பகுதியாக இருக்க வேண்டும்';

  @override
  String get issueMonthRange => 'மாதம் 1 முதல் 12 வரை இருக்க வேண்டும்';

  @override
  String get issueDayRange => 'நாள் 1 முதல் 31 வரை இருக்க வேண்டும்';

  @override
  String get issueDayWithoutMonth =>
      'நாளைக் குறிப்பிட வழக்கமான மாதத்தைத் தேர்ந்தெடுக்கவும், அல்லது ஆண்டு முழுவதும் நடக்கும் நடைமுறைகளுக்கு நாளை காலியாக விடவும்';

  @override
  String get issueSourceRequired => 'குறைந்தது ஒரு ஆதாரக் குறிப்பு தேவை';

  @override
  String issueSourceUrl(String url) {
    return 'ஆதார URL செல்லுபடியாகும் https URL ஆக இருக்க வேண்டும்: $url';
  }

  @override
  String get issueHistoricalSource =>
      'வரலாற்றுத் தகவலுக்கு ஆதாரக் குறிப்பு தேவை';

  @override
  String get issueDuplicateId => 'பட்டியலில் நகல் ஐடி';

  @override
  String get issueDuplicateName => 'பட்டியலில் நகல் பெயர்';

  @override
  String get issueNotFound => 'உள்ளீடு பட்டியலில் கிடைக்கவில்லை';

  @override
  String get issueJsonInvalid => 'செல்லுபடியாகாத JSON';

  @override
  String get issueJsonObject => 'உள்ளீடுகளுடன் பொருள் எதிர்பார்க்கப்பட்டது';

  @override
  String get issueEntriesList => 'உள்ளீடுகள் பட்டியலாக இருக்க வேண்டும்';

  @override
  String get issueEntryObject => 'ஒவ்வொரு உள்ளீடும் பொருளாக இருக்க வேண்டும்';

  @override
  String get issueMalformedEntry => 'தவறான உள்ளீட்டுப் பொருள்';

  @override
  String get regionTamilNadu => 'தமிழ்நாடு';

  @override
  String get regionTamilDiaspora => 'தமிழ் புலம்பெயர்';

  @override
  String get homeHeadline => 'உங்கள் தமிழ் பண்பாட்டு நாட்காட்டி';

  @override
  String get regionalFilters => 'தமிழ் பகுதி வடிகட்டிகள்';

  @override
  String get regionalFiltersSub =>
      'தமிழ்நாடு அல்லது தமிழ் புலம்பெயர் சமூகத்திற்கான கொண்டாட்டங்களைக் காண்பிக்கவும்.';

  @override
  String get culturalEventsTitle => 'தமிழ் பண்பாட்டு கொண்டாட்டங்கள்';

  @override
  String noEventsForMonth(Object month) {
    return '$month மாதத்தில் தமிழ் பண்பாட்டு கொண்டாட்டங்கள் இல்லை.';
  }

  @override
  String get homeUpcoming => 'வரவிருக்கும் தமிழ் கொண்டாட்டங்கள்';

  @override
  String get homeNoEvents =>
      'அடுத்த சில வாரங்களில் பண்பாட்டு கொண்டாட்டங்கள் இல்லை.';

  @override
  String get discoverSub =>
      'சரிபார்க்கப்பட்ட தமிழ் மரபுகள், திருவிழாக்கள் மற்றும் பழக்கவழக்கங்களை ஆராயுங்கள்.';

  @override
  String get discoverSearchHint =>
      'தமிழ் மரபுகள், திருவிழாக்கள், பழக்கவழக்கங்களைத் தேடுங்கள்...';

  @override
  String get guideTitle => 'பண்பாட்டு வழிகாட்டி';

  @override
  String get guideHeadline => 'தமிழ் பண்பாட்டை ஆராயுங்கள்';

  @override
  String get guideSub =>
      'மரபுகள், திருவிழாக்கள், பழக்கவழக்கங்கள் மற்றும் வரலாறு — ஆதாரங்களுடன்.';

  @override
  String get planTitle => 'என் பண்பாட்டு திட்டம்';

  @override
  String get planHeadline =>
      'உங்கள் தமிழ் பண்பாட்டு செயல்பாடுகளைத் திட்டமிடுங்கள்';

  @override
  String get planSub =>
      'பணிகள் மற்றும் மைல்கற்களை உருவாக்கி, முடிந்தவற்றைக் கண்காணித்து, வரவிருக்கும் கொண்டாட்டங்களுக்கு தயாராகுங்கள்.';

  @override
  String get emptyHomeTitle => 'இந்த மாதத்தில் தமிழ் கொண்டாட்டங்கள் இல்லை';

  @override
  String get emptyHomeMessage =>
      'வேறு பகுதியை முயற்சிக்கவும் அல்லது உங்கள் சொந்த பண்பாட்டு செயல்பாட்டைத் திட்டத்தில் சேர்க்கவும்.';

  @override
  String get upcomingEvents => 'வரவிருக்கும் தமிழ் கொண்டாட்டங்கள்';

  @override
  String get noUpcomingEvents =>
      'அடுத்த சில வாரங்களில் பண்பாட்டு கொண்டாட்டங்கள் இல்லை.';

  @override
  String get homeEmptyTitle => 'இந்த மாதத்தில் தமிழ் கொண்டாட்டங்கள் இல்லை';

  @override
  String get homeEmptyBody =>
      'வேறு பகுதியை முயற்சிக்கவும் அல்லது உங்கள் சொந்த பண்பாட்டு செயல்பாட்டைத் திட்டத்தில் சேர்க்கவும்.';

  @override
  String get planEmptyBody =>
      'தொடங்க ஒரு திருவிழா தயாரிப்பு, மரபு அல்லது பண்பாட்டு மைல்கல்லைச் சேர்க்கவும்.';

  @override
  String get calendarRegionalFiltersTitle => 'தமிழ் பகுதி வடிகட்டிகள்';

  @override
  String get calendarRegionalFiltersSub =>
      'தமிழ்நாடு அல்லது தமிழ் புலம்பெயர் சமூகத்திற்கான கொண்டாட்டங்களைக் காண்பிக்கவும்.';

  @override
  String get culturalEvents => 'தமிழ் பண்பாட்டு கொண்டாட்டங்கள்';

  @override
  String sourceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஆதாரங்கள்',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInPlan => 'இந்த நிகழ்வு ஏற்கனவே உங்கள் திட்டத்தில் உள்ளது.';
}
