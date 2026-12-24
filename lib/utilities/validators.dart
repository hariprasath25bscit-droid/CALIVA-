/// Reusable form validators. Return null when valid (Flutter Form convention).
abstract final class Validators {
  static String? requiredTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please give this item a title.';
    }
    if (value.trim().length > 80) {
      return 'Keep the title under 80 characters.';
    }
    return null;
  }

  static String? optionalDescription(String? value) {
    if (value != null && value.length > 500) {
      return 'Keep the description under 500 characters.';
    }
    return null;
  }
}
