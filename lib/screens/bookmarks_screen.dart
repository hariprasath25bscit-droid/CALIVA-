import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/screens/guide_detail_screen.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/cultural_entry_card.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Saved tab: the user's bookmarked cultural information.
/// Updates immediately when bookmarks change anywhere in the app, and the
/// list is rebuilt from persisted storage after a restart.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({
    super.key,
    required this.bookmarkProvider,
    required this.calendarProvider,
    required this.onOpenDiscover,
    this.repository,
  });

  final BookmarkProvider bookmarkProvider;
  final CalendarProvider calendarProvider;
  final VoidCallback onOpenDiscover;
  final CulturalRepository? repository;

  static final CulturalRepository _fallback = CulturalRepository();

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? _fallback;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.savedTitle)),
      body: ListenableBuilder(
        listenable: bookmarkProvider,
        builder: (context, _) {
          if (bookmarkProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final saved = repo.bookmarked(bookmarkProvider.ids);
          return ResponsiveCenter(
            child: saved.isEmpty
                ? EmptyState(
                    icon: Icons.bookmark_border,
                    title: context.l10n.noBookmarksTitle,
                    message: context.l10n.noBookmarksMessage,
                    actionLabel: context.l10n.exploreActivitiesButton,
                    onAction: onOpenDiscover,
                  )
                : ListView(
                    padding: AppSpacing.page,
                    children: [
                      SectionHeader(
                        title: context.l10n.yourBookmarks(saved.length),
                      ),
                      const Gap(height: AppSpacing.sm),
                      for (var i = 0; i < saved.length; i++) ...[
                        CulturalEntryCard(
                          entry: saved[i],
                          index: i,
                          bookmarked: true,
                          onBookmarkToggle: () =>
                              bookmarkProvider.toggle(saved[i].id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GuideDetailScreen(
                                entry: saved[i],
                                calendarProvider: calendarProvider,
                                bookmarkProvider: bookmarkProvider,
                              ),
                            ),
                          ),
                        ),
                        const Gap(height: AppSpacing.sm),
                      ],
                    ],
                  ),
          );
        },
      ),
    );
  }
}
