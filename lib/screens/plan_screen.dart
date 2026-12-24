import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/screens/event_form_screen.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/animated_list_item.dart';
import 'package:caliva/widgets/app_dialogs.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/event_card.dart';
import 'package:caliva/widgets/skeleton_loading.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// "My Plan" tab: filterable list of all dated tasks/milestones.
/// Swipe to delete (with undo); tap to edit; checkbox tracks completion.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.provider});

  final CalendarProvider provider;

  static const List<String> _filters = [
    'All',
    'Upcoming',
    EventCategory.task,
    EventCategory.milestone,
    EventCategory.festival,
    EventCategory.community,
    EventCategory.personal,
    'Completed',
  ];

  void _openForm(BuildContext context, {CalendarEvent? event}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventFormScreen(provider: provider, event: event),
      ),
    );
  }

  Future<void> _deleteWithUndo(
    BuildContext context,
    CalendarEvent event,
  ) async {
    await provider.deleteEvent(event.id);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      'Deleted “${event.title}”',
      actionLabel: 'Undo',
      onAction: () => provider.addEvent(event),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Plan')),
      body: ListenableBuilder(
        listenable: provider,
        builder: (context, _) {
          if (provider.isLoading) {
            return const SkeletonCardList();
          }
          final items = provider.filteredEvents;
          return ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: AppSpacing.md),
                      for (final f in _filters) ...[
                        ChoiceChip(
                          label: Text(f),
                          selected: provider.categoryFilter == f,
                          onSelected: (_) => provider.setCategoryFilter(f),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      const SizedBox(width: AppSpacing.md),
                    ],
                  ),
                ),
                const Gap(height: AppSpacing.sm),
                Expanded(
                  child: items.isEmpty
                      ? EmptyState(
                          icon: Icons.list_alt_outlined,
                          title: provider.events.isEmpty
                              ? 'Your plan is empty'
                              : 'Nothing under “${provider.categoryFilter}”',
                          message:
                              'Create a cultural calendar plan with dated '
                              'tasks or milestones, then track completion here.',
                          actionLabel: 'Add plan item',
                          onAction: () => _openForm(context),
                        )
                      : ListView.separated(
                          padding: AppSpacing.page,
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const Gap(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final e = items[index];
                            return Dismissible(
                              key: ValueKey(e.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.md,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .errorContainer,
                                  borderRadius: AppRadius.card,
                                ),
                                child: Icon(
                                  Icons.delete_outline,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onErrorContainer,
                                ),
                              ),
                              confirmDismiss: (_) async {
                                await _deleteWithUndo(context, e);
                                return false; // handled manually for Undo support
                              },
                              child: AnimatedListItem(
                                index: index,
                                child: EventCard(
                                  event: e,
                                  onToggleCompleted: provider.toggleCompleted,
                                  onTap: () => _openForm(context, event: e),
                                ),
                              ),
                            );
                          },
                        ),
                ),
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
