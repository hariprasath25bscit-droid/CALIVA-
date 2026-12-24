import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/providers/calendar_provider.dart';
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
  const CalendarScreen({super.key, required this.provider});

  final CalendarProvider provider;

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
      _visibleMonth = DateFormatters.addMonths(_visibleMonth, delta);
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month);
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

  /// Cultural observances falling on [day] under the regional filter.
  List<CulturalEntry> _observancesOn(DateTime day) => CulturalGuideService
      .entries
      .where((e) => Regions.matches(_regionFilter, Regions.regionForEntry(e)))
      .where((e) {
        final occ = _occurrenceInMonth(e, day);
        return occ != null && DateFormatters.isSameDay(occ, day);
      })
      .toList();

  /// All cultural observances in the visible month (filtered by region).
  List<(CulturalEntry, DateTime)> _monthObservances() => [
    for (final e in CulturalGuideService.entries)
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
      appBar: AppBar(title: const Text('Calendar')),
      body: ListenableBuilder(
        listenable: widget.provider,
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
                      tooltip: 'Previous month',
                      onPressed: () => _moveMonth(-1),
                    ),
                    Expanded(
                      child: Text(
                        '${DateFormatters.monthName(_visibleMonth.month)} ${_visibleMonth.year}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      tooltip: 'Next month',
                      onPressed: () => _moveMonth(1),
                    ),
                    TextButton(onPressed: _goToday, child: const Text('Today')),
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
                          label: Text(r),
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
                    for (final d in const [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun',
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
                          '${DateFormatters.formatDate(date)}'
                          '${isToday ? ', today' : ''}'
                          '${planCount > 0 ? ', $planCount planned item${planCount == 1 ? '' : 's'}' : ''}'
                          '${observanceCount > 0 ? ', $observanceCount cultural observance${observanceCount == 1 ? '' : 's'}' : ''}';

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
                    Text('Your plan', style: theme.textTheme.labelSmall),
                    const SizedBox(width: AppSpacing.md),
                    _Dot(color: scheme.tertiary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Cultural observance',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
                const Gap(),

                // --- Selected day details ---
                SectionHeader(
                  title: DateFormatters.formatDate(_selectedDay),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Add item on this day',
                    onPressed: () => _openForm(context),
                  ),
                ),
                const Gap(height: AppSpacing.sm),
                if (isSameDayAsToday(_selectedDay))
                  Text(
                    'Today',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (dayEvents.isEmpty && dayObservances.isEmpty)
                  EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: 'Nothing on this day',
                    message:
                        'Tap + to plan a task, milestone or festival here.',
                    actionLabel: 'Add plan item',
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
                    const SectionHeader(title: 'Cultural observances'),
                    const Gap(height: AppSpacing.sm),
                    for (var i = 0; i < dayObservances.length; i++) ...[
                      AnimatedListItem(
                        index: i + dayEvents.length,
                        child: _ObservanceTile(
                          entry: dayObservances[i],
                          date: _selectedDay,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GuideDetailScreen(
                                entry: dayObservances[i],
                                provider: widget.provider,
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
                    title:
                        'Cultural observances in ${DateFormatters.monthName(_visibleMonth.month)}',
                  ),
                  const Gap(height: AppSpacing.sm),
                  for (var i = 0; i < monthObservances.length; i++) ...[
                    AnimatedListItem(
                      index: i,
                      child: _ObservanceTile(
                        entry: monthObservances[i].$1,
                        date: monthObservances[i].$2,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GuideDetailScreen(
                              entry: monthObservances[i].$1,
                              provider: widget.provider,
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
  });

  final CulturalEntry entry;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label:
          '${entry.name}, ${DateFormatters.formatDate(date)}, '
          '${Regions.regionForEntry(entry)}',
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
                      Text(entry.name, style: theme.textTheme.titleSmall),
                      Text(
                        '${DateFormatters.formatDate(date)} · ${Regions.regionForEntry(entry)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
