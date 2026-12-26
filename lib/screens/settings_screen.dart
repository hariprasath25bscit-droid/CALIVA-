import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/locale_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/screens/content_management_screen.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:caliva/utilities/responsive.dart';
import 'package:caliva/widgets/app_dialogs.dart';
import 'package:caliva/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Settings tab: appearance (light/dark/system) and plan housekeeping.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeProvider,
    required this.calendarProvider,
    required this.bookmarkProvider,
    this.culturalRepository,
    required this.localeProvider,
  });

  final ThemeProvider themeProvider;
  final CalendarProvider calendarProvider;
  final BookmarkProvider bookmarkProvider;
  final CulturalRepository? culturalRepository;
  final LocaleProvider localeProvider;

  Future<void> _clearCompleted(BuildContext context) async {
    if (calendarProvider.completedCount == 0) {
      showAppSnackBar(context, context.l10n.noCompletedToClear);
      return;
    }
    final confirm = await showAppConfirmDialog(
      context,
      title: context.l10n.clearCompletedConfirmTitle,
      message: context.l10n.clearCompletedConfirmMessage(
        calendarProvider.completedCount,
      ),
      confirmLabel: context.l10n.clearAction,
      destructive: true,
    );
    if (!confirm || !context.mounted) return;
    await calendarProvider.clearCompleted();
    if (!context.mounted) return;
    showAppSnackBar(context, context.l10n.clearCompletedDone, isSuccess: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          themeProvider,
          calendarProvider,
          localeProvider,
        ]),
        builder: (context, _) {
          return ResponsiveCenter(
            child: ListView(
              padding: AppSpacing.page,
              children: [
                SectionHeader(title: context.l10n.appearanceLabel),
                const Gap(height: AppSpacing.sm),
                _ThemeTile(
                  icon: Icons.phone_android_outlined,
                  title: context.l10n.matchDevice,
                  subtitle: context.l10n.matchDeviceSub,
                  selected: themeProvider.mode == ThemeMode.system,
                  onTap: () => themeProvider.setMode(ThemeMode.system),
                ),
                _ThemeTile(
                  icon: Icons.light_mode_outlined,
                  title: context.l10n.lightTheme,
                  subtitle: context.l10n.lightThemeSub,
                  selected: themeProvider.mode == ThemeMode.light,
                  onTap: () => themeProvider.setMode(ThemeMode.light),
                ),
                _ThemeTile(
                  icon: Icons.dark_mode_outlined,
                  title: context.l10n.darkTheme,
                  subtitle: context.l10n.darkThemeSub,
                  selected: themeProvider.mode == ThemeMode.dark,
                  onTap: () => themeProvider.setMode(ThemeMode.dark),
                ),
                const Gap(),
                SectionHeader(title: context.l10n.languageSection),
                const Gap(height: AppSpacing.sm),
                _ThemeTile(
                  icon: Icons.language_outlined,
                  title: context.l10n.languageEnglish,
                  subtitle: context.l10n.languageSub,
                  selected: !localeProvider.isTamil,
                  onTap: () => localeProvider.setLocale(const Locale('en')),
                ),
                _ThemeTile(
                  icon: Icons.translate_outlined,
                  title: context.l10n.languageTamil,
                  subtitle: context.l10n.languageSub,
                  selected: localeProvider.isTamil,
                  onTap: () => localeProvider.setLocale(const Locale('ta')),
                ),
                const Gap(),
                SectionHeader(title: context.l10n.myPlanSection),
                const Gap(height: AppSpacing.sm),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.delete_sweep_outlined),
                    title: Text(context.l10n.clearCompletedItems),
                    subtitle: Text(
                      context.l10n.completedCountSub(
                        calendarProvider.completedCount,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _clearCompleted(context),
                  ),
                ),
                const Gap(),
                SectionHeader(title: context.l10n.culturalContentSection),
                const Gap(height: AppSpacing.sm),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.manage_search_outlined),
                    title: Text(context.l10n.manageContentTitle),
                    subtitle: Text(context.l10n.manageContentSub),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ContentManagementScreen(
                          calendarProvider: calendarProvider,
                          bookmarkProvider: bookmarkProvider,
                          repository: culturalRepository,
                        ),
                      ),
                    ),
                  ),
                ),
                const Gap(),
                SectionHeader(title: context.l10n.aboutSection),
                const Gap(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: AppSpacing.card,
                    child: Text(
                      context.l10n.aboutBody,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ],
            ),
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
