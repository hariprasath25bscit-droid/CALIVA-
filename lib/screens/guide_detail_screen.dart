import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/models/cultural_source.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/app_button.dart';
import 'package:caliva/widgets/app_dialogs.dart';
import 'package:caliva/widgets/cultural_band.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Detail page for one cultural repository entry.
/// Shows verified facts with their sources; sections whose information has
/// not been verified yet are explicitly labelled as unavailable.
class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.entry,
    required this.calendarProvider,
    required this.bookmarkProvider,
  });

  final CulturalEntry entry;
  final CalendarProvider calendarProvider;
  final BookmarkProvider bookmarkProvider;

  Future<void> _addToPlan(BuildContext context) async {
    final date = entry.nextOccurrence();
    final eventId = 'guide-${entry.id}-${date.year}';
    // Guard against adding the same observance twice: duplicate ids would
    // create two cards that later update/delete together.
    if (calendarProvider.events.any((e) => e.id == eventId)) {
      if (!context.mounted) return;
      showAppSnackBar(context, context.l10n.alreadyInPlan);
      return;
    }
    await calendarProvider.addEvent(
      CalendarEvent(
        id: eventId,
        title: context.l10n.localizeEntryName(entry.id, entry.name),
        description: context.l10n.localizeEntryDescription(
          entry.id,
          entry.description,
        ),
        date: date,
        category: EventCategory.festival,
        region: Regions.regionForEntry(entry),
        createdAt: DateTime.now(),
      ),
    );
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      context.l10n.addedNamedToPlan(
        context.l10n.localizeEntryName(entry.id, entry.name),
        '${DateFormatters.formatShort(date, context.localeCode)} ${date.year}',
      ),
      isSuccess: true,
    );
    Navigator.of(context).pop();
  }

  Future<void> _toggleBookmark() async {
    // The provider notifies listeners immediately, so every bookmark icon
    // and the Saved tab update in the same frame; it then persists to storage.
    await bookmarkProvider.toggle(entry.id);
  }

  Future<void> _openSource(BuildContext context, CulturalSource source) async {
    final uri = Uri.tryParse(source.url);
    var opened = false;
    if (uri != null) {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    if (!context.mounted) return;
    if (!opened) {
      showAppSnackBar(context, context.l10n.couldNotOpenSource);
    }
  }

  Widget _unavailableCard(BuildContext context, String what) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
      child: Padding(
        padding: AppSpacing.card,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                what,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final next = entry.nextOccurrence();
    final month = entry.typicalMonth;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.localizeEntryName(entry.id, entry.name)),
        actions: [
          ListenableBuilder(
            listenable: bookmarkProvider,
            builder: (context, _) {
              final bookmarked = bookmarkProvider.isBookmarked(entry.id);
              return IconButton(
                tooltip: bookmarked
                    ? context.l10n.removeBookmarkEntry(
                        context.l10n.localizeEntryName(entry.id, entry.name),
                      )
                    : context.l10n.bookmarkEntry(
                        context.l10n.localizeEntryName(entry.id, entry.name),
                      ),
                icon: Icon(
                  bookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: bookmarked ? scheme.primary : null,
                ),
                onPressed: _toggleBookmark,
              );
            },
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: ListView(
          padding: AppSpacing.page,
          children: [
            const CulturalBand(height: 64),
            const Gap(),
            Text(
              context.l10n.localizeEntryName(entry.id, entry.name),
              style: theme.textTheme.headlineSmall,
            ),
            const Gap(height: AppSpacing.xs),
            Text(
              '${context.l10n.localizeEntryRegion(entry.id, entry.region)} · ${context.l10n.observedByPrefix} ${context.l10n.localizeEntryObservedBy(entry.id, entry.observedBy)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Gap(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                Chip(
                  avatar: const Icon(Icons.category_outlined, size: 16),
                  label: Text(
                    context.l10n.localizeCulturalCategory(entry.category),
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.public_outlined, size: 16),
                  label: Text(
                    context.l10n.localizeRegion(Regions.regionForEntry(entry)),
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.calendar_month_outlined, size: 16),
                  label: Text(
                    month == null
                        ? context.l10n.yearRoundNoFixedDate
                        : '${context.l10n.typicallyInMonth(DateFormatters.monthName(month, context.localeCode))}'
                              '${entry.typicalDay != null ? ' ${context.l10n.aroundDay(entry.typicalDay!)}' : ''}'
                              ' · ${context.l10n.nextDateLabel(DateFormatters.formatDate(next, context.localeCode))}',
                  ),
                ),
              ],
            ),
            const Gap(),
            SectionHeader(title: context.l10n.howCelebrated),
            const Gap(height: AppSpacing.sm),
            Text(
              context.l10n.localizeEntryDescription(
                entry.id,
                entry.description,
              ),
              style: theme.textTheme.bodyLarge,
            ),
            const Gap(),
            SectionHeader(title: context.l10n.whyItMatters),
            const Gap(height: AppSpacing.sm),
            Text(
              context.l10n.localizeEntrySignificance(
                entry.id,
                entry.significance,
              ),
              style: theme.textTheme.bodyLarge,
            ),
            const Gap(),
            SectionHeader(title: context.l10n.historicalBackgroundLabel),
            const Gap(height: AppSpacing.sm),
            if (entry.hasHistoricalBackground)
              Text(
                context.l10n.localizeEntryHistorical(
                  entry.id,
                  entry.historicalBackground,
                )!,
                style: theme.textTheme.bodyLarge,
              )
            else
              _unavailableCard(
                context,
                context.l10n.historicalUnavailable(
                  context.l10n.localizeEntryName(entry.id, entry.name),
                ),
              ),
            const Gap(),
            SectionHeader(title: context.l10n.sourcesLabel),
            const Gap(height: AppSpacing.sm),
            if (entry.sources.isEmpty)
              _unavailableCard(
                context,
                context.l10n.sourceUnavailable(
                  context.l10n.localizeEntryName(entry.id, entry.name),
                ),
              )
            else
              for (final source in entry.sources) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(source.title),
                    subtitle: Text('${source.publisher}\n${source.url}'),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _openSource(context, source),
                  ),
                ),
                const Gap(height: AppSpacing.sm),
              ],
            const Gap(),
            Text(
              context.l10n.lunarNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Gap(height: AppSpacing.xl),
            ListenableBuilder(
              listenable: bookmarkProvider,
              builder: (context, _) {
                final bookmarked = bookmarkProvider.isBookmarked(entry.id);
                return AppSecondaryButton(
                  label: bookmarked
                      ? context.l10n.bookmarkedTapRemove
                      : context.l10n.bookmarkThisInfo,
                  icon: bookmarked ? Icons.bookmark : Icons.bookmark_border,
                  onPressed: _toggleBookmark,
                );
              },
            ),
            const Gap(height: AppSpacing.sm),
            AppPrimaryButton(
              label: context.l10n.addNamedToPlan(
                context.l10n.localizeEntryName(entry.id, entry.name),
              ),
              icon: Icons.add_task_outlined,
              onPressed: () => _addToPlan(context),
            ),
            const Gap(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
