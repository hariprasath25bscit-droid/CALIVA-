import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/screens/guide_detail_screen.dart';
import 'package:caliva/services/cultural_guide_service.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/animated_list_item.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Cultural calendar guide tab: searchable reference entries.
/// Tapping an entry opens its detail page, where it can be added to My Plan.
/// Layout adapts: single column on phones, 2–3 column grid on larger screens.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key, required this.provider});

  final CalendarProvider provider;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  String _query = '';
  String _regionFilter = Regions.all;

  Widget _entryCard(BuildContext context, CulturalEntry entry, int index) {
    final theme = Theme.of(context);
    final next = entry.nextOccurrence();
    return AnimatedListItem(
      index: index,
      child: Card(
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  GuideDetailScreen(entry: entry, provider: widget.provider),
            ),
          ),
          child: Padding(
            padding: AppSpacing.card,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    DateFormatters.monthShort(entry.typicalMonth),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${entry.region} · typically ${DateFormatters.monthName(entry.typicalMonth)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(height: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          entry.description,
                          style: theme.textTheme.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(height: AppSpacing.xs),
                      Text(
                        'Next: ${DateFormatters.formatDate(next)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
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

  @override
  Widget build(BuildContext context) {
    final results = CulturalGuideService.search(_query)
        .where((e) => Regions.matches(_regionFilter, Regions.regionForEntry(e)))
        .toList();
    final columns = context.cardColumns;
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.md,
      0,
      AppSpacing.md,
      AppSpacing.md,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Cultural Guide')),
      body: ResponsiveCenter(
        child: Column(
          children: [
            Padding(
              padding: AppSpacing.page,
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search festivals, regions, traditions...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.sm,
              ),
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
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_outlined,
                      title: 'No matches found',
                      message:
                          'Try another name, region or tradition — '
                          'for example “harvest”, “India” or “lights”.',
                    )
                  : columns == 1
                  ? ListView.separated(
                      padding: padding,
                      itemCount: results.length,
                      separatorBuilder: (_, _) =>
                          const Gap(height: AppSpacing.sm),
                      itemBuilder: (context, index) =>
                          _entryCard(context, results[index], index),
                    )
                  : GridView.builder(
                      padding: padding,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: AppSpacing.sm,
                        crossAxisSpacing: AppSpacing.sm,
                        childAspectRatio: columns == 2 ? 1.7 : 1.4,
                      ),
                      itemCount: results.length,
                      itemBuilder: (context, index) =>
                          _entryCard(context, results[index], index),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
