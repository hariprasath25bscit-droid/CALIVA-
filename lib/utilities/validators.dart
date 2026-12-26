/// Reusable form validators. Return null when valid (Flutter Form convention).
/// Messages default to English; forms pass localized messages from l10n.
abstract final class Validators {
  static String? requiredTitle(
    String? value, {
    String requiredMessage = 'Please give this item a title.',
    String tooLongMessage = 'Keep the title under 80 characters.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return requiredMessage;
    }
    if (value.trim().length > 80) {
      return tooLongMessage;
    }
    return null;
  }

  static String? optionalDescription(
    String? value, {
    String tooLongMessage = 'Keep the description under 500 characters.',
  }) {
    if (value != null && value.length > 500) {
      return tooLongMessage;
    }
    return null;
  }
}
