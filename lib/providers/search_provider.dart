import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/open_library_service.dart';

class SearchProvider extends ChangeNotifier {
  final OpenLibraryService service;

  SearchProvider(this.service);

  SearchType type = SearchType.all;
  List<Book> results = [];
  bool loading = false;
  bool fromCache = false;
  bool searched = false;
  String? error;
  int _requestId = 0;

  void setType(SearchType value) {
    type = value;
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) return;
    final id = ++_requestId;
    loading = true;
    searched = true;
    error = null;
    results = [];
    notifyListeners();
    try {
      final response = await service.search(query, type);
      if (id != _requestId) return; // відповідь на старий запит
      results = response.value;
      fromCache = response.fromCache;
    } catch (e) {
      if (id != _requestId) return;
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }
}
