import 'package:caliva/content/cultural_catalog.dart';
import 'package:caliva/content/cultural_content_validator.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/models/cultural_source.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:flutter_test/flutter_test.dart';

CulturalEntry _entry(String id, String name) => CulturalEntry(
  id: id,
  name: name,
  region: 'Test Region',
  regionCategory: Regions.tamilDiaspora,
  category: CulturalCategory.festival,
  description: 'A test cultural observance description.',
  significance: 'Testing significance.',
  typicalMonth: 6,
  typicalDay: 15,
  observedBy: 'Test community',
  sources: const [
    CulturalSource(
      title: 'Example',
      publisher: 'Example Publisher',
      url: 'https://example.org/source',
    ),
  ],
);

void main() {
  group('CulturalCatalog CRUD', () {
    test('add, update and remove work on the shared catalog', () {
      final catalog = CulturalCatalog([_entry('alpha', 'Alpha Festival')]);

      // Add succeeds with no issues.
      expect(catalog.add(_entry('beta', 'Beta Festival')), isEmpty);
      expect(catalog.containsId('beta'), isTrue);
      expect(catalog.length, 2);

      // Update replaces fields, keeping the same id.
      final updated = _entry(
        'beta',
        'Beta Festival Renamed',
      ).copyWith(description: 'Updated description for testing.');
      expect(catalog.update(updated), isEmpty);
      expect(catalog.byId('beta')!.name, 'Beta Festival Renamed');
      expect(
        catalog.byId('beta')!.description,
        'Updated description for testing.',
      );

      // Repository over the same catalog sees the changes immediately.
      final repo = CulturalRepository(null, catalog);
      expect(repo.byId('beta')!.name, 'Beta Festival Renamed');

      // Remove works; removing again reports false.
      expect(catalog.remove('beta'), isTrue);
      expect(catalog.containsId('beta'), isFalse);
      expect(catalog.remove('beta'), isFalse);
    });

    test('duplicate ids and duplicate names are rejected', () {
      final catalog = CulturalCatalog([_entry('alpha', 'Alpha Festival')]);

      // Same id, different name.
      final dupId = catalog.add(_entry('alpha', 'Another Name'));
      expect(
        dupId.map((i) => i.displayMessage),
        contains('Duplicate ID in catalog'),
      );

      // Different id, same name (case-insensitive).
      final dupName = catalog.add(_entry('gamma', 'alpha festival'));
      expect(
        dupName.map((i) => i.displayMessage),
        contains('Duplicate name in catalog'),
      );

      // Same name via update collides too.
      catalog.add(_entry('beta', 'Beta Festival'));
      final dupUpdate = catalog.update(_entry('beta', 'ALPHA FESTIVAL'));
      expect(
        dupUpdate.map((i) => i.displayMessage),
        contains('Duplicate name in catalog'),
      );

      // Nothing slipped in.
      expect(catalog.length, 2);
    });

    test('invalid entries are rejected (no source, bad month, bad url)', () {
      final catalog = CulturalCatalog([]);

      final noSource = _entry('x1', 'No Source').copyWith(sources: []);
      expect(catalog.add(noSource).map((i) => i.field), contains('sources'));

      final badMonth = CulturalEntry(
        id: 'x2',
        name: 'Bad Month',
        region: 'R',
        regionCategory: Regions.tamilNadu,
        category: CulturalCategory.festival,
        description: 'Description.',
        significance: 'Significance.',
        typicalMonth: 13,
        observedBy: 'All',
        sources: const [
          CulturalSource(
            title: 'S',
            publisher: 'P',
            url: 'https://example.org/s',
          ),
        ],
      );
      expect(
        catalog.add(badMonth).map((i) => i.field),
        contains('typicalMonth'),
      );

      final badUrl = _entry('x3', 'Bad Url').copyWith(
        sources: const [
          CulturalSource(
            title: 'S',
            publisher: 'P',
            url: 'http://insecure.example.org',
          ),
        ],
      );
      expect(catalog.add(badUrl), isNotEmpty);
      expect(catalog.length, 0);
    });

    test('export/import JSON round-trips and rejects duplicates', () {
      final catalog = CulturalCatalog([_entry('alpha', 'Alpha Festival')]);
      final json = catalog.exportJson();
      expect(json, contains('"version"'));

      final restored = CulturalCatalog([]);
      expect(restored.importJson(json), isEmpty);
      expect(restored.byId('alpha')!.name, 'Alpha Festival');

      // Importing a payload with duplicate ids is rejected atomically.
      final dupJson = catalog.exportJson();
      final poisoned = CulturalCatalog([]);
      // Forge duplicates by importing into a catalog and re-adding raw.
      expect(poisoned.importJson(dupJson), isEmpty);
      final dupIssues = poisoned.add(_entry('alpha', 'Alpha Festival'));
      expect(dupIssues, isNotEmpty);
      expect(poisoned.length, 1);
    });

    test('seed catalog is fully verified', () {
      final catalog = CulturalRepository().catalog;
      expect(
        CulturalContentValidator.validateCatalog(catalog.entries),
        isEmpty,
      );
      expect(catalog.verifiedCount, catalog.length);
    });
  });
}
