import 'dart:convert';

import 'package:caliva/services/storage_service.dart';

/// Persists the ids of bookmarked cultural entries.
/// Bookmarks survive app restarts because they are written to the same
/// on-device storage as the plan (see [LocalStorage]).
abstract class BookmarkRepository {
  Future<Set<String>> getBookmarkedIds();
  Future<void> saveBookmarkedIds(Set<String> ids);
}

class BookmarkRepositoryImpl implements BookmarkRepository {
  BookmarkRepositoryImpl(this._storage);

  static const String storageKey = 'caliva.bookmarks.v1';

  final LocalStorage _storage;

  @override
  Future<Set<String>> getBookmarkedIds() async {
    final raw = await _storage.read(storageKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => e.toString()).toSet();
    } catch (_) {
      // Corrupt/legacy payload: start with no bookmarks rather than crash.
      return {};
    }
  }

  @override
  Future<void> saveBookmarkedIds(Set<String> ids) async {
    await _storage.write(storageKey, jsonEncode(ids.toList()..sort()));
  }
}
