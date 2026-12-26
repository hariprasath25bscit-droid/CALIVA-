import 'dart:convert';

import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/repositories/calendar_repository.dart';
import 'package:caliva/services/storage_service.dart';

/// [CalendarRepository] backed by a [LocalStorage] key-value store (JSON list).
/// Keeps an in-memory cache; every mutation is persisted immediately (offline-first).
class CalendarRepositoryImpl implements CalendarRepository {
  CalendarRepositoryImpl(this._storage);

  static const String storageKey = 'caliva.events.v1';

  final LocalStorage _storage;
  List<CalendarEvent>? _cache;

  Future<List<CalendarEvent>> _load() async {
    if (_cache != null) return _cache!;
    final raw = await _storage.read(storageKey);
    if (raw == null || raw.isEmpty) {
      _cache = [];
      return _cache!;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final events = <CalendarEvent>[];
      // Parse per entry so one corrupt/legacy record does not discard every
      // other saved plan item.
      for (final item in decoded) {
        try {
          events.add(CalendarEvent.fromJson(item as Map<String, dynamic>));
        } catch (_) {
          // Skip malformed entry.
        }
      }
      _cache = events..sort((a, b) => a.date.compareTo(b.date));
    } catch (_) {
      // Corrupt/legacy payload: start clean rather than crash the app.
      _cache = [];
    }
    return _cache!;
  }

  Future<void> _persist(List<CalendarEvent> events) async {
    final sorted = [...events]..sort((a, b) => a.date.compareTo(b.date));
    _cache = sorted;
    await _storage.write(
      storageKey,
      jsonEncode(sorted.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<List<CalendarEvent>> getAll() async =>
      List.unmodifiable(await _load());

  @override
  Future<void> add(CalendarEvent event) async {
    final events = await _load();
    await _persist([...events, event]);
  }

  @override
  Future<void> update(CalendarEvent event) async {
    final events = await _load();
    await _persist([for (final e in events) e.id == event.id ? event : e]);
  }

  @override
  Future<void> delete(String id) async {
    final events = await _load();
    await _persist(events.where((e) => e.id != id).toList());
  }
}
