import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

IconData iconForCategory(String category) => switch (category) {
  'Festival' => Icons.celebration_outlined,
  'Milestone' => Icons.flag_outlined,
  'Community' => Icons.groups_outlined,
  'Personal' => Icons.person_outline,
  _ => Icons.task_alt_outlined, // Task
};

/// Small pill labelling an event's category, coloured per category.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forCategory(context, category);
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(iconForCategory(category), size: 14, color: color),
      label: Text(
        context.l10n.localizeCategory(category),
        style: TextStyle(color: color, fontSize: 11),
      ),
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide.none,
      padding: EdgeInsets.zero,
    );
  }
}
