import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Settings tab: appearance (light/dark/system) and plan housekeeping.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeProvider,
    required this.calendarProvider,
  });

  final ThemeProvider themeProvider;
  final CalendarProvider calendarProvider;

  Future<void> _clearCompleted(BuildContext context) async {
    if (calendarProvider.completedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No completed items to clear.')),
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear completed items?'),
        content: Text(
          '${calendarProvider.completedCount} completed item(s) will be removed from your plan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await calendarProvider.clearCompleted();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Completed items cleared.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge([themeProvider, calendarProvider]),
        builder: (context, _) {
          return ListView(
            padding: AppSpacing.page,
            children: [
              const SectionHeader(title: 'Appearance'),
              const Gap(height: AppSpacing.sm),
              _ThemeTile(
                icon: Icons.phone_android_outlined,
                title: 'Match device',
                subtitle: 'Follow your Android system setting',
                selected: themeProvider.mode == ThemeMode.system,
                onTap: () => themeProvider.setMode(ThemeMode.system),
              ),
              _ThemeTile(
                icon: Icons.light_mode_outlined,
                title: 'Light',
                subtitle: 'Always use the light theme',
                selected: themeProvider.mode == ThemeMode.light,
                onTap: () => themeProvider.setMode(ThemeMode.light),
              ),
              _ThemeTile(
                icon: Icons.dark_mode_outlined,
                title: 'Dark',
                subtitle: 'Always use the dark theme',
                selected: themeProvider.mode == ThemeMode.dark,
                onTap: () => themeProvider.setMode(ThemeMode.dark),
              ),
              const Gap(),
              const SectionHeader(title: 'My Plan'),
              const Gap(height: AppSpacing.sm),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: const Text('Clear completed items'),
                  subtitle: Text(
                    '${calendarProvider.completedCount} completed',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _clearCompleted(context),
                ),
              ),
              const Gap(),
              const SectionHeader(title: 'About CALIVA'),
              const Gap(height: AppSpacing.sm),
              Card(
                child: Padding(
                  padding: AppSpacing.card,
                  child: Text(
                    'CALIVA is your guide to cultural calendars — helping you discover, '
                    'understand and preserve cultural heritage. Create a plan with dated '
                    'tasks and milestones, review upcoming activities, and track completion.\n\n'
                    'All of your plan data stays on this device (offline-first).\n\n'
                    'Version 1.0.0',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        selected: selected,
        trailing: selected
            ? const Icon(Icons.check_circle)
            : const Icon(Icons.circle_outlined),
        onTap: onTap,
      ),
    );
  }
}
