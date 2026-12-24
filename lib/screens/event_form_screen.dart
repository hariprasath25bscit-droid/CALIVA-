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
  bool _saving = false;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.event?.title ?? '');
    _description = TextEditingController(text: widget.event?.description ?? '');
    _date = DateFormatters.dateOnly(
      widget.event?.date ?? widget.initialDate ?? DateTime.now(),
    );
    _category = widget.event?.category ?? EventCategory.task;
    _region = widget.event?.region ?? Regions.general;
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final event = CalendarEvent(
      id:
          widget.event?.id ??
          'ev-${now.millisecondsSinceEpoch}-${now.microsecondsSinceEpoch % 100000}',
      title: _title.text.trim(),
      description: _description.text.trim(),
      date: _date,
      category: _category,
      region: _region,
      completed: widget.event?.completed ?? false,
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
      _isEdit ? 'Changes saved to your plan' : 'Added to your plan',
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Delete this item?',
      message: '“${widget.event!.title}” will be removed from your plan.',
      confirmLabel: 'Delete',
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
        title: Text(_isEdit ? 'Edit plan item' : 'New plan item'),
        actions: [
          if (_isEdit)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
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
                validator: Validators.requiredTitle,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g. Prepare pongal dish',
                  prefixIcon: Icon(Icons.title_outlined),
                ),
              ),
              const Gap(),
              TextFormField(
                controller: _description,
                validator: Validators.optionalDescription,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'What to buy, who to invite, where...',
                  prefixIcon: Icon(Icons.notes_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const Gap(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(DateFormatters.formatDate(_date)),
                subtitle: Text(DateFormatters.relativeLabel(_date)),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _pickDate,
              ),
              const Gap(),
              Text('Category', style: Theme.of(context).textTheme.titleSmall),
              const Gap(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final c in EventCategory.all)
                    ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const Gap(height: AppSpacing.md),
              Text('Region', style: Theme.of(context).textTheme.titleSmall),
              const Gap(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final r in Regions.assignable)
                    ChoiceChip(
                      label: Text(r),
                      selected: _region == r,
                      onSelected: (_) => setState(() => _region = r),
                    ),
                ],
              ),
              const Gap(height: AppSpacing.xl),
              AppPrimaryButton(
                label: _isEdit ? 'Save changes' : 'Add to my plan',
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
