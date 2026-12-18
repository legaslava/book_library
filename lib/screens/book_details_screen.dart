import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/library_entry.dart';
import '../providers/library_provider.dart';
import '../services/open_library_service.dart';
import '../widgets/book_cover.dart';
import '../widgets/entry_editor.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;

  const BookDetailsScreen({super.key, required this.book});

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late final Future<BookDetails> _details;
  String _description = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _details = context
        .read<OpenLibraryService>()
        .details(widget.book.key)
        .then((d) {
      _description = d.description;
      return d;
    });
  }

  Future<void> _add() async {
    final library = context.read<LibraryProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final status = await showModalBottomSheet<ReadingStatus>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in ReadingStatus.values)
              ListTile(
                leading: Icon(s == ReadingStatus.read
                    ? Icons.check_circle_outline
                    : Icons.bookmark_border),
                title: Text(s.label),
                onTap: () => Navigator.pop(sheet, s),
              ),
          ],
        ),
      ),
    );
    if (status == null || !mounted) return;
    setState(() => _busy = true);
    final error =
        await library.add(widget.book, status, description: _description);
    if (!mounted) return;
    setState(() => _busy = false);
    messenger.showSnackBar(
        SnackBar(content: Text(error ?? 'Додано до бібліотеки')));
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final entry = context.watch<LibraryProvider>().findByKey(book.key);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Деталі книги')),
      body: FutureBuilder<BookDetails>(
        future: _details,
        builder: (context, snapshot) {
          final coverId = book.coverId ?? snapshot.data?.coverId;
          var description = snapshot.data?.description ?? '';
          // Offline: опис зі збереженої бібліотеки
          if (description.isEmpty) description = entry?.description ?? '';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: BookCover(
                  url: coverId == null
                      ? null
                      : 'https://covers.openlibrary.org/b/id/$coverId-L.jpg',
                  width: 180,
                  height: 270,
                ),
              ),
              const SizedBox(height: 16),
              Text(book.title, style: text.headlineSmall),
              const SizedBox(height: 4),
              Text('Автор: ${book.author}'),
              Text('Рік першої публікації: ${book.year ?? 'невідомо'}'),
              const SizedBox(height: 16),
              if (entry == null)
                FilledButton.icon(
                  // Чекаємо на опис, щоб зберегти його для offline
                  onPressed: _busy ||
                          snapshot.connectionState == ConnectionState.waiting
                      ? null
                      : _add,
                  icon: const Icon(Icons.add),
                  label: const Text('Додати до бібліотеки'),
                )
              else
                EntryEditor(key: ValueKey(entry.id), entry: entry),
              const SizedBox(height: 16),
              Text('Опис', style: text.titleMedium),
              const SizedBox(height: 8),
              if (snapshot.connectionState == ConnectionState.waiting &&
                  description.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (description.isNotEmpty)
                Text(description)
              else
                Text(snapshot.hasError
                    ? 'Не вдалося завантажити опис'
                    : 'Опис відсутній'),
            ],
          );
        },
      ),
    );
  }
}
