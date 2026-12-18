import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/library_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/library_provider.dart';
import '../services/cache_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthProvider>().session;
    final library = context.watch<LibraryProvider>();
    final rated = library.entries.where((e) => e.rating > 0).toList();
    final average = rated.isEmpty
        ? '—'
        : (rated.fold<int>(0, (sum, e) => sum + e.rating) / rated.length)
            .toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
          const SizedBox(height: 12),
          Text(session?.name ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge),
          Text(session?.email ?? '', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          for (final s in ReadingStatus.values)
            ListTile(
              title: Text(s.label),
              trailing: Text('${library.byStatus(s).length}'),
            ),
          ListTile(
              title: const Text('Середня оцінка'), trailing: Text(average)),
          const Divider(),
          OutlinedButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await context.read<CacheService>().clearSearch();
              messenger.showSnackBar(
                  const SnackBar(content: Text('Кеш пошуку очищено')));
            },
            icon: const Icon(Icons.cleaning_services),
            label: const Text('Очистити кеш пошуку'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: context.read<AuthProvider>().logout,
            icon: const Icon(Icons.logout),
            label: const Text('Вийти'),
          ),
        ],
      ),
    );
  }
}
