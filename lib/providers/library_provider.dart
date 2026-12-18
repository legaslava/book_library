import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/library_entry.dart';
import '../services/api_client.dart';
import '../services/cache_service.dart';

class LibraryProvider extends ChangeNotifier {
  final ApiClient api;
  final CacheService cache;
  final String _cacheKey;
  final VoidCallback onUnauthorized;

  List<LibraryEntry> entries = [];
  bool loading = false;
  bool offline = false;
  String? error;
  bool _disposed = false;

  LibraryProvider({
    required this.api,
    required this.cache,
    required int userId,
    required this.onUnauthorized,
  }) : _cacheKey = 'library:$userId';

  LibraryEntry? findByKey(String bookKey) {
    for (final entry in entries) {
      if (entry.book.key == bookKey) return entry;
    }
    return null;
  }

  List<LibraryEntry> byStatus(ReadingStatus status) =>
      entries.where((e) => e.status == status).toList();

  Future<void> load() async {
    loading = true;
    error = null;
    final saved = cache.read(_cacheKey);
    if (saved != null) entries = _parse(saved.data as List);
    _notify();
    try {
      entries = _parse(await api.send('GET', '/mybooks') as List);
      offline = false;
      await _saveCache();
    } on ApiException catch (e) {
      _handle(e);
    }
    loading = false;
    _notify();
  }

  /// Повертає null у разі успіху або текст помилки
  Future<String?> add(Book book, ReadingStatus status,
          {String description = ''}) =>
      _change(() async {
        final data = await api.send('POST', '/mybooks', {
          'bookKey': book.key,
          'title': book.title,
          'author': book.author,
          'year': book.year,
          'coverId': book.coverId,
          'status': status.name,
          'rating': 0,
          'note': '',
          'description': description,
        });
        entries = [
          ...entries,
          LibraryEntry.fromJson(data as Map<String, dynamic>)
        ];
      });

  Future<String?> update(LibraryEntry entry,
          {ReadingStatus? status, int? rating, String? note}) =>
      _change(() async {
        final data = await api.send('PATCH', '/mybooks/${entry.id}', {
          if (status != null) 'status': status.name,
          if (rating != null) 'rating': rating,
          if (note != null) 'note': note,
        });
        final updated =
            LibraryEntry.fromJson(data as Map<String, dynamic>);
        entries = [
          for (final e in entries) e.id == updated.id ? updated : e
        ];
      });

  Future<String?> remove(LibraryEntry entry) => _change(() async {
        await api.send('DELETE', '/mybooks/${entry.id}');
        entries = entries.where((e) => e.id != entry.id).toList();
      });

  Future<String?> _change(Future<void> Function() action) async {
    try {
      await action();
      offline = false;
      error = null;
      await _saveCache();
      _notify();
      return null;
    } on ApiException catch (e) {
      _handle(e);
      _notify();
      return e.isNetwork
          ? "Немає з'єднання. Offline доступний лише перегляд."
          : e.message;
    }
  }

  void _handle(ApiException e) {
    if (e.statusCode == 401) {
      onUnauthorized();
    } else if (e.isNetwork) {
      offline = true;
    } else {
      error = e.message;
    }
  }

  List<LibraryEntry> _parse(List data) => data
      .map((j) => LibraryEntry.fromJson(j as Map<String, dynamic>))
      .toList();

  Future<void> _saveCache() => cache.writePermanent(
      _cacheKey, entries.map((e) => e.toJson()).toList());

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
