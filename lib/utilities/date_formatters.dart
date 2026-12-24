/// Date helpers used across screens. Pure Dart.
abstract final class DateFormatters {
  static const List<String> _months = [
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
  static const List<String> _monthsShort = [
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
  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String monthName(int month) => _months[(month - 1) % 12];
  static String monthShort(int month) => _monthsShort[(month - 1) % 12];
  static String weekdayShort(DateTime date) => _weekdays[date.weekday - 1];

  /// e.g. "Sat, 14 Jan 2027"
  static String formatDate(DateTime date) =>
      '${weekdayShort(date)}, ${date.day} ${monthShort(date.month)} ${date.year}';

  /// e.g. "14 Jan"
  static String formatShort(DateTime date) =>
      '${date.day} ${monthShort(date.month)}';

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// "Today" / "Tomorrow" / "Yesterday" / "In 5 days" / "3 days overdue".
  static String relativeLabel(DateTime date, {DateTime? today}) {
    final now = dateOnly(today ?? DateTime.now());
    final diff = dateOnly(date).difference(now).inDays;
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
