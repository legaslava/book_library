import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/search_provider.dart';
import '../services/open_library_service.dart';
import '../widgets/book_cover.dart';
import 'book_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    context.read<SearchProvider>().search(_query.text);
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Пошук книг')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Назва або автор (краще англійською)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                    onPressed: _search, icon: const Icon(Icons.search)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final type in SearchType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: search.type == type,
                    onSelected: (_) {
                      search.setType(type);
                      if (_query.text.trim().isNotEmpty) _search();
                    },
                  ),
              ],
            ),
          ),
          if (search.fromCache && search.results.isNotEmpty)
            const Text('Результати з кешу'),
          Expanded(child: _results(search)),
        ],
      ),
    );
  }

  Widget _results(SearchProvider search) {
    if (search.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (search.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(search.error!, textAlign: TextAlign.center),
            TextButton(onPressed: _search, child: const Text('Повторити')),
          ],
        ),
      );
    }
    if (search.results.isEmpty) {
      return Center(
          child: Text(search.searched
              ? 'Нічого не знайдено'
              : 'Введіть запит для пошуку'));
    }
    return ListView.builder(
      itemCount: search.results.length,
      itemBuilder: (context, i) {
        final book = search.results[i];
        return ListTile(
          leading: BookCover(url: book.coverUrl('S'), width: 40, height: 56),
          title: Text(book.title,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            [book.author, if (book.year != null) '${book.year}']
                .join(' • '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BookDetailsScreen(book: book)),
          ),
        );
      },
    );
  }
}
