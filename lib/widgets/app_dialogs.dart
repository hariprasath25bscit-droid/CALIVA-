import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Centralised dialogs & feedback so every screen behaves identically:
/// confirmation dialogs, success confirmation, and snackbars.

/// Shows a standard confirm/cancel dialog. Returns true if confirmed.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        destructive ? Icons.warning_amber_outlined : Icons.help_outline,
        color: destructive ? Theme.of(ctx).colorScheme.error : null,
      ),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel ?? ctx.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError,
                )
              : null,
          child: Text(confirmLabel ?? ctx.l10n.confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Brief success feedback: animated check dialog shown for ~1s, then dismissed.
/// Use after a save so the user gets a clear, calm confirmation state.
Future<void> showSuccessDialog(BuildContext context, String message) async {
  final navigator = Navigator.of(context);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.4, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: Theme.of(ctx).colorScheme.primaryContainer,
              child: Icon(
                Icons.check,
                size: 34,
                color: Theme.of(ctx).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(ctx).textTheme.titleSmall,
          ),
        ],
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 1000));
  if (navigator.mounted) navigator.pop();
}

/// Consistent floating snackbar (with optional action, e.g. Undo).
void showAppSnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  bool isSuccess = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (isSuccess) ...[
              const Icon(
                Icons.check_circle_outline,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 4),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
}
