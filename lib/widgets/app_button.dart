import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Shared button styles for CALIVA: one primary action per screen,
/// minimum 48dp touch target (accessibility), consistent height/radius.
abstract final class AppButtonStyles {
  static ButtonStyle get primary => FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );

  static ButtonStyle get secondary => OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );
}

/// Primary full-width action button (optionally with a leading icon).
/// Shows a spinner and disables itself while [loading].
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: loading ? null : onPressed,
      style: AppButtonStyles.primary,
      icon: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon ?? Icons.arrow_forward),
      label: Text(loading ? context.l10n.pleaseWait : label),
    );
  }
}

/// Secondary full-width button, paired with [AppPrimaryButton].
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: AppButtonStyles.secondary,
      icon: Icon(icon ?? Icons.close),
      label: Text(label),
    );
  }
}
