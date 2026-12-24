import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/models/cultural_entry.dart';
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

/// Detail page for one cultural calendar entry, with "Add to my plan".
class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.entry,
    required this.provider,
  });

  final CulturalEntry entry;
  final CalendarProvider provider;

  Future<void> _addToPlan(BuildContext context) async {
    final date = entry.nextOccurrence();
    await provider.addEvent(
      CalendarEvent(
        id: 'guide-${entry.id}-${date.year}',
        title: entry.name,
        description: entry.description,
        date: date,
        category: EventCategory.festival,
        region: Regions.regionForEntry(entry),
        createdAt: DateTime.now(),
      ),
    );
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      'Added “${entry.name}” to My Plan for ${DateFormatters.formatShort(date)} ${date.year}',
      isSuccess: true,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = entry.nextOccurrence();
    return Scaffold(
      appBar: AppBar(title: Text(entry.name)),
      body: ResponsiveCenter(
        child: ListView(
          padding: AppSpacing.page,
          children: [
            const CulturalBand(height: 64),
            const Gap(),
            Text(entry.name, style: theme.textTheme.headlineSmall),
            const Gap(height: AppSpacing.xs),
            Text(
              '${entry.region} · Observed by ${entry.observedBy}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(height: AppSpacing.sm),
            Chip(
              avatar: const Icon(Icons.calendar_month_outlined, size: 16),
              label: Text(
                'Usually in ${DateFormatters.monthName(entry.typicalMonth)}'
                '${entry.typicalDay != null ? ' (around day ${entry.typicalDay})' : ''}'
                ' · next ${DateFormatters.formatDate(next)}',
              ),
            ),
            const Gap(),
            const SectionHeader(title: 'How it is celebrated'),
            const Gap(height: AppSpacing.sm),
            Text(entry.description, style: theme.textTheme.bodyLarge),
            const Gap(),
            const SectionHeader(title: 'Why it matters'),
            const Gap(height: AppSpacing.sm),
            Text(entry.significance, style: theme.textTheme.bodyLarge),
            const Gap(),
            Text(
              'Note: lunar and lunisolar festivals shift by a few weeks each year. '
              'CALIVA stores the usual Gregorian date — adjust it in My Plan if needed.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(height: AppSpacing.xl),
            AppPrimaryButton(
              label: 'Add ${entry.name} to my plan',
              icon: Icons.add_task_outlined,
              onPressed: () => _addToPlan(context),
            ),
          ],
        ),
      ),
    );
  }
}
