import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_client.dart';

class Session {
  final String token;
  final int userId;
  final String name;
  final String email;

  const Session({
    required this.token,
    required this.userId,
    required this.name,
    required this.email,
  });

  /// Формат відповіді /login та /register
  factory Session.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return Session(
      token: json['token'] as String,
      userId: (user['id'] as num).toInt(),
      name: user['name'] as String,
      email: user['email'] as String,
    );
  }
}

class AuthProvider extends ChangeNotifier {
  static const _key = 'session';

  final SharedPreferences prefs;
  final ApiClient api;
  Session? session;
  bool loading = false;
  String? error;

  AuthProvider(this.prefs, {ApiClient? api}) : api = api ?? ApiClient() {
    // Збережена сесія дозволяє відкрити бібліотеку без мережі
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        session = Session.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        prefs.remove(_key);
      }
    }
  }

  Future<void> login(String email, String password) =>
      _authorize('/login', {'email': email, 'password': password});

  Future<void> register(String name, String email, String password) =>
      _authorize('/register',
          {'name': name, 'email': email, 'password': password});

  Future<void> _authorize(String path, Map<String, dynamic> body) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data =
          await api.send('POST', path, body) as Map<String, dynamic>;
      final newSession = Session.fromJson(data);
      await prefs.setString(_key, jsonEncode(data));
      session = newSession;
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Некоректна відповідь сервера';
    }
    loading = false;
    notifyListeners();
  }

  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await prefs.remove(_key);
    session = null;
    notifyListeners();
  }
}
