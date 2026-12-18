import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode; // null - немає з'єднання

  const ApiException(this.message, [this.statusCode]);

  bool get isNetwork => statusCode == null;

  @override
  String toString() => message;
}

/// Запити до json-server
class ApiClient {
  final http.Client _client;
  String? token;

  ApiClient({http.Client? client, this.token})
      : _client = client ?? http.Client();

  Future<dynamic> send(String method, String path,
      [Map<String, dynamic>? body]) async {
    final request =
        http.Request(method, Uri.parse('${AppConfig.apiUrl}$path'));
    request.headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 8)),
      ).timeout(const Duration(seconds: 8));
    } catch (_) {
      throw const ApiException("Немає з'єднання з сервером");
    }

    dynamic data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      data = null;
    }
    if (response.statusCode >= 400) {
      final message = data is Map ? data['message'] as String? : null;
      throw ApiException(
          message ?? 'Помилка сервера (${response.statusCode})',
          response.statusCode);
    }
    return data;
  }
}
