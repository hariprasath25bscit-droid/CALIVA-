import 'package:caliva/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';

/// Persists the user's light/dark/system preference.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage);

  static const String _key = 'caliva.themeMode';

  final LocalStorage _storage;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  Future<void> load() async {
    final raw = await _storage.read(_key);
    _mode = switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    await _storage.write(_key, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }
}
