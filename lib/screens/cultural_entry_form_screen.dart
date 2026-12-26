import 'package:caliva/content/cultural_catalog.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/content/cultural_content_validator.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/models/cultural_source.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/app_button.dart';
import 'package:caliva/widgets/app_dialogs.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Add / edit form for a cultural repository entity.
///
/// Saving goes through [CulturalCatalog.add]/[update], which enforces the
/// publishing rules (required fields, controlled category/region, valid
/// dates, at least one https source) and rejects duplicate ids/names — so
/// unverified or duplicate content cannot enter the catalog from here.
/// The entry id is derived from the name (slug) unless edited directly.
class CulturalEntryFormScreen extends StatefulWidget {
  const CulturalEntryFormScreen({super.key, required this.catalog, this.entry});

  final CulturalCatalog catalog;

  /// Null when adding a new entry.
  final CulturalEntry? entry;

  @override
  State<CulturalEntryFormScreen> createState() =>
      _CulturalEntryFormScreenState();
}

class _SourceControllers {
  _SourceControllers(CulturalSource? source)
    : title = TextEditingController(text: source?.title ?? ''),
      publisher = TextEditingController(text: source?.publisher ?? ''),
      url = TextEditingController(text: source?.url ?? '');

  final TextEditingController title;
  final TextEditingController publisher;
  final TextEditingController url;

  void dispose() {
    title.dispose();
    publisher.dispose();
    url.dispose();
  }
}

