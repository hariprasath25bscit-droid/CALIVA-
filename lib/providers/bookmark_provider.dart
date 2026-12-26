import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/repositories/bookmark_repository.dart';
import 'package:flutter/foundation.dart';

/// Bookmark state for cultural entries.
///
/// [toggle] updates the in-memory set, notifies listeners immediately
/// (Saved tab, badges and icons refresh in the same frame), and persists
/// to storage — so bookmarks are identical after an app restart.
class BookmarkProvider extends ChangeNotifier {
  BookmarkProvider(this._repository);

  final BookmarkRepository _repository;

  Set<String> _ids = {};
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  int get count => _ids.length;
  Set<String> get ids => Set.unmodifiable(_ids);

  bool isBookmarked(String entryId) => _ids.contains(entryId);

  Future<void> load() async {
    _ids = await _repository.getBookmarkedIds();
    _isLoading = false;
    notifyListeners();
  }

  /// Toggles [entryId]; returns the new bookmarked state.
  /// The UI updates immediately; persistence happens right after.
  Future<bool> toggle(String entryId) async {
    final nowBookmarked = !_ids.contains(entryId);
    if (nowBookmarked) {
      _ids = {..._ids, entryId};
    } else {
      _ids = {..._ids}..remove(entryId);
    }
    notifyListeners(); // immediate UI update everywhere (Guide, Saved, badges)
    await _repository.saveBookmarkedIds(_ids); // survives restart
    return nowBookmarked;
  }

  /// Bookmarked entries resolved against [catalog], in catalog order.
  List<CulturalEntry> bookmarkedEntries(List<CulturalEntry> catalog) =>
      catalog.where((e) => _ids.contains(e.id)).toList();
}
