import 'package:material_ui/material_ui.dart';

/// Brand palette for CALIVA (deep teal + warm amber, evoking heritage textiles).
abstract final class AppColors {
  static const Color seed = Color(0xFF0F766E); // deep teal
  static const Color accent = Color(0xFFD97706); // warm amber

  static const Color overdue = Color(0xFFB3261E);
  static const Color completed = Color(0xFF2E7D32);

  static Color forCategory(BuildContext context, String category) {
    final scheme = Theme.of(context).colorScheme;
    return switch (category) {
      'Festival' => AppColors.accent,
      'Milestone' => scheme.primary,
      'Community' => scheme.tertiary,
      'Personal' => scheme.secondary,
      _ => scheme.primaryContainer, // Task
    };
  }
}
