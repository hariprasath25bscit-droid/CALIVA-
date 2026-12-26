import 'package:caliva/content/cultural_catalog.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog rejects invalid region category', () {
    final catalog = CulturalCatalog([]);
    final issues = catalog.add(const CulturalEntry(
      id: 'x',
      name: 'X',
      region: 'Nowhere',
      description: 'd',
      significance: 's',
      typicalMonth: 1,
      typicalDay: 1,
      observedBy: 'o',
      regionCategory: 'InvalidRegion',
    ));
    expect(issues, isNotEmpty);
  });
}
