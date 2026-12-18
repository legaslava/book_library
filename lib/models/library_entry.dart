import 'book.dart';

enum ReadingStatus {
  read('Прочитані'),
  want('Хочу прочитати');

  final String label;
  const ReadingStatus(this.label);
}

/// Запис колекції json-server /mybooks
class LibraryEntry {
  final int id;
  final Book book;
  final ReadingStatus status;
  final int rating; // 0 - без оцінки
  final String note;
  final String description;

  const LibraryEntry({
    required this.id,
    required this.book,
    required this.status,
    this.rating = 0,
    this.note = '',
    this.description = '',
  });

  factory LibraryEntry.fromJson(Map<String, dynamic> json) => LibraryEntry(
        id: (json['id'] as num).toInt(),
        book: Book(
          key: json['bookKey'] as String,
          title: json['title'] as String,
          author: json['author'] as String? ?? '',
          year: (json['year'] as num?)?.toInt(),
          coverId: (json['coverId'] as num?)?.toInt(),
        ),
        status: ReadingStatus.values.byName(json['status'] as String),
        rating: (json['rating'] as num?)?.toInt() ?? 0,
        note: json['note'] as String? ?? '',
        description: json['description'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookKey': book.key,
        'title': book.title,
        'author': book.author,
        'year': book.year,
        'coverId': book.coverId,
        'status': status.name,
        'rating': rating,
        'note': note,
        'description': description,
      };
}
