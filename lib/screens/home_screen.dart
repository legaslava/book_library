import 'package:flutter/material.dart';

import 'library_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [SearchScreen(), LibraryScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Пошук'),
          NavigationDestination(
              icon: Icon(Icons.library_books), label: 'Моя бібліотека'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Профіль'),
        ],
      ),
    );
  }
}