class _CulturalEntryFormScreenState extends State<CulturalEntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _id;
  late final TextEditingController _name;
  late final TextEditingController _region;
  late final TextEditingController _description;
  late final TextEditingController _significance;
  late final TextEditingController _historical;
  late final TextEditingController _day;
  late final TextEditingController _observedBy;
  late String _category;
  late String _regionCategory;
  int? _month;
  final List<_SourceControllers> _sources = [];
  bool _idEditedByUser = false;

  bool get _isEdit => widget.entry != null;

  static String _slugify(String name) => name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _id = TextEditingController(text: e?.id ?? '');
    _name = TextEditingController(text: e?.name ?? '');
    _region = TextEditingController(text: e?.region ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _significance = TextEditingController(text: e?.significance ?? '');
    _historical = TextEditingController(text: e?.historicalBackground ?? '');
    _day = TextEditingController(text: e?.typicalDay?.toString() ?? '');
    _observedBy = TextEditingController(text: e?.observedBy ?? '');
    _category = e?.category ?? CulturalCategory.festival;
    _regionCategory = e?.regionCategory ?? Regions.tamilNadu;
    _month = e?.typicalMonth;
    if (e == null || e.sources.isEmpty) {
      _sources.add(_SourceControllers(null));
    } else {
      _sources.addAll(e.sources.map(_SourceControllers.new));
    }
    _name.addListener(() {
      if (!_isEdit && !_idEditedByUser) {
        _id.text = _slugify(_name.text);
      }
    });
  }

  @override
  void dispose() {
    for (final s in _sources) {
      s.dispose();
    }
    _id.dispose();
    _name.dispose();
    _region.dispose();
    _description.dispose();
    _significance.dispose();
    _historical.dispose();
    _day.dispose();
    _observedBy.dispose();
    super.dispose();
  }

  CulturalEntry _buildEntry() {
    final dayText = _day.text.trim();
    final historical = _historical.text.trim();
    return CulturalEntry(
      id: _id.text.trim(),
      name: _name.text.trim(),
      region: _region.text.trim(),
      regionCategory: _regionCategory,
      category: _category,
      description: _description.text.trim(),
      significance: _significance.text.trim(),
      historicalBackground: historical.isEmpty ? null : historical,
      typicalMonth: _month,
      typicalDay: dayText.isEmpty ? null : int.tryParse(dayText),
      observedBy: _observedBy.text.trim(),
      sources: [
        for (final s in _sources)
          CulturalSource(
            title: s.title.text.trim(),
            publisher: s.publisher.text.trim(),
            url: s.url.text.trim(),
          ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final entry = _buildEntry();
    final issues = _isEdit
        ? widget.catalog.update(entry)
        : widget.catalog.add(entry);
    if (!mounted) return;
    if (issues.isNotEmpty) {
      await showAppConfirmDialog(
        context,
        title: context.l10n.cannotSaveTitle,
        message: issues
            .map((i) => '• ${context.l10n.localizeIssue(i)}')
            .join('\n'),
        confirmLabel: context.l10n.okAction,
        cancelLabel: context.l10n.backAction,
      );
      return;
    }
    if (!mounted) return;
    showAppSnackBar(
      context,
      context.l10n.savedEntryMessage(entry.name),
      isSuccess: true,
    );
    Navigator.pop(context, true);
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? context.l10n.fieldRequired : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit
              ? context.l10n.editCulturalEntry
              : context.l10n.addCulturalEntry,
        ),
      ),
      body: ResponsiveCenter(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSpacing.page,
            children: [
              TextFormField(
                controller: _name,
                validator: _required,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldName,
                  hintText: context.l10n.fieldNameHint,
                ),
              ),
              const Gap(),
              TextFormField(
                controller: _id,
                validator: _required,
                // The id is the stable key for bookmarks and calendar items;
                // editing it in edit mode could never match the existing entry.
                readOnly: _isEdit,
                onChanged: (_) => _idEditedByUser = true,
                decoration: InputDecoration(
                  labelText: context.l10n.entryIdLabel,
                  hintText: context.l10n.entryIdHint,
                  prefixIcon: const Icon(Icons.fingerprint_outlined),
                ),
              ),
              const Gap(),
              TextFormField(
                controller: _region,
                validator: _required,
                decoration: InputDecoration(
                  labelText: context.l10n.regionSpecificLabel,
                  hintText: context.l10n.regionSpecificHint,
                ),
              ),
              const Gap(),
              Text(
                context.l10n.regionLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Gap(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final r in Regions.filters.skip(1))
                    ChoiceChip(
                      label: Text(context.l10n.localizeRegion(r)),
                      selected: _regionCategory == r,
                      onSelected: (_) => setState(() => _regionCategory = r),
                    ),
                ],
              ),
              const Gap(height: AppSpacing.md),
              Text(
                context.l10n.categoryLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Gap(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final c in CulturalCategory.all)
                    ChoiceChip(
                      label: Text(context.l10n.localizeCulturalCategory(c)),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const Gap(),
              TextFormField(
                controller: _description,
                validator: _required,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.descriptionField,
                  hintText: context.l10n.descriptionFieldHint,
                  alignLabelWithHint: true,
                ),
              ),
              const Gap(),
              TextFormField(
                controller: _significance,
                validator: _required,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: context.l10n.significanceField,
                  hintText: context.l10n.significanceFieldHint,
                  alignLabelWithHint: true,
                ),
              ),
              const Gap(),
              TextFormField(
                controller: _historical,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.historicalOptionalLabel,
                  hintText: context.l10n.historicalOptionalHint,
                  alignLabelWithHint: true,
                ),
              ),
              const Gap(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      initialValue: _month,
                      decoration: InputDecoration(
                        labelText: context.l10n.usualMonthLabel,
                      ),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(context.l10n.yearRoundLabel),
                        ),
                        for (var m = 1; m <= 12; m++)
                          DropdownMenuItem<int?>(
                            value: m,
                            child: Text(
                              DateFormatters.monthName(m, context.localeCode),
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _month = v),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _day,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        if (text.isEmpty) return null;
                        final value = int.tryParse(text);
                        if (value == null || value < 1) {
                          return context.l10n.issueDayRange;
                        }
                        final month = _month;
                        if (month == null) {
                          // A day cannot be placed on a year-round entry.
                          return context.l10n.issueDayWithoutMonth;
                        }
                        // Real month length (leap year so 29 Feb is valid).
                        final lastDay = DateTime(2024, month + 1, 0).day;
                        if (value > lastDay) {
                          return context.l10n.issueDayRange;
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: context.l10n.dayOptionalLabel,
                        hintText: '1–31',
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(),
              TextFormField(
                controller: _observedBy,
                validator: _required,
                decoration: InputDecoration(
                  labelText: context.l10n.observedByField,
                  hintText: context.l10n.observedByFieldHint,
                ),
              ),
              const Gap(),
              SectionHeader(title: context.l10n.sourcesRequiredLabel),
              const Gap(height: AppSpacing.sm),
              Text(
                context.l10n.sourcesRequiredNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const Gap(height: AppSpacing.sm),
              for (var i = 0; i < _sources.length; i++) ...[
                Card(
                  child: Padding(
                    padding: AppSpacing.card,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              context.l10n.sourceNumber(i + 1),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const Spacer(),
                            if (_sources.length > 1)
                              IconButton(
                                tooltip: context.l10n.removeSourceTooltip,
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => setState(() {
                                  _sources.removeAt(i).dispose();
                                }),
                              ),
                          ],
                        ),
                        TextFormField(
                          controller: _sources[i].title,
                          decoration: InputDecoration(
                            labelText: context.l10n.sourceTitleLabel,
                            hintText: context.l10n.sourceTitleHint,
                          ),
                        ),
                        const Gap(height: AppSpacing.sm),
                        TextFormField(
                          controller: _sources[i].publisher,
                          decoration: InputDecoration(
                            labelText: context.l10n.publisherLabel,
                            hintText: context.l10n.publisherHint,
                          ),
                        ),
                        const Gap(height: AppSpacing.sm),
                        TextFormField(
                          controller: _sources[i].url,
                          decoration: InputDecoration(
                            labelText: context.l10n.sourceUrlLabel,
                            hintText: 'https://…',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap(height: AppSpacing.sm),
              ],
              OutlinedButton.icon(
                onPressed: () =>
                    setState(() => _sources.add(_SourceControllers(null))),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addAnotherSource),
              ),
              const Gap(),
              if (_isEdit &&
                  CulturalContentValidator.validateEntry(_buildEntry())
                      .isNotEmpty)
                Text(context.l10n.fixingIssuesNote),
              AppPrimaryButton(
                label: _isEdit
                    ? context.l10n.saveChanges
                    : context.l10n.addEntry,
                icon: Icons.save_outlined,
                onPressed: _save,
              ),
              const Gap(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
