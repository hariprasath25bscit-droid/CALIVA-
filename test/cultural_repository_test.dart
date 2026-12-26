import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/repositories/bookmark_repository.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CulturalRepository', () {
    final repo = CulturalRepository();

    test('every published entry has at least one source reference', () {
      for (final e in repo.all) {
        expect(e.sources, isNotEmpty, reason: '${e.id} must be sourced');
        for (final s in e.sources) {
          expect(s.url, startsWith('https://'), reason: '${e.id}: ${s.url}');
          expect(s.publisher, isNotEmpty);
        }
      }
    });

    test('categories cover Tamil cultural content types present in seed', () {
      final repo = CulturalRepository();
      final categories = repo.all.map((e) => e.category).toSet();
      expect(categories, contains(CulturalCategory.festival));
      expect(categories, contains(CulturalCategory.custom));
      for (final entry in repo.all) {
        expect(CulturalCategory.all, contains(entry.category));
        expect(entry.region.isNotEmpty, isTrue);
        expect(Regions.filters, contains(entry.regionCategory));
      }
    });

    test('regional filtering narrows by coarse region', () {
      final india = repo.byRegion(Regions.tamilNadu);
      expect(india.map((e) => e.id), contains('pongal'));
      expect(india.map((e) => e.id), isNot(contains('vesak')));
      expect(repo.byRegion(Regions.all), hasLength(repo.all.length));
    });

    test('combined query: search + category + region', () {
      final results = repo.query(
        search: 'harvest',
        category: CulturalCategory.festival,
        region: Regions.tamilNadu,
      );
      expect(results.map((e) => e.id), contains('pongal'));
      expect(
        results.every((e) => e.category == CulturalCategory.festival),
        isTrue,
      );
    });

    test('year-round entries have no fixed month and plan for today', () {
      final kolam = repo.byId('kolam')!;
      expect(kolam.typicalMonth, isNull);
      final from = DateTime(2026, 12, 24);
      expect(kolam.nextOccurrence(from: from), from);
    });

    test('historical background is shown only when verified by a source', () {
      final repo = CulturalRepository();
      for (final entry in repo.all) {
        if (entry.historicalBackground == null) {
          expect(entry.historicalBackground, isNull);
        } else {
          expect(entry.historicalBackground!.trim().isNotEmpty, isTrue);
          expect(entry.sources, isNotEmpty);
        }
      }
    });

    test('entry JSON round-trips incl. sources and null fields', () {
      final kolam = repo.byId('kolam')!;
      final restored = CulturalEntry.fromJson(kolam.toJson());
      expect(restored.id, kolam.id);
      expect(restored.category, kolam.category);
      expect(restored.regionCategory, kolam.regionCategory);
      expect(restored.typicalMonth, isNull);
      expect(restored.sources, kolam.sources);
      expect(restored.historicalBackground, kolam.historicalBackground);
    });

    test(
      'removing every entry persists an empty catalog across restart',
      () async {
        final storage = InMemoryStorage();
        final repo = CulturalRepository(null, null, storage);
        await repo.load();
        expect(repo.all, isNotEmpty);
        for (final entry in [...repo.all]) {
          repo.catalog.remove(entry.id);
        }
        expect(repo.all, isEmpty);

        final restarted = CulturalRepository(null, null, storage);
        await restarted.load();
        expect(restarted.all, isEmpty);
      },
    );
  });

  group('Bookmarks', () {
    test('toggle updates immediately and persists across restart', () async {
      final storage = InMemoryStorage();

      final first = BookmarkProvider(BookmarkRepositoryImpl(storage));
      await first.load();
      expect(first.isBookmarked('pongal'), isFalse);

      final nowBookmarked = await first.toggle('pongal');
      expect(nowBookmarked, isTrue);
      expect(first.isBookmarked('pongal'), isTrue);
      expect(first.count, 1);

      // Simulate an app restart: a brand-new provider over the same storage.
      final restarted = BookmarkProvider(BookmarkRepositoryImpl(storage));
      await restarted.load();
      expect(restarted.isBookmarked('pongal'), isTrue);
      expect(
        restarted.bookmarkedEntries(CulturalRepository().all).single.id,
        'pongal',
      );

      await restarted.toggle('pongal');
      expect(restarted.isBookmarked('pongal'), isFalse);

      final restartedAgain = BookmarkProvider(BookmarkRepositoryImpl(storage));
      await restartedAgain.load();
      expect(restartedAgain.count, 0);
    });
  });
}
