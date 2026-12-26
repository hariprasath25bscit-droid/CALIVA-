import 'dart:convert';

import 'package:caliva/content/cultural_content_validator.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/utilities/regions.dart';

/// A managed collection of cultural repository entities.
///
/// Structure layers:
///   seed/remote data -> CulturalCatalog (validated, versioned collection)
///   -> CulturalRepository (query API) -> screens/services.
///
/// The catalog guards integrity: entries are only added/updated when they
/// pass [CulturalContentValidator] and ids stay unique, so unverified or
/// malformed content can never silently enter the published catalog.
/// [exportJson]/[importJson] support future expansion (bulk content
/// updates, backups, or a remote CMS) without changing consumers.
class CulturalCatalog {
  CulturalCatalog(List<CulturalEntry> entries, {this.version = 1})
    : _entries = List.of(entries);

  /// Schema/content version, bumped when the catalog structure changes.
  final int version;

  final List<CulturalEntry> _entries;

  /// Optional hook invoked after every successful mutation (add/update/
  /// remove/import). The app wires this to local storage so user-managed
  /// cultural entries persist across restarts.
  void Function()? onChanged;

  void _notifyChanged() => onChanged?.call();

  List<CulturalEntry> get entries => List.unmodifiable(_entries);
  int get length => _entries.length;

  CulturalEntry? byId(String id) {
    for (final e in _entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  bool containsId(String id) => byId(id) != null;

  /// Duplicate guard: another entry (different id) with the same
  /// case-insensitive name is a duplicate entry.
  bool _hasDuplicateName(CulturalEntry entry) => _entries.any(
    (e) =>
        e.id != entry.id &&
        e.name.trim().toLowerCase() == entry.name.trim().toLowerCase(),
  );

  /// Adds [entry] if valid, the id is new and the name is not a duplicate.
  /// Returns validation issues (empty on success); on failure the catalog
  /// is unchanged â€” duplicate entries can never enter the catalog.
  List<ContentIssue> add(CulturalEntry entry) {
    final issues = CulturalContentValidator.validateEntry(entry);
    if (containsId(entry.id)) {
      issues.add(ContentIssue.code(entry.id, 'duplicateId'));
    }
    if (_hasDuplicateName(entry)) {
      issues.add(ContentIssue.code(entry.id, 'duplicateName'));
    }
    if (issues.isNotEmpty) return issues;
    _entries.add(entry);
    _notifyChanged();
    return const [];
  }

  /// Replaces the entry with the same id if valid and not a duplicate of
  /// another entry's name. Returns issues.
  List<ContentIssue> update(CulturalEntry entry) {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index < 0) {
      return [ContentIssue.code(entry.id, 'notFound')];
    }
    final issues = CulturalContentValidator.validateEntry(entry);
    if (_hasDuplicateName(entry)) {
      issues.add(ContentIssue.code(entry.id, 'duplicateName'));
    }
    if (issues.isNotEmpty) return issues;
    _entries[index] = entry;
    _notifyChanged();
    return const [];
  }

  bool remove(String id) {
    final before = _entries.length;
    _entries.removeWhere((e) => e.id == id);
    final removed = _entries.length != before;
    if (removed) _notifyChanged();
    return removed;
  }

  /// All validation issues across the catalog (empty = fully publishable).
  List<ContentIssue> validate() =>
      CulturalContentValidator.validateCatalog(_entries);

  /// Number of entries that pass publishing validation.
  int get verifiedCount =>
      _entries.where(CulturalContentValidator.isVerified).length;

  // --- Query API (used by CulturalRepository) ---

  List<CulturalEntry> byCategory(String category) => category == 'All'
      ? entries
      : _entries.where((e) => e.category == category).toList();

  List<CulturalEntry> byRegion(String region) => _entries
      .where((e) => Regions.matches(region, Regions.regionForEntry(e)))
      .toList();

  List<CulturalEntry> bookmarked(Set<String> ids) =>
      _entries.where((e) => ids.contains(e.id)).toList();

  /// Combined search + category + region filtering.
  List<CulturalEntry> query({
    String search = '',
    String category = 'All',
    String region = Regions.all,
  }) {
    final q = search.trim().toLowerCase();
    return _entries.where((e) {
      if (category != 'All' && e.category != category) return false;
      if (!Regions.matches(region, Regions.regionForEntry(e))) return false;
      if (q.isEmpty) return true;
      final haystack = [
        e.name,
        e.region,
        Regions.regionForEntry(e),
        e.category,
        e.description,
        e.significance,
        e.historicalBackground ?? '',
        e.observedBy,
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  List<CulturalEntry> searchEntries(String text) => query(search: text);

  // --- Import / export for future content expansion ---

  /// Replaces the entire catalog contents (used when restoring persisted
  /// data). Does not validate — caller is responsible for trusted data.
  void replaceAll(List<CulturalEntry> entries) {
    _entries
      ..clear()
      ..addAll(entries);
    _notifyChanged();
  }

  /// Serialises {version, entries} â€” the stable interchange format.
  String exportJson() => const JsonEncoder.withIndent('  ').convert({
    'version': version,
    'entries': _entries.map((e) => e.toJson()).toList(),
  });

  /// Parses [json] (as produced by [exportJson]). Returns validation
  /// issues; the catalog is only replaced when the payload is fully valid.
  List<ContentIssue> importJson(String json) {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } catch (_) {
      return const [ContentIssue.code('json', 'jsonInvalid')];
    }
    if (decoded is! Map<String, dynamic>) {
      return const [ContentIssue.code('json', 'jsonObject')];
    }
    final rawEntries = decoded['entries'];
    if (rawEntries is! List) {
      return const [ContentIssue.code('entries', 'entriesList')];
    }
    final parsed = <CulturalEntry>[];
    for (final raw in rawEntries) {
      if (raw is! Map<String, dynamic>) {
        return const [ContentIssue.code('entries', 'entryObject')];
      }
      try {
        parsed.add(CulturalEntry.fromJson(raw));
      } catch (_) {
        return const [ContentIssue.code('entries', 'malformedEntry')];
      }
    }
    final issues = CulturalContentValidator.validateCatalog(parsed);
    if (issues.isNotEmpty) return issues;
    _entries
      ..clear()
      ..addAll(parsed);
    _notifyChanged();
    return const [];
  }
}
