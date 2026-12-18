import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';
import 'api_client.dart';
import 'cache_service.dart';

enum SearchType {
  all('q', 'Усе'),
  title('title', 'Назва'),
  author('author', 'Автор');

  final String param;
  final String label;
  const SearchType(this.param, this.label);
}

class Cached<T> {
  final T value;
  final bool fromCache;

  const Cached(this.value, {required this.fromCache});
}

class BookDetails {
  final String description;
  final int? coverId;

  const BookDetails({this.description = '', this.coverId});
}

class OpenLibraryService {
  static const _host = 'openlibrary.org';

  final CacheService cache;
  final http.Client _client;

  OpenLibraryService(this.cache, {http.Client? client})
      : _client = client ?? http.Client();

  Future<Cached<List<Book>>> search(String query, SearchType type) async {
    final normalized = query.trim().toLowerCase();
    final result = await _cached(
      'search:${type.name}:$normalized',
      Uri.https(_host, '/search.json', {
        type.param: normalized,
        'fields': 'key,title,author_name,first_publish_year,cover_i',
        'limit': '30',
      }),
      const Duration(hours: 1),
    );
    final docs = (result.value['docs'] as List?) ?? const [];
    return Cached(
      docs.map((d) => Book.fromSearch(d as Map<String, dynamic>)).toList(),
      fromCache: result.fromCache,
    );
  }

  Future<BookDetails> details(String bookKey) async {
    final result = await _cached(
      'details:$bookKey',
      Uri.https(_host, '$bookKey.json'),
      const Duration(days: 1),
    );
    return parseDetails(result.value);
  }

  static BookDetails parseDetails(Map<String, dynamic> json) {
    // description буває рядком або об'єктом {type, value}
    final raw = json['description'];
    final description = raw is String
        ? raw
        : raw is Map
            ? raw['value']?.toString() ?? ''
            : '';
    final covers = ((json['covers'] as List?) ?? const [])
        .whereType<int>()
        .where((id) => id > 0);
    return BookDetails(
      description: description,
      coverId: covers.isEmpty ? null : covers.first,
    );
  }

  /// Свіжий кеш -> мережа -> застарілий кеш, якщо мережа недоступна
  Future<Cached<Map<String, dynamic>>> _cached(
      String key, Uri uri, Duration ttl) async {
    final saved = cache.read(key);
    if (saved != null && saved.isFresh(ttl)) {
      return Cached(saved.data as Map<String, dynamic>, fromCache: true);
    }
    final Map<String, dynamic> data;
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw ApiException(
            'Open Library: помилка ${response.statusCode}',
            response.statusCode);
      }
      data = jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } catch (e) {
      if (saved != null) {
        return Cached(saved.data as Map<String, dynamic>, fromCache: true);
      }
      if (e is ApiException) rethrow;
      throw const ApiException('Не вдалося отримати дані з Open Library');
    }
    await cache.write(key, data);
    return Cached(data, fromCache: false);
  }
}
