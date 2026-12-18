import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/library_entry.dart';
import '../providers/library_provider.dart';
import 'rating_stars.dart';

/// Статус, оцінка, нотатка та видалення книги з бібліотеки
class EntryEditor extends StatefulWidget {
  final LibraryEntry entry;

  const EntryEditor({super.key, required this.entry});

  @override
  State<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<EntryEditor> {
  late final _note = TextEditingController(text: widget.entry.note);
  late ReadingStatus _status = widget.entry.status;
  late int _rating = widget.entry.rating;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action, String success) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final error = await action();
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(error ?? success)));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryProvider>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final s in ReadingStatus.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            RatingStars(
              rating: _rating,
              onChanged: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                  labelText: 'Нотатка', border: OutlineInputBorder()),
            ),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _run(
                            () => library.update(widget.entry,
                                status: _status,
                                rating: _rating,
                                note: _note.text.trim()),
                            'Збережено',
                          ),
                  child: const Text('Зберегти'),
                ),
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() => library.remove(widget.entry),
                          'Книгу видалено'),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Видалити'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
