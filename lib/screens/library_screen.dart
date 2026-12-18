import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/library_entry.dart';
import '../providers/library_provider.dart';
import '../widgets/book_cover.dart';
import '../widgets/rating_stars.dart';
import 'book_details_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    return DefaultTabController(
      length: ReadingStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Моя бібліотека'),
          actions: [
            IconButton(
              tooltip: 'Оновити',
              onPressed: library.loading ? null : library.load,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            tabs: [
              for (final s in ReadingStatus.values)
                Tab(text: '${s.label} (${library.byStatus(s).length})'),
            ],
          ),
        ),
        body: Column(
          children: [
            if (library.loading) const LinearProgressIndicator(),
            if (library.offline)
              const ListTile(
                leading: Icon(Icons.cloud_off),
                title: Text('Offline: показано збережену копію'),
              ),
            if (library.error != null)
              ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(library.error!),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final status in ReadingStatus.values)
                    _list(context, library, status),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(
      BuildContext context, LibraryProvider library, ReadingStatus status) {
    final items = library.byStatus(status);
    if (items.isEmpty) {
      return const Center(child: Text('Тут поки що немає книг'));
    }
    return RefreshIndicator(
      onRefresh: library.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final entry = items[i];
          return ListTile(
            leading: BookCover(
                url: entry.book.coverUrl('S'), width: 40, height: 56),
            title: Text(entry.book.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.book.author),
                RatingStars(rating: entry.rating, size: 18),
                if (entry.note.isNotEmpty)
                  Text(entry.note,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
            trailing: IconButton(
              tooltip: 'Видалити',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final error = await library.remove(entry);
                messenger.showSnackBar(SnackBar(
                    content: Text(error ?? 'Книгу видалено')));
              },
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BookDetailsScreen(book: entry.book)),
            ),
          );
        },
      ),
    );
  }
}
