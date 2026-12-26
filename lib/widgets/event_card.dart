import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/theme/app_colors.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/widgets/category_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable card for one plan item, with completion toggle.
/// Used identically on Home, Plan and Calendar screens (no duplicated tiles).
///
/// Layout: [date badge] [title / notes / meta] [complete checkbox]
/// Fully labelled for screen readers; checkbox is a real 48dp+ target.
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
    final scheme = theme.colorScheme;
    final today = DateFormatters.dateOnly(DateTime.now());
    final eventDay = DateFormatters.dateOnly(event.date);
    final isOverdue = !event.completed && eventDay.isBefore(today);
    final isToday = DateFormatters.isSameDay(eventDay, today);

    final accent = event.completed
        ? AppColors.completed
        : AppColors.forCategory(context, event.category);

    final title = context.l10n.localizePlanTitle(event.id, event.title);
    final description = context.l10n.localizePlanDescription(
      event.id,
      event.description,
    );

    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      fontSize: 15,
      decoration: event.completed ? TextDecoration.lineThrough : null,
      color: event.completed ? scheme.onSurfaceVariant : null,
    );

    final semanticsLabel =
        '$title, '
        '${DateFormatters.formatDate(event.date, context.localeCode)}, ${context.l10n.localizeCategory(event.category)}, '
        '${event.completed ? context.l10n.doneLabel : DateFormatters.relativeLabel(event.date, locale: context.localeCode)}';

    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      onTap: onTap,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.card,
          child: Padding(
            padding: AppSpacing.card,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date badge (decorative text duplicates the semantics label).
                ExcludeSemantics(
                  child: Container(
                    width: 52,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                      horizontal: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(
                        alpha: isToday || event.completed ? 0.18 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: isToday && !event.completed
                          ? Border.all(color: accent)
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${event.date.day}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormatters.monthShort(
                            event.date.month,
                            context.localeCode,
                          ).toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: titleStyle),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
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
                          if (event.region != 'General')
                            Text(
                              context.l10n.localizeRegion(event.region),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          Text(
                            '${DateFormatters.weekdayShort(event.date, context.localeCode)} · ${DateFormatters.relativeLabel(event.date, locale: context.localeCode)}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isOverdue
                                  ? AppColors.overdue
                                  : scheme.onSurfaceVariant,
                              fontWeight: isOverdue
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          if (event.completed)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 14,
                                  color: AppColors.completed,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  context.l10n.doneLabel,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.completed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Completion toggle: labelled, >=48dp target via padding.
                Semantics(
                  label: event.completed
                      ? context.l10n.markNotDone(title)
                      : context.l10n.markDone(title),
                  child: Checkbox(
                    value: event.completed,
                    onChanged: (_) => onToggleCompleted(event),
                    visualDensity: VisualDensity.standard,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
