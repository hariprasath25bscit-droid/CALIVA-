import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/repositories/bookmark_repository.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BookmarkProvider toggles and persists', () async {
    final storage = InMemoryStorage();
    final provider = BookmarkProvider(BookmarkRepositoryImpl(storage));
    await provider.load();
    expect(provider.isBookmarked('pongal'), isFalse);

    await provider.toggle('pongal');
    expect(provider.isBookmarked('pongal'), isTrue);

    final restored = BookmarkProvider(BookmarkRepositoryImpl(storage));
    await restored.load();
    expect(restored.isBookmarked('pongal'), isTrue);
  });
}
