import 'package:caliva/content/cultural_content_validator.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/screens/cultural_entry_form_screen.dart';
import 'package:caliva/screens/guide_detail_screen.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/app_dialogs.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Content management: audit + CRUD over the cultural catalog.
///
/// - Lists every repository entity grouped by publication status
///   (verified = validated + sourced; incomplete = issues shown).
/// - Add / edit via [CulturalEntryFormScreen] (catalog-validated; duplicate
///   ids/names rejected), delete with confirmation. Changes apply to the
///   shared catalog instance immediately (Discover/Saved/Calendar refresh
///   because they read the same repository).
/// - Export catalog JSON for future expansion/backups.
class ContentManagementScreen extends StatefulWidget {
  const ContentManagementScreen({
    super.key,
    required this.calendarProvider,
    required this.bookmarkProvider,
    this.repository,
  });

  final CalendarProvider calendarProvider;
  final BookmarkProvider bookmarkProvider;
  final CulturalRepository? repository;

  @override
  State<ContentManagementScreen> createState() =>
      _ContentManagementScreenState();
}

class _ContentManagementScreenState extends State<ContentManagementScreen> {
  late final CulturalRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? CulturalRepository();
  }

  CulturalRepository get repo => _repo;

  Future<void> _openDetail(CulturalEntry entry) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuideDetailScreen(
          entry: entry,
          calendarProvider: widget.calendarProvider,
          bookmarkProvider: widget.bookmarkProvider,
        ),
      ),
    );
  }

  Future<void> _openForm({CulturalEntry? entry}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            CulturalEntryFormScreen(catalog: repo.catalog, entry: entry),
      ),
    );
    if (saved == true && mounted) setState(() {});
  }

  Future<void> _delete(CulturalEntry entry) async {
    final confirm = await showAppConfirmDialog(
      context,
      title: context.l10n.removeEntryTitle,
      message: context.l10n.removeEntryMessage(
        context.l10n.localizeEntryName(entry.id, entry.name),
      ),
      confirmLabel: context.l10n.removeEntryAction,
      destructive: true,
    );
    if (!confirm || !mounted) return;
    final removed = repo.catalog.remove(entry.id);
    // A removed entry can no longer be opened, so drop its bookmark too —
    // otherwise the Saved badge would keep counting a missing entry.
    if (removed && widget.bookmarkProvider.isBookmarked(entry.id)) {
      await widget.bookmarkProvider.toggle(entry.id);
    }
    if (!mounted) return;
    if (removed) {
      setState(() {});
      showAppSnackBar(
        context,
        context.l10n.removedEntryMessage(
          context.l10n.localizeEntryName(entry.id, entry.name),
        ),
        isSuccess: true,
      );
    }
  }

  Widget _tile(CulturalEntry entry) {
    final theme = Theme.of(context);
    final issues = CulturalContentValidator.validateEntry(entry);
    final isVerified = issues.isEmpty;
    final name = context.l10n.localizeEntryName(entry.id, entry.name);
    return Card(
      child: ListTile(
        leading: Icon(
          isVerified ? Icons.verified_outlined : Icons.error_outline,
          color: isVerified
              ? theme.colorScheme.primary
              : theme.colorScheme.error,
        ),
        title: Text(name),
        subtitle: Text(
          '${context.l10n.localizeCulturalCategory(entry.category)} · ${context.l10n.localizeRegion(Regions.regionForEntry(entry))} · '
          '${context.l10n.sourceCount(entry.sources.length)}'
          '${isVerified ? '' : '\n${issues.map(context.l10n.localizeIssue).join(' · ')}'}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(
                isVerified
                    ? context.l10n.verifiedLabel
                    : context.l10n.incompleteLabel,
              ),
              avatar: Icon(
                isVerified ? Icons.check : Icons.warning_amber_outlined,
                size: 14,
              ),
            ),
            IconButton(
              tooltip: context.l10n.editEntryTooltip(name),
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _openForm(entry: entry),
            ),
            IconButton(
              tooltip: context.l10n.removeEntryTooltip(name),
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(entry),
            ),
          ],
        ),
        onTap: () => _openDetail(entry),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = repo.catalog;
    final theme = Theme.of(context);
    final entries = repo.all;
    final verified = entries
        .where((e) => CulturalContentValidator.isVerified(e))
        .toList();
    final incomplete = entries
        .where((e) => !CulturalContentValidator.isVerified(e))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.manageContentTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.exportCatalogTooltip,
            icon: const Icon(Icons.content_copy_outlined),
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: catalog.exportJson()),
              );
              if (!mounted) return;
              showAppSnackBar(
                this.context,
                this.context.l10n.catalogCopied(
                  catalog.version,
                  catalog.length,
                ),
                isSuccess: true,
              );
            },
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: ListView(
          padding: AppSpacing.page,
          children: [
            Text(
              context.l10n.catalogSummary(
                catalog.version,
                catalog.length,
                catalog.verifiedCount,
              ),
              style: theme.textTheme.titleMedium,
            ),
            const Gap(height: AppSpacing.sm),
            Text(
              context.l10n.catalogAuditNote,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(),
            SectionHeader(
              title: context.l10n.verifiedCountLabel(verified.length),
            ),
            const Gap(height: AppSpacing.sm),
            if (verified.isEmpty)
              Text(context.l10n.noVerifiedEntries)
            else
              for (final e in verified) ...[
                _tile(e),
                const Gap(height: AppSpacing.sm),
              ],
            const Gap(),
            SectionHeader(
              title: context.l10n.incompleteCountLabel(incomplete.length),
            ),
            const Gap(height: AppSpacing.sm),
            if (incomplete.isEmpty)
              Text(context.l10n.allVerifiedMessage)
            else
              for (final e in incomplete) ...[
                _tile(e),
                const Gap(height: AppSpacing.sm),
              ],
            const Gap(height: AppSpacing.xl),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'content-add-entry',
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.addEntry),
      ),
    );
  }
}
