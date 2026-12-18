import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/library_provider.dart';
import 'providers/search_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/cache_service.dart';
import 'services/open_library_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(BookLibraryApp(prefs: prefs));
}

class BookLibraryApp extends StatelessWidget {
  final SharedPreferences prefs;

  const BookLibraryApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => CacheService(prefs)),
        Provider(
            create: (c) => OpenLibraryService(c.read<CacheService>())),
        ChangeNotifierProvider(create: (_) => AuthProvider(prefs)),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final session = auth.session;
          if (session == null) {
            return _app(const ValueKey('guest'), const LoginScreen());
          }
          // Провайдери користувача створюються наново для кожної сесії
          return MultiProvider(
            key: ValueKey(session.token),
            providers: [
              ChangeNotifierProvider(
                create: (c) => LibraryProvider(
                  api: ApiClient(token: session.token),
                  cache: c.read<CacheService>(),
                  userId: session.userId,
                  onUnauthorized: auth.logout,
                )..load(),
              ),
              ChangeNotifierProvider(
                create: (c) =>
                    SearchProvider(c.read<OpenLibraryService>()),
              ),
            ],
            child: _app(ValueKey(session.token), const HomeScreen()),
          );
        },
      ),
    );
  }

  Widget _app(Key key, Widget home) => MaterialApp(
        key: key,
        title: 'Моя бібліотека',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: home,
      );
}
