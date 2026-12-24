import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/screens/event_form_screen.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/animated_list_item.dart';
import 'package:caliva/widgets/cultural_band.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/event_card.dart';
import 'package:caliva/widgets/skeleton_loading.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Landing tab: today's date, plan summary, and what's coming up next.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.provider,
    required this.onOpenGuide,
    required this.onOpenPlan,
  });

  final CalendarProvider provider;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenPlan;

  void _openForm(BuildContext context, {CalendarEvent? event}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventFormScreen(provider: provider, event: event),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('CALIVA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: 'Cultural guide',
            onPressed: onOpenGuide,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: provider,
        builder: (context, _) {
          if (provider.isLoading) {
            return const SkeletonCardList();
          }
          final upcoming = provider.upcoming.take(5).toList();
          final todays = provider.todays.where((e) => !e.completed).toList();
          return ResponsiveCenter(
            child: ListView(
              padding: AppSpacing.page,
              children: [
                const CulturalBand(height: 56),
                const Gap(),
                Text(
                  DateFormatters.formatDate(now),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(height: AppSpacing.xs),
                Text(
                  'Your cultural calendar',
                  style: theme.textTheme.headlineSmall,
                ),
                const Gap(height: AppSpacing.sm),
                Text(
                  'Discover traditions, plan dated tasks and milestones, '
                  'and track what you have completed.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Gap(),
                // Summary stats
                Row(
                  children: [
                    _StatCard(
                      label: 'Today',
                      value: '${provider.todays.length}',
                      icon: Icons.today_outlined,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _StatCard(
                      label: 'This week',
                      value: '${provider.upcomingThisWeek}',
                      icon: Icons.date_range_outlined,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _StatCard(
                      label: 'Overdue',
                      value: '${provider.overdue.length}',
                      icon: Icons.warning_amber_outlined,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _StatCard(
                      label: 'Done',
                      value: '${provider.completedCount}',
                      icon: Icons.check_circle_outline,
                    ),
                  ],
                ),
                const Gap(),
                // Guide teaser
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: InkWell(
                    onTap: onOpenGuide,
                    borderRadius: AppRadius.card,
                    child: Padding(
                      padding: AppSpacing.card,
                      child: Row(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            color: theme.colorScheme.onPrimaryContainer,
                            size: 32,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cultural calendar guide',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                Text(
                                  'Pongal, Diwali, Eid, Vesak and more — discover, understand, preserve.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(),
                if (todays.isNotEmpty) ...[
                  const SectionHeader(title: 'Today'),
                  const Gap(height: AppSpacing.sm),
                  for (var i = 0; i < todays.length; i++) ...[
                    AnimatedListItem(
                      index: i,
                      child: EventCard(
                        event: todays[i],
                        onToggleCompleted: provider.toggleCompleted,
                        onTap: () => _openForm(context, event: todays[i]),
                      ),
                    ),
                    const Gap(height: AppSpacing.sm),
                  ],
                  const Gap(height: AppSpacing.sm),
                ],
                SectionHeader(
                  title: 'Coming up',
                  trailing: TextButton(
                    onPressed: onOpenPlan,
                    child: const Text('View plan'),
                  ),
                ),
                const Gap(height: AppSpacing.sm),
                if (upcoming.isEmpty)
                  EmptyState(
                    icon: Icons.event_available_outlined,
                    title: 'Nothing planned yet',
                    message:
                        'Add a dated task, milestone or festival to start '
                        'building your cultural calendar plan.',
                    actionLabel: 'Add plan item',
                    onAction: () => _openForm(context),
                  )
                else
                  for (var i = 0; i < upcoming.length; i++) ...[
                    AnimatedListItem(
                      index: i,
                      child: EventCard(
                        event: upcoming[i],
                        onToggleCompleted: provider.toggleCompleted,
                        onTap: () => _openForm(context, event: upcoming[i]),
                      ),
                    ),
                    const Gap(height: AppSpacing.sm),
                  ],
                const Gap(height: AppSpacing.xl),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add plan item'),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.sm,
          ),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const Gap(height: AppSpacing.xs),
              Text(value, style: theme.textTheme.titleLarge),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
