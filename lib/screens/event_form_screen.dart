import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/validators.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/app_button.dart';
import 'package:caliva/widgets/app_dialogs.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Add / edit form for a dated plan item (task, milestone, festival...).
class EventFormScreen extends StatefulWidget {
  const EventFormScreen({
    super.key,
    required this.provider,
    this.event,
    this.initialDate,
  });

  final CalendarProvider provider;

  /// Null when creating a new item.
  final CalendarEvent? event;

  /// Pre-selected date (e.g. from the Calendar tab or a guide entry).
  final DateTime? initialDate;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late DateTime _date;
  late String _category;
  late String _region;
  bool _reminderEnabled = false;
  late TimeOfDay _reminderTime;
  bool _saving = false;
  bool _localizedInitial = false;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.event;
    _title = TextEditingController(text: existing?.title ?? '');
    _description = TextEditingController(text: existing?.description ?? '');
    _date = DateFormatters.dateOnly(
      existing?.date ?? widget.initialDate ?? DateTime.now(),
    );
    _category = existing?.category ?? EventCategory.task;
    _region = existing?.region ?? Regions.general;
    final rem = existing?.reminderAt;
    _reminderEnabled = rem != null;
    _reminderTime = rem != null
        ? TimeOfDay(hour: rem.hour, minute: rem.minute)
        : const TimeOfDay(hour: 9, minute: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final existing = widget.event;
    if (existing == null || _localizedInitial) return;
    _localizedInitial = true;
    _title.text = context.l10n.localizePlanTitle(existing.id, existing.title);
    _description.text = context.l10n.localizePlanDescription(
      existing.id,
      existing.description,
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = DateFormatters.dateOnly(picked));
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  DateTime? get _reminderAt {
    if (!_reminderEnabled) return null;
    return DateTime(
      _date.year,
      _date.month,
      _date.day,
      _reminderTime.hour,
      _reminderTime.minute,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final existingId = widget.event?.id ?? '';
    final event = CalendarEvent(
      id:
          widget.event?.id ??
          'ev-${now.millisecondsSinceEpoch}-${now.microsecondsSinceEpoch % 100000}',
      // Built-in sample items are stored in neutral English and localized at
      // display time; map an untouched Tamil built-in back before saving.
      title: context.l10n.normalizePlanTitle(existingId, _title.text.trim()),
      description: context.l10n.normalizePlanDescription(
        existingId,
        _description.text.trim(),
      ),
      date: _date,
      category: _category,
      region: _region,
      completed: widget.event?.completed ?? false,
      reminderAt: _reminderAt,
      createdAt: widget.event?.createdAt ?? now,
    );
    if (_isEdit) {
      await widget.provider.updateEvent(event);
    } else {
      await widget.provider.addEvent(event);
    }
    if (!mounted) return;
    // Clear success state, then leave the form.
    await showSuccessDialog(
      context,
      _isEdit
          ? context.l10n.changesSavedDialog
          : context.l10n.addedToPlanDialog,
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirm = await showAppConfirmDialog(
      context,
      title: context.l10n.deleteConfirmTitle,
      message: context.l10n.deleteConfirmMessage(
        context.l10n.localizePlanTitle(widget.event!.id, widget.event!.title),
      ),
      confirmLabel: context.l10n.deleteItem,
      destructive: true,
    );
    if (!confirm || !mounted) return;
    await widget.provider.deleteEvent(widget.event!.id);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? context.l10n.formEditItem : context.l10n.formNewItem,
        ),
        actions: [
          if (_isEdit)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: context.l10n.deleteItem,
            ),
        ],
      ),
      body: ResponsiveCenter(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSpacing.page,
            children: [
              TextFormField(
                controller: _title,
                validator: (v) => Validators.requiredTitle(
                  v,
                  requiredMessage: context.l10n.titleRequired,
                  tooLongMessage: context.l10n.titleTooLong,
                ),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: context.l10n.titleLabel,
                  hintText: context.l10n.titleHint,
                  prefixIcon: const Icon(Icons.title_outlined),
                ),
              ),
              const Gap(),
              TextFormField(
                controller: _description,
                validator: (v) => Validators.optionalDescription(
                  v,
                  tooLongMessage: context.l10n.descTooLong,
                ),
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.notesLabel,
                  hintText: context.l10n.notesHint,
                  prefixIcon: const Icon(Icons.notes_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const Gap(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(
                  DateFormatters.formatDate(_date, context.localeCode),
                ),
                subtitle: Text(
                  DateFormatters.relativeLabel(
                    _date,
                    locale: context.localeCode,
                  ),
                ),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _pickDate,
              ),
              const Gap(),
              Text(
                context.l10n.categoryLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Gap(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final c in EventCategory.all)
                    ChoiceChip(
                      label: Text(context.l10n.localizeCategory(c)),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const Gap(height: AppSpacing.md),
              Text(
                context.l10n.regionLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Gap(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final r in Regions.assignable)
                    ChoiceChip(
                      label: Text(context.l10n.localizeRegion(r)),
                      selected: _region == r,
                      onSelected: (_) => setState(() => _region = r),
                    ),
                ],
              ),
              const Gap(height: AppSpacing.md),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _reminderEnabled,
                onChanged: (v) async {
                  if (v) {
                    // Ask through the app's shared notification service; if
                    // permission is denied keep the switch off instead of
                    // silently saving a reminder that can never fire.
                    final allowed = await widget.provider
                        .requestReminderPermission();
                    if (!context.mounted) return;
                    if (!allowed) {
                      showAppSnackBar(
                        context,
                        context.l10n.reminderNeedsPermission,
                      );
                      return;
                    }
                  }
                  if (!mounted) return;
                  setState(() => _reminderEnabled = v);
                },
                title: Text(context.l10n.reminderLabel),
                subtitle: Text(
                  _reminderEnabled
                      ? context.l10n.reminderOn
                      : context.l10n.reminderOff,
                ),
              ),
              if (_reminderEnabled) ...[
                const Gap(height: AppSpacing.xs),
                InkWell(
                  onTap: _pickReminderTime,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: context.l10n.reminderWhen,
                      prefixIcon: const Icon(
                        Icons.notifications_active_outlined,
                      ),
                    ),
                    child: Text(
                      MaterialLocalizations.of(context).formatTimeOfDay(
                        _reminderTime,
                        alwaysUse24HourFormat: false,
                      ),
                    ),
                  ),
                ),
                if (_reminderAt != null &&
                    _reminderAt!.isBefore(DateTime.now()))
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      context.l10n.reminderPast,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
              const Gap(height: AppSpacing.xl),
              AppPrimaryButton(
                label: _isEdit
                    ? context.l10n.saveChanges
                    : context.l10n.addToMyPlan,
                icon: Icons.save_outlined,
                loading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
