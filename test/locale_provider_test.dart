import 'package:caliva/providers/locale_provider.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('LocaleProvider persists and restores Tamil locale', () async {
    final storage = InMemoryStorage();
    final provider = LocaleProvider(storage);
    await provider.load();
    expect(provider.locale.languageCode, 'en');

    await provider.setLocale(const Locale('ta'));
    expect(provider.isTamil, isTrue);

    final restored = LocaleProvider(storage);
    await restored.load();
    expect(restored.locale.languageCode, 'ta');
  });
}
