import 'package:caliva/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';

/// App language (English / Tamil), persisted on-device.
/// Changing it rebuilds the whole interface via MaterialApp.locale and
/// triggers reminder rescheduling with localized notification text.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider(this._storage);

  static const String _key = 'caliva.locale';

  final LocalStorage _storage;
  Locale _locale = const Locale('en');

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get isTamil => _locale.languageCode == 'ta';

  /// Invoked after the locale changes (e.g. to reschedule reminders in the
  /// new language). Wired in main().
  Future<void> Function(Locale newLocale)? onLocaleChanged;

  Future<void> load() async {
    final raw = await _storage.read(_key);
    _locale = Locale(raw == 'ta' ? 'ta' : 'en');
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = Locale(locale.languageCode == 'ta' ? 'ta' : 'en');
    if (normalized == _locale) return;
    _locale = normalized;
    notifyListeners();
    await _storage.write(_key, normalized.languageCode);
    await onLocaleChanged?.call(normalized);
  }
}
