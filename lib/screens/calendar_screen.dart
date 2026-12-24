import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/screens/event_form_screen.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/event_card.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Month calendar: dots mark planned days; tapping a day lists (and allows
/// adding) that day's tasks and milestones.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.provider});

  final CalendarProvider provider;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDay = DateFormatters.dateOnly(now);
  }

  void _moveMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
          final dayEvents = widget.provider.eventsOn(_selectedDay);
          return ListView(
            padding: AppSpacing.page,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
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
                    onPressed: () => _moveMonth(1),
                  ),
                ],
              ),
              const Gap(height: AppSpacing.sm),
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
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
              const Gap(height: AppSpacing.sm),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: leadingBlanks + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < leadingBlanks) return const SizedBox.shrink();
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
                  final hasEvents = widget.provider.eventsOn(date).isNotEmpty;
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => setState(() => _selectedDay = date),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primaryContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: isToday && !isSelected
                            ? Border.all(color: theme.colorScheme.primary)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$day',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected || isToday
                                  ? FontWeight.w700
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (hasEvents)
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary,
                                shape: BoxShape.circle,
                              ),
                            )
                          else
                            const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Gap(),
              SectionHeader(
                title: DateFormatters.formatDate(_selectedDay),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Add item on this day',
                  onPressed: () => _openForm(context),
                ),
              ),
              const Gap(height: AppSpacing.sm),
              if (dayEvents.isEmpty)
                EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'Nothing on this day',
                  message: 'Tap + to plan a task, milestone or festival here.',
                  actionLabel: 'Add plan item',
                  onAction: () => _openForm(context),
                )
              else
                for (final e in dayEvents) ...[
                  EventCard(
                    event: e,
                    onToggleCompleted: widget.provider.toggleCompleted,
                    onTap: () => _openForm(context, event: e),
                  ),
                  const Gap(height: AppSpacing.sm),
                ],
            ],
          );
        },
      ),
    );
  }
}
