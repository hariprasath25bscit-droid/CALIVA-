import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calendar catalog includes observances across multiple months', () {
    final repo = CulturalRepository();
    final months = repo.all
        .where((e) => e.typicalMonth != null)
        .map((e) => e.typicalMonth)
        .toSet();
    // Pongal days (Jan), Puthandu (Apr), Aadi Perukku (Aug) and more.
    expect(months.length, greaterThanOrEqualTo(3));
    expect(months, containsAll(<int>[1, 4, 8]));
  });

  test('every published observance has a source and Tamil region', () {
    final repo = CulturalRepository();
    for (final CulturalEntry entry in repo.all) {
      expect(entry.sources, isNotEmpty, reason: entry.id);
      expect(entry.regionCategory, Regions.tamilNadu, reason: entry.id);
      if (entry.typicalMonth != null) {
        expect(entry.typicalMonth, inInclusiveRange(1, 12), reason: entry.id);
      }
    }
  });
}
