import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/screens/guide_detail_screen.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/cultural_entry_card.dart';
import 'package:caliva/widgets/empty_state.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Discovery tab: explore cultural activities in the repository.
///
/// Search + category browsing + regional filtering over verified content,
/// plus recommendations derived ONLY from real app data:
/// - items related to what the user has bookmarked,
/// - items related to regions/categories in the user's own plan,
/// - dated observances actually coming up in the next 45 days.
/// When no data qualifies, a section is hidden — never fabricated.
class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({
    super.key,
    required this.calendarProvider,
    required this.bookmarkProvider,
    this.repository,
  });

  final CalendarProvider calendarProvider;
  final BookmarkProvider bookmarkProvider;
  final CulturalRepository? repository;

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  String _query = '';
  String _category = 'All';
  String _regionFilter = Regions.all;

  late final CulturalRepository _repo =
      widget.repository ?? CulturalRepository();

  void _openDetail(BuildContext context, CulturalEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuideDetailScreen(
          entry: entry,
          bookmarkProvider: widget.bookmarkProvider,
          calendarProvider: widget.calendarProvider,
        ),
      ),
    );
  }

  /// Recommendations with their (truthful) reason, de-duplicated by entry.
  List<(CulturalEntry, String)> _recommendations(BuildContext context) {
    final repo = _repo;
    final bookmarked = widget.bookmarkProvider.ids;
    final seen = <String>{};
    final result = <(CulturalEntry, String)>[];

    void add(CulturalEntry entry, String reason) {
      if (bookmarked.contains(entry.id) || !seen.add(entry.id)) return;
      result.add((entry, reason));
    }

    // 1) Because you bookmarked X -> same category or same region.
    final saved = repo.bookmarked(bookmarked);
    if (saved.isNotEmpty) {
      final anchor = saved.first;
      final related =
          repo.all.where((e) {
            if (bookmarked.contains(e.id)) return false;
            return e.category == anchor.category ||
                Regions.regionForEntry(e) == Regions.regionForEntry(anchor);
          }).toList()..sort((a, b) {
            int score(CulturalEntry e) =>
                (e.category == anchor.category ? 0 : 1) +
                (Regions.regionForEntry(e) == Regions.regionForEntry(anchor)
                    ? 0
                    : 2);
            final byScore = score(a).compareTo(score(b));
            return byScore != 0
                ? byScore
                : a.nextOccurrence().compareTo(b.nextOccurrence());
          });
      final anchorName = context.l10n.localizeEntryName(anchor.id, anchor.name);
      for (final e in related.take(5)) {
        add(e, context.l10n.becauseSaved(anchorName));
      }
    }

    // 2) Related to regions in your plan.
    final planRegions = widget.calendarProvider.events
        .map((e) => e.region)
        .where((r) => r != Regions.general && r != Regions.all)
        .toSet();
    if (planRegions.isNotEmpty) {
      final related =
          repo.all
              .where((e) => planRegions.contains(Regions.regionForEntry(e)))
              .toList()
            ..sort((a, b) => a.nextOccurrence().compareTo(b.nextOccurrence()));
      for (final e in related.take(5)) {
        add(e, context.l10n.relatedToPlan);
      }
    }

    // 3) Actually coming up in the next 45 days (device date).
    final today = DateFormatters.dateOnly(DateTime.now());
    final horizon = today.add(const Duration(days: 45));
    final upcoming =
        repo.all
            .where((e) => e.typicalMonth != null)
            .map((e) => (e, e.nextOccurrence(from: today)))
            .where((pair) => !pair.$2.isAfter(horizon))
            .toList()
          ..sort((a, b) => a.$2.compareTo(b.$2));
    for (final (entry, date) in upcoming.take(5)) {
      add(
        entry,
        context.l10n.comingUpOn(
          DateFormatters.formatShort(date, context.localeCode),
        ),
      );
    }

    return result;
  }

  Widget _recommendationTile(
    BuildContext context,
    CulturalEntry entry,
    String reason,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bookmarked = widget.bookmarkProvider.isBookmarked(entry.id);
    final name = context.l10n.localizeEntryName(entry.id, entry.name);
    return Card(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () => _openDetail(context, entry),
        child: Container(
          width: 230,
          padding: AppSpacing.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: const Icon(Icons.auto_awesome_outlined, size: 14),
                      label: Text(
                        context.l10n.localizeCulturalCategory(entry.category),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  IconButton(
                    tooltip: bookmarked
                        ? context.l10n.removeBookmarkEntry(name)
                        : context.l10n.bookmarkEntry(name),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      bookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: bookmarked ? scheme.primary : null,
                    ),
                    onPressed: () => widget.bookmarkProvider.toggle(entry.id),
                  ),
                ],
              ),
              Text(
                name,
                style: theme.textTheme.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Gap(height: AppSpacing.xs),
              Text(
                '${context.l10n.localizeRegion(Regions.regionForEntry(entry))} · ${context.l10n.localizeEntryRegion(entry.id, entry.region)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Text(
                reason,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when bookmarks or the plan change (recommendations are data-driven).
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.bookmarkProvider,
        widget.calendarProvider,
      ]),
      builder: (context, _) => _build(context, Theme.of(context)),
    );
  }

  /// Catalog results for the active filters. Search matches the stored
  /// (English) fields plus the localized Tamil display text, so Tamil users
  /// can search with Tamil festival names and descriptions.
  List<CulturalEntry> _results(BuildContext context) {
    final base = _repo.query(
      search: _query,
      category: _category,
      region: _regionFilter,
    );
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return base;
    final found = base.map((e) => e.id).toSet();
    final l10n = context.l10n;
    final extra = _repo.query(category: _category, region: _regionFilter).where(
      (e) {
        if (found.contains(e.id)) return false;
        final haystack = [
          l10n.localizeEntryName(e.id, e.name),
          l10n.localizeEntryDescription(e.id, e.description),
          l10n.localizeEntrySignificance(e.id, e.significance),
          l10n.localizeEntryObservedBy(e.id, e.observedBy),
          l10n.localizeEntryRegion(e.id, e.region),
          l10n.localizeEntryHistorical(e.id, e.historicalBackground) ?? '',
          l10n.localizeCulturalCategory(e.category),
          l10n.localizeRegion(Regions.regionForEntry(e)),
        ].join(' ').toLowerCase();
        return haystack.contains(q);
      },
    ).toList();
    return [...base, ...extra];
  }

  Widget _build(BuildContext context, ThemeData theme) {
    final results = _results(context);
    // Recommendations show only on the unfiltered home of Discover;
    // any active search/filter switches to pure results.
    final isFiltering =
        _query.trim().isNotEmpty ||
        _category != 'All' ||
        _regionFilter != Regions.all;
    final recommendations = isFiltering
        ? <(CulturalEntry, String)>[]
        : _recommendations(context);
    final columns = context.cardColumns;
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.md,
      0,
      AppSpacing.md,
      AppSpacing.md,
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.discoverTitle)),
      body: ResponsiveCenter(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            // Category browsing.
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
                  for (final c in ['All', ...CulturalCategory.all]) ...[
                    ChoiceChip(
                      label: Text(
                        c == 'All'
                            ? context.l10n.allCategories
                            : context.l10n.localizeCulturalCategory(c),
                      ),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),
            // Regional filtering.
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
                      label: Text(context.l10n.localizeRegion(r)),
                      selected: _regionFilter == r,
                      onSelected: (_) => setState(() => _regionFilter = r),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: padding,
                children: [
                  if (recommendations.isNotEmpty) ...[
                    SectionHeader(title: context.l10n.recommendedForYou),
                    const Gap(height: AppSpacing.sm),
                    SizedBox(
                      height: 176,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recommendations.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (context, i) => _recommendationTile(
                          context,
                          recommendations[i].$1,
                          recommendations[i].$2,
                        ),
                      ),
                    ),
                    const Gap(),
                  ],
                  SectionHeader(
                    title: results.isEmpty
                        ? context.l10n.exploreActivities
                        : context.l10n.exploreActivitiesCount(results.length),
                  ),
                  const Gap(height: AppSpacing.sm),
                  if (results.isEmpty)
                    EmptyState(
                      icon: Icons.search_off_outlined,
                      title: context.l10n.noMatchesTitle,
                      message: context.l10n.noMatchesMessage,
                    )
                  else if (columns == 1)
                    for (var i = 0; i < results.length; i++) ...[
                      CulturalEntryCard(
                        entry: results[i],
                        index: i,
                        bookmarked: widget.bookmarkProvider.isBookmarked(
                          results[i].id,
                        ),
                        onBookmarkToggle: () =>
                            widget.bookmarkProvider.toggle(results[i].id),
                        onTap: () => _openDetail(context, results[i]),
                      ),
                      const Gap(height: AppSpacing.sm),
                    ]
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: AppSpacing.sm,
                        crossAxisSpacing: AppSpacing.sm,
                        childAspectRatio: columns == 2 ? 1.35 : 1.15,
                      ),
                      itemCount: results.length,
                      itemBuilder: (context, i) => CulturalEntryCard(
                        entry: results[i],
                        index: i,
                        bookmarked: widget.bookmarkProvider.isBookmarked(
                          results[i].id,
                        ),
                        onBookmarkToggle: () =>
                            widget.bookmarkProvider.toggle(results[i].id),
                        onTap: () => _openDetail(context, results[i]),
                      ),
                    ),
                  const Gap(height: AppSpacing.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
