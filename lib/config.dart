import 'package:flutter/foundation.dart';

class AppConfig {
  /// Власна адреса: flutter run --dart-define=API_URL=http://192.168.0.10:3000
  static const String _override = String.fromEnvironment('API_URL');

  static String get apiUrl {
    if (_override.isNotEmpty) return _override;
    // Android-емулятор бачить комп'ютер за адресою 10.0.2.2
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }
}
