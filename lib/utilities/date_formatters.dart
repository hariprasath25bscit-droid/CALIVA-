/// Date helpers used across screens. Pure Dart.
///
/// All human-readable formatting takes a [locale] language code ('en' or
/// 'ta', default 'en') so dates, months, weekdays, relative labels and
/// times follow the app's selected language. Math helpers
/// ([daysInMonth], [addMonths]) are locale-independent.
abstract final class DateFormatters {
  static const List<String> _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const List<String> _monthsShortEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const List<String> _weekdaysEn = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _monthsTa = [
    'ஜனவரி',
    'பிப்ரவரி',
    'மார்ச்',
    'ஏப்ரல்',
    'மே',
    'ஜூன்',
    'ஜூலை',
    'ஆகஸ்ட்',
    'செப்டம்பர்',
    'அக்டோபர்',
    'நவம்பர்',
    'டிசம்பர்',
  ];
  static const List<String> _monthsShortTa = [
    'ஜன.',
    'பிப்.',
    'மார்.',
    'ஏப்.',
    'மே',
    'ஜூன்',
    'ஜூலை',
    'ஆக.',
    'செப்.',
    'அக்.',
    'நவ.',
    'டிச.',
  ];
  static const List<String> _weekdaysTa = [
    'திங்.',
    'செவ்.',
    'புத.',
    'வியா.',
    'வெள்.',
    'சனி',
    'ஞாயி.',
  ];

  static bool _isTa(String locale) => locale == 'ta';

  static String monthName(int month, [String locale = 'en']) =>
      (_isTa(locale) ? _monthsTa : _monthsEn)[(month - 1) % 12];

  static String monthShort(int month, [String locale = 'en']) =>
      (_isTa(locale) ? _monthsShortTa : _monthsShortEn)[(month - 1) % 12];

  static String weekdayShort(DateTime date, [String locale = 'en']) =>
      (_isTa(locale) ? _weekdaysTa : _weekdaysEn)[date.weekday - 1];

  /// e.g. EN "Sat, 14 Jan 2027" / TA "சனி, 14 ஜன. 2027"
  static String formatDate(DateTime date, [String locale = 'en']) =>
      '${weekdayShort(date, locale)}, ${date.day} ${monthShort(date.month, locale)} ${date.year}';

  /// e.g. "14 Jan"
  static String formatShort(DateTime date, [String locale = 'en']) =>
      '${date.day} ${monthShort(date.month, locale)}';

  /// 12-hour time following the locale: EN "9:00 AM", TA "9:00 மு.ப."
  static String formatTime(DateTime date, [String locale = 'en']) {
    var hour = date.hour % 12;
    if (hour == 0) hour = 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = _isTa(locale)
        ? (date.hour < 12 ? 'மு.ப.' : 'பி.ப.')
        : (date.hour < 12 ? 'AM' : 'PM');
    return '$hour:$minute $suffix';
  }

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// "Today" / "Tomorrow" / "Yesterday" / "In 5 days" / "3 days overdue"
  /// (EN), localized equivalents for TA.
  static String relativeLabel(
    DateTime date, {
    DateTime? today,
    String locale = 'en',
  }) {
    final now = dateOnly(today ?? DateTime.now());
    final target = dateOnly(date);
    // Compare calendar dates in UTC so daylight-saving 23/25-hour days do not
    // turn "tomorrow" into "today" or "2 days" into "1 day".
    final diff = DateTime.utc(
      target.year,
      target.month,
      target.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    if (_isTa(locale)) {
      if (diff == 0) return 'இன்று';
      if (diff == 1) return 'நாளை';
      if (diff == -1) return 'நேற்று';
      if (diff > 1) return '$diff நாட்களில்';
      return '${-diff} நாட்கள் தாமதம்';
    }
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff > 1) return 'In $diff days';
    return '${-diff} days overdue';
  }

  /// Number of days in [month] of [year] (leap-year aware:
  /// DateTime(year, month + 1, 0) is the last day of [month]).
  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  /// Shifts [date] by [delta] months with correct year rollover
  /// (Dec + 1 -> Jan of next year, Jan - 1 -> Dec of previous year),
  /// clamping the day to the target month's length
  /// (Jan 31 + 1 month -> Feb 28/29, never Mar 2/3).
  static DateTime addMonths(DateTime date, int delta) {
    final shifted = DateTime(date.year, date.month + delta, 1);
    final day = date.day.clamp(1, daysInMonth(shifted.year, shifted.month));
    return DateTime(shifted.year, shifted.month, day);
  }
}
