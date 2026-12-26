import 'package:caliva/content/cultural_catalog.dart';
import 'package:caliva/content/cultural_content_validator.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/models/cultural_source.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog rejects invalid region category', () {
    final catalog = CulturalCatalog([]);
    final issues = catalog.add(
      const CulturalEntry(
        id: 'x',
        name: 'X',
        region: 'Nowhere',
        description: 'd',
        significance: 's',
        typicalMonth: 1,
        typicalDay: 1,
        observedBy: 'o',
        regionCategory: 'InvalidRegion',
      ),
    );
    expect(issues, isNotEmpty);
  });

  test('catalog rejects the "All regions" filter as an entry region', () {
    final catalog = CulturalCatalog([]);
    final issues = catalog.add(
      const CulturalEntry(
        id: 'x',
        name: 'X',
        region: 'Tamil Nadu, India',
        description: 'd',
        significance: 's',
        typicalMonth: 1,
        typicalDay: 1,
        observedBy: 'o',
        regionCategory: Regions.all,
        sources: [
          CulturalSource(
            title: 'Source',
            publisher: 'Publisher',
            url: 'https://example.com/source',
          ),
        ],
      ),
    );
    expect(issues.map((i) => i.code), contains('regionCategory'));
  });

  test(
    'catalog validation treats trimmed case-insensitive names as duplicates',
    () {
      const entry = CulturalEntry(
        id: 'a',
        name: 'Pongal',
        region: 'Tamil Nadu, India',
        description: 'd',
        significance: 's',
        typicalMonth: 1,
        typicalDay: 14,
        observedBy: 'o',
        regionCategory: Regions.tamilNadu,
        sources: [
          CulturalSource(
            title: 'Source',
            publisher: 'Publisher',
            url: 'https://example.com/source',
          ),
        ],
      );
      final issues = CulturalContentValidator.validateCatalog([
        entry,
        entry.copyWith(name: '  pongal  '),
      ]);
      expect(issues.map((i) => i.code), contains('duplicateName'));
    },
  );

  test('a day without a month and impossible month/day dates are rejected', () {
    const base = CulturalEntry(
      id: 'a',
      name: 'A',
      region: 'Tamil Nadu, India',
      description: 'd',
      significance: 's',
      typicalMonth: 2,
      typicalDay: 29,
      observedBy: 'o',
      regionCategory: Regions.tamilNadu,
      sources: [
        CulturalSource(
          title: 'Source',
          publisher: 'Publisher',
          url: 'https://example.com/source',
        ),
      ],
    );
    // 29 February is valid (leap years are allowed).
    expect(CulturalContentValidator.validateEntry(base), isEmpty);

    // A year-round entry (no month) cannot pin a day.
    final yearRoundWithDay = CulturalEntry(
      id: 'b',
      name: 'B',
      region: 'Tamil Nadu, India',
      description: 'd',
      significance: 's',
      typicalMonth: null,
      typicalDay: 10,
      observedBy: 'o',
      regionCategory: Regions.tamilNadu,
      sources: base.sources,
    );
    expect(
      CulturalContentValidator.validateEntry(yearRoundWithDay)
          .map((i) => i.code),
      contains('dayWithoutMonth'),
    );

    // 30 February does not exist.
    final feb30 = CulturalEntry(
      id: 'c',
      name: 'C',
      region: 'Tamil Nadu, India',
      description: 'd',
      significance: 's',
      typicalMonth: 2,
      typicalDay: 30,
      observedBy: 'o',
      regionCategory: Regions.tamilNadu,
      sources: base.sources,
    );
    expect(
      CulturalContentValidator.validateEntry(feb30).map((i) => i.code),
      contains('dayRange'),
    );
  });
}
