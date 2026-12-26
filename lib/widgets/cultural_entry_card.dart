import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/widgets/animated_list_item.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable card for a cultural repository entry, used in Guide and Saved.
/// Shows month badge (or year-round icon), category/region meta, next date
/// for dated observances, and an immediate bookmark toggle.
class CulturalEntryCard extends StatelessWidget {
  const CulturalEntryCard({
    super.key,
    required this.entry,
    required this.index,
    required this.bookmarked,
    required this.onBookmarkToggle,
    required this.onTap,
  });

  final CulturalEntry entry;
  final int index;
  final bool bookmarked;
  final VoidCallback onBookmarkToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final month = entry.typicalMonth;
    final l10n = context.l10n;
    final name = l10n.localizeEntryName(entry.id, entry.name);
    final region = l10n.localizeEntryRegion(entry.id, entry.region);

    return AnimatedListItem(
      index: index,
      child: Card(
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: onTap,
          child: Padding(
            padding: AppSpacing.card,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: scheme.primaryContainer,
                  child: ExcludeSemantics(
                    child: month == null
                        ? Icon(
                            Icons.all_inclusive,
                            size: 20,
                            color: scheme.onPrimaryContainer,
                          )
                        : Text(
                            DateFormatters.monthShort(
                              month,
                              context.localeCode,
                            ),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        month == null
                            ? '$region · ${l10n.yearRoundPractice}'
                            : '$region · ${l10n.typicallyInMonth(DateFormatters.monthName(month, context.localeCode))}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(height: AppSpacing.xs),
                      Text(
                        context.l10n.localizeEntryDescription(
                          entry.id,
                          entry.description,
                        ),
                        style: theme.textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(height: AppSpacing.xs),
                      Text(
                        '${context.l10n.localizeCulturalCategory(entry.category)} · ${context.l10n.localizeRegion(Regions.regionForEntry(entry))}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (month != null) ...[
                        const Gap(height: AppSpacing.xs),
                        Text(
                          context.l10n.nextDateLabel(
                            DateFormatters.formatDate(
                              entry.nextOccurrence(),
                              context.localeCode,
                            ),
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      tooltip: bookmarked
                          ? l10n.removeBookmarkEntry(name)
                          : l10n.bookmarkEntry(name),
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
