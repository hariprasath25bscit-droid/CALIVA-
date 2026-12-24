import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/theme/app_colors.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/widgets/category_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable card for one plan item, with completion toggle.
/// Used identically on Home, Plan and Calendar screens (no duplicated tiles).
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onToggleCompleted,
    this.onTap,
  });

  final CalendarEvent event;
  final ValueChanged<CalendarEvent> onToggleCompleted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverdue =
        !event.completed &&
        DateFormatters.dateOnly(event.date)
            .isBefore(DateFormatters.dateOnly(DateTime.now()));
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      decoration: event.completed ? TextDecoration.lineThrough : null,
      color: event.completed ? theme.colorScheme.onSurfaceVariant : null,
    );

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Padding(
          padding: AppSpacing.card,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: event.completed,
                onChanged: (_) => onToggleCompleted(event),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: titleStyle),
                    if (event.description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        event.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CategoryChip(category: event.category),
                        Text(
                          '${DateFormatters.formatDate(event.date)} · '
                          '${DateFormatters.relativeLabel(event.date)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isOverdue
                                ? AppColors.overdue
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: isOverdue ? FontWeight.w700 : null,
                          ),
                        ),
                        if (event.completed)
                          Text(
                            'Done',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.completed,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
