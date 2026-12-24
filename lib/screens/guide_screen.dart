import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/screens/guide_detail_screen.dart';
import 'package:caliva/services/cultural_guide_service.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Cultural calendar guide tab: searchable reference entries.
/// Tapping an entry opens its detail page, where it can be added to My Plan.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key, required this.provider});

  final CalendarProvider provider;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = CulturalGuideService.search(_query);

    return Scaffold(
      appBar: AppBar(title: const Text('Cultural Guide')),
      body: Column(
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
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_outlined,
                    title: 'No matches found',
                    message:
                        'Try another name, region or tradition — '
                        'for example “harvest”, “India” or “lights”.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const Gap(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final entry = results[index];
                      final next = entry.nextOccurrence();
                      return Card(
                        child: InkWell(
                          borderRadius: AppRadius.card,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GuideDetailScreen(
                                entry: entry,
                                provider: widget.provider,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: AppSpacing.card,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor:
                                      theme.colorScheme.primaryContainer,
                                  child: Text(
                                    DateFormatters.monthShort(
                                      entry.typicalMonth,
                                    ),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: theme
                                              .colorScheme
                                              .onPrimaryContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.name,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        '${entry.region} · typically ${DateFormatters.monthName(entry.typicalMonth)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const Gap(height: AppSpacing.xs),
                                      Text(
                                        entry.description,
                                        style: theme.textTheme.bodySmall,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const Gap(height: AppSpacing.xs),
                                      Text(
                                        'Next: ${DateFormatters.formatDate(next)}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
