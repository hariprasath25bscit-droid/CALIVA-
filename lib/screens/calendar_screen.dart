import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/screens/event_form_screen.dart';
import 'package:caliva/screens/guide_detail_screen.dart';
import 'package:caliva/services/cultural_guide_service.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/animated_list_item.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/event_card.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Complete monthly calendar.
///
/// - Accurate month navigation (previous / next / Today) with directional
///   transitions; month lengths and leap years handled by [DateFormatters].
/// - Today (device local date) is highlighted and labelled for screen readers.
/// - Tapping a day shows full details below: the user's plan items for that
///   day plus any cultural observances on that date.
/// - A regional filter narrows both plan items and observances.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.provider,
    required this.bookmarkProvider,
    this.embedded = false,
    this.culturalRepository,
  });

  /// Shared catalog for observances; falls back to the seed facade.
  final CulturalRepository? culturalRepository;

  /// When true (inside My Plan's calendar view) the screen's own AppBar
  /// is omitted — the host screen provides the title/navigation.
  final bool embedded;

  final CalendarProvider provider;
  final BookmarkProvider bookmarkProvider;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _selectedDay;
  int _direction = 1;
  String _regionFilter = Regions.all;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDay = DateFormatters.dateOnly(now);
  }

  void _moveMonth(int delta) {
    setState(() {
      _direction = delta.sign;
      // addMonths normalises year rollover (Dec+1 -> Jan next year) and
      // clamps the day to the target month's real length.
      final moved = DateFormatters.addMonths(_visibleMonth, delta);
      _visibleMonth = DateTime(moved.year, moved.month);
      // Keep the selected day inside the visible month (clamped to its
      // length) instead of showing stale details from the previous month.
      final day = _selectedDay.day.clamp(
        1,
        DateFormatters.daysInMonth(_visibleMonth.year, _visibleMonth.month),
      );
      _selectedDay = DateTime(_visibleMonth.year, _visibleMonth.month, day);
    });
  }

  void _goToday() {
    final now = DateFormatters.dateOnly(DateTime.now());
    setState(() {
      _direction = _visibleMonth.isBefore(now) ? 1 : -1;
      _visibleMonth = DateTime(now.year, now.month);
      _selectedDay = now;
    });
  }

  void _openForm(BuildContext context, {CalendarEvent? event}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventFormScreen(
          provider: widget.provider,
          event: event,
          initialDate: event?.date ?? _selectedDay,
        ),
      ),
    );
  }

  /// Plan items on [day] passing the regional filter.
  List<CalendarEvent> _filteredEventsOn(DateTime day) => widget.provider
      .eventsOn(day)
      .where((e) => Regions.matches(_regionFilter, e.region))
      .toList();

  /// Occurrence date of [entry] inside [month] (first-of-month anchor), or
  /// null when the entry does not fall in that month. Uses the entry's
  /// usual month/day with leap-safe clamping via nextOccurrence.
  DateTime? _occurrenceInMonth(CulturalEntry entry, DateTime month) {
    if (entry.typicalMonth != month.month) return null;
    final occurrence = entry.nextOccurrence(
      from: DateTime(month.year, month.month, 1),
    );
    return (occurrence.year == month.year && occurrence.month == month.month)
        ? occurrence
        : null;
  }

  /// Single source of truth for observances: the shared, user-managed
  /// catalog when available, otherwise the seed catalog.
  List<CulturalEntry> get _entries =>
      widget.culturalRepository?.all ?? CulturalGuideService.entries;

  /// Cultural observances falling on [day] under the regional filter.
  List<CulturalEntry> _observancesOn(DateTime day) => _entries
      .where((e) => Regions.matches(_regionFilter, Regions.regionForEntry(e)))
      .where((e) {
        final occ = _occurrenceInMonth(e, day);
        return occ != null && DateFormatters.isSameDay(occ, day);
      })
      .toList();

  /// All cultural observances in the visible month (filtered by region).
  List<(CulturalEntry, DateTime)> _monthObservances() => [
    for (final e in _entries)
      if (Regions.matches(_regionFilter, Regions.regionForEntry(e)) &&
          _occurrenceInMonth(e, _visibleMonth) != null)
        (e, _occurrenceInMonth(e, _visibleMonth)!),
  ]..sort((a, b) => a.$2.compareTo(b.$2));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final daysInMonth = DateFormatters.daysInMonth(
      _visibleMonth.year,
      _visibleMonth.month,
    );
    final firstWeekday = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
    ).weekday; // Mon=1
    final leadingBlanks = firstWeekday - 1;
    final today = DateFormatters.dateOnly(DateTime.now());

    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(title: Text(context.l10n.calendarTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.provider,
          widget.bookmarkProvider,
        ]),
        builder: (context, _) {
          final dayEvents = _filteredEventsOn(_selectedDay);
          final dayObservances = _observancesOn(_selectedDay);
          final monthObservances = _monthObservances();

          return ResponsiveCenter(
            child: ListView(
              padding: AppSpacing.page,
              children: [
                // --- Month header: previous / title / next / Today ---
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      tooltip: context.l10n.previousMonth,
                      onPressed: () => _moveMonth(-1),
                    ),
                    Expanded(
                      child: Text(
                        '${DateFormatters.monthName(_visibleMonth.month, context.localeCode)} ${_visibleMonth.year}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      tooltip: context.l10n.nextMonth,
                      onPressed: () => _moveMonth(1),
                    ),
                    TextButton(
                      onPressed: _goToday,
                      child: Text(context.l10n.todayButton),
                    ),
                  ],
                ),
                const Gap(height: AppSpacing.sm),

                // --- Regional filter ---
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final r in Regions.filters) ...[
                        ChoiceChip(
                          label: Text(context.l10n.localizeRegion(r)),
                          selected: _regionFilter == r,
                          onSelected: (_) => setState(() => _regionFilter = r),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
                const Gap(),

                // --- Weekday header ---
                Row(
                  children: [
                    for (final d in [
                      for (var i = 0; i < 7; i++)
                        DateFormatters.weekdayShort(
                          DateTime(2024, 1, 1).add(Duration(days: i)),
                          context.localeCode,
                        ),
                    ])
                      Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const Gap(height: AppSpacing.sm),

                // --- Month grid (animated, directional) ---
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(0.08 * _direction, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: GridView.builder(
                    key: ValueKey(
                      '${_visibleMonth.year}-${_visibleMonth.month}',
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                    itemCount: leadingBlanks + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < leadingBlanks) {
                        return const SizedBox.shrink();
                      }
                      final day = index - leadingBlanks + 1;
                      final date = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month,
                        day,
                      );
                      final isSelected = DateFormatters.isSameDay(
                        date,
                        _selectedDay,
                      );
                      final isToday = DateFormatters.isSameDay(date, today);
                      final planCount = _filteredEventsOn(date).length;
                      final observanceCount = _observancesOn(date).length;

                      final semanticsLabel =
                          '${DateFormatters.formatDate(date, context.localeCode)}'
                          '${isToday ? context.l10n.todaySuffix : ''}'
                          '${planCount > 0 ? ', ${context.l10n.plannedItems(planCount)}' : ''}'
                          '${observanceCount > 0 ? ', ${context.l10n.observanceItems(observanceCount)}' : ''}';

                      return Semantics(
                        label: semanticsLabel,
                        button: true,
                        selected: isSelected,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          onTap: () => setState(() => _selectedDay = date),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            decoration: BoxDecoration(
                              // Today: solid primary fill. Selected: soft
                              // container fill. Both: container fill + ring.
                              color: isToday && !isSelected
                                  ? scheme.primary
                                  : isSelected
                                  ? scheme.primaryContainer
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: isToday && isSelected
                                  ? Border.all(color: scheme.primary, width: 2)
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$day',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: isToday && !isSelected
                                        ? scheme.onPrimary
                                        : null,
                                    fontWeight: isSelected || isToday
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (planCount > 0)
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: scheme.secondary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    if (planCount > 0 && observanceCount > 0)
                                      const SizedBox(width: 3),
                                    if (observanceCount > 0)
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: scheme.tertiary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    if (planCount == 0 && observanceCount == 0)
                                      const SizedBox(height: 6),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Gap(height: AppSpacing.sm),
                // Legend for the dots.
                Row(
                  children: [
                    _Dot(color: scheme.secondary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      context.l10n.legendPlan,
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _Dot(color: scheme.tertiary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      context.l10n.legendObservance,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
                const Gap(),

                // --- Selected day details ---
                SectionHeader(
                  title: DateFormatters.formatDate(
                    _selectedDay,
                    context.localeCode,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: context.l10n.addItemOnDay,
                    onPressed: () => _openForm(context),
                  ),
                ),
                const Gap(height: AppSpacing.sm),
                if (isSameDayAsToday(_selectedDay))
                  Text(
                    context.l10n.todaySection,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (dayEvents.isEmpty && dayObservances.isEmpty)
                  EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: context.l10n.nothingOnDayTitle,
                    message: context.l10n.nothingOnDayMessage,
                    actionLabel: context.l10n.addPlanItem,
                    onAction: () => _openForm(context),
                  )
                else ...[
                  for (var i = 0; i < dayEvents.length; i++) ...[
                    AnimatedListItem(
                      index: i,
                      child: EventCard(
                        event: dayEvents[i],
                        onToggleCompleted: widget.provider.toggleCompleted,
                        onTap: () => _openForm(context, event: dayEvents[i]),
                      ),
                    ),
                    const Gap(height: AppSpacing.sm),
                  ],
                  if (dayObservances.isNotEmpty) ...[
                    const Gap(height: AppSpacing.sm),
                    SectionHeader(title: context.l10n.culturalObservances),
                    const Gap(height: AppSpacing.sm),
                    for (var i = 0; i < dayObservances.length; i++) ...[
                      AnimatedListItem(
                        index: i + dayEvents.length,
                        child: _ObservanceTile(
                          entry: dayObservances[i],
                          date: _selectedDay,
                          bookmarked: widget.bookmarkProvider.isBookmarked(
                            dayObservances[i].id,
                          ),
                          onBookmarkToggle: () => widget.bookmarkProvider
                              .toggle(dayObservances[i].id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GuideDetailScreen(
                                entry: dayObservances[i],
                                calendarProvider: widget.provider,
                                bookmarkProvider: widget.bookmarkProvider,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Gap(height: AppSpacing.sm),
                    ],
                  ],
                ],

                // --- All observances in the visible month ---
                if (monthObservances.isNotEmpty) ...[
                  const Gap(),
                  SectionHeader(
                    title: context.l10n.culturalObservancesInMonth(
                      DateFormatters.monthName(
                        _visibleMonth.month,
                        context.localeCode,
                      ),
                    ),
                  ),
                  const Gap(height: AppSpacing.sm),
                  for (var i = 0; i < monthObservances.length; i++) ...[
                    AnimatedListItem(
                      index: i,
                      child: _ObservanceTile(
                        entry: monthObservances[i].$1,
                        date: monthObservances[i].$2,
                        bookmarked: widget.bookmarkProvider.isBookmarked(
                          monthObservances[i].$1.id,
                        ),
                        onBookmarkToggle: () => widget.bookmarkProvider.toggle(
                          monthObservances[i].$1.id,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GuideDetailScreen(
                              entry: monthObservances[i].$1,
                              calendarProvider: widget.provider,
                              bookmarkProvider: widget.bookmarkProvider,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Gap(height: AppSpacing.sm),
                  ],
                ],
                const Gap(height: AppSpacing.xl),
              ],
            ),
          );
        },
      ),
    );
  }

  bool isSameDayAsToday(DateTime day) =>
      DateFormatters.isSameDay(day, DateFormatters.dateOnly(DateTime.now()));
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Tile for a cultural observance: name, region, date and a short snippet.
/// Tapping opens the full guide entry.
class _ObservanceTile extends StatelessWidget {
  const _ObservanceTile({
    required this.entry,
    required this.date,
    required this.onTap,
    required this.bookmarked,
    required this.onBookmarkToggle,
  });

  final CulturalEntry entry;
  final DateTime date;
  final VoidCallback onTap;
  final bool bookmarked;
  final VoidCallback onBookmarkToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label:
          '${context.l10n.localizeEntryName(entry.id, entry.name)}, ${DateFormatters.formatDate(date, context.localeCode)}, '
          '${context.l10n.localizeRegion(Regions.regionForEntry(entry))}',
      button: true,
      onTap: onTap,
      child: Card(
        color: scheme.tertiaryContainer.withValues(alpha: 0.55),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.card,
          child: Padding(
            padding: AppSpacing.card,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.celebration_outlined,
                  color: scheme.onTertiaryContainer,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.localizeEntryName(entry.id, entry.name),
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        '${DateFormatters.formatDate(date, context.localeCode)} · ${context.l10n.localizeRegion(Regions.regionForEntry(entry))}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.localizeEntryDescription(
                          entry.id,
                          entry.description,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      tooltip: bookmarked
                          ? context.l10n.removeBookmarkEntry(
                              context.l10n.localizeEntryName(
                                entry.id,
                                entry.name,
                              ),
                            )
                          : context.l10n.bookmarkEntry(
                              context.l10n.localizeEntryName(
                                entry.id,
                                entry.name,
                              ),
                            ),
                      icon: Icon(
                        bookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: bookmarked ? scheme.primary : null,
                      ),
                      onPressed: onBookmarkToggle,
                    ),
                    const Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
