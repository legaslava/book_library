import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CacheEntry {
  final dynamic data;
  final DateTime savedAt;

  const CacheEntry(this.data, this.savedAt);

  bool isFresh(Duration ttl) => DateTime.now().difference(savedAt) < ttl;
}

/// JSON-кеш поверх shared_preferences
class CacheService {
  static const _indexKey = 'cache_index';
  static const maxItems = 50;

  final SharedPreferences prefs;

  CacheService(this.prefs);

  CacheEntry? read(String key) {
    final raw = prefs.getString('cache:$key');
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return CacheEntry(
          json['data'], DateTime.parse(json['savedAt'] as String));
    } catch (_) {
      return null;
    }
  }

  /// Кеш пошуку й деталей. Найстаріші записи видаляються.
  Future<void> write(String key, Object data) async {
    final index = prefs.getStringList(_indexKey) ?? <String>[];
    final keys = [...index.where((k) => k != key), key];
    while (keys.length > maxItems) {
      await prefs.remove('cache:${keys.removeAt(0)}');
    }
    await prefs.setStringList(_indexKey, keys);
    await _save(key, data);
  }

  /// Особиста бібліотека: зберігається окремо й не витісняється
  Future<void> writePermanent(String key, Object data) => _save(key, data);

  Future<void> _save(String key, Object data) => prefs.setString(
        'cache:$key',
        jsonEncode(
            {'savedAt': DateTime.now().toIso8601String(), 'data': data}),
      );

  /// Очищає лише кеш пошуку й деталей
  Future<void> clearSearch() async {
    for (final key in prefs.getStringList(_indexKey) ?? <String>[]) {
      await prefs.remove('cache:$key');
    }
    await prefs.remove(_indexKey);
  }
}
