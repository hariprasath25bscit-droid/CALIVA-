import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/screens/calendar_screen.dart';
import 'package:caliva/screens/event_form_screen.dart';
import 'package:caliva/theme/app_colors.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/animated_list_item.dart';
import 'package:caliva/widgets/app_dialogs.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/event_card.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:caliva/widgets/skeleton_loading.dart';
import 'package:material_ui/material_ui.dart';

/// "My Plan" tab: the user's cultural activity plans — dated tasks and
/// milestones with title, description and date. Create via the FAB or empty
/// state, tap to edit, swipe (or form) to delete with undo, tick the
/// checkbox to complete. Filter by Pending / Completed / Upcoming / category
/// and switch between list and calendar views. All data persists locally
/// (SharedPreferences via CalendarRepository).
class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.provider,
    required this.bookmarkProvider,
    this.culturalRepository,
  });

  final CalendarProvider provider;
  final BookmarkProvider bookmarkProvider;
  final CulturalRepository? culturalRepository;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  bool _calendarView = false;

  CalendarProvider get provider => widget.provider;

  static const List<String> _filters = [
    'All',
    'Upcoming',
    'Pending',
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
      context.l10n.deletedMessage(
        context.l10n.localizePlanTitle(event.id, event.title),
      ),
      actionLabel: context.l10n.undo,
      onAction: () => provider.addEvent(event),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myPlanTitle)),
      body: ListenableBuilder(
        listenable: provider,
        builder: (context, _) {
          if (provider.isLoading) {
            return const SkeletonCardList();
          }
          return ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary + view toggle.
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.planSummary(
                                provider.pendingCount,
                                provider.completedCount,
                              ) +
                              (provider.overdue.isNotEmpty
                                  ? context.l10n.planOverdueSuffix(
                                      provider.overdue.length,
                                    )
                                  : ''),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: provider.overdue.isNotEmpty
                                    ? AppColors.overdue
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: false,
                            icon: const Icon(Icons.list_outlined),
                            label: Text(context.l10n.listTab),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: const Icon(Icons.calendar_month_outlined),
                            label: Text(context.l10n.calendarTab),
                          ),
                        ],
                        selected: {_calendarView},
                        onSelectionChanged: (selection) =>
                            setState(() => _calendarView = selection.first),
                      ),
                    ],
                  ),
                ),
                const Gap(height: AppSpacing.sm),
                if (_calendarView)
                  Expanded(
                    child: CalendarScreen(
                      provider: provider,
                      bookmarkProvider: widget.bookmarkProvider,
                      embedded: true,
                      culturalRepository: widget.culturalRepository,
                    ),
                  )
                else ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        for (final f in _filters) ...[
                          ChoiceChip(
                            label: Text(context.l10n.localizeFilter(f)),
                            selected: provider.categoryFilter == f,
                            onSelected: (_) => provider.setCategoryFilter(f),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                  const Gap(height: AppSpacing.sm),
                  Expanded(child: _filteredList(context)),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: _calendarView
          ? null
          : FloatingActionButton.extended(
              heroTag: 'plan-add-item',
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: Text(context.l10n.addPlanItem),
            ),
    );
  }

  Widget _filteredList(BuildContext context) {
    final items = provider.filteredEvents;
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.list_alt_outlined,
        title: provider.events.isEmpty
            ? context.l10n.planEmptyTitle
            : context.l10n.planNothingUnder(
                context.l10n.localizeFilter(provider.categoryFilter),
              ),
        message: context.l10n.planEmptyMessage,
        actionLabel: context.l10n.addPlanItem,
        onAction: () => _openForm(context),
      );
    }
    return ListView.separated(
      padding: AppSpacing.page,
      itemCount: items.length,
      separatorBuilder: (_, _) => const Gap(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final e = items[index];
        return Dismissible(
          key: ValueKey(e.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: AppSpacing.md),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: AppRadius.card,
            ),
            child: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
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
    );
  }
}
