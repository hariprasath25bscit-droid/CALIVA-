import 'package:caliva/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    );
  }
}

/// Vertical gap helper kept here so screens don't repeat SizedBox literals.
class Gap extends StatelessWidget {
  const Gap({super.key, this.height = AppSpacing.md});
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}
