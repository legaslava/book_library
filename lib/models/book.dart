class Book {
  final String key; // наприклад /works/OL45883W
  final String title;
  final String author;
  final int? year;
  final int? coverId;

  const Book({
    required this.key,
    required this.title,
    required this.author,
    this.year,
    this.coverId,
  });

  /// Елемент відповіді GET /search.json
  factory Book.fromSearch(Map<String, dynamic> json) {
    final authors = (json['author_name'] as List?)?.join(', ');
    return Book(
      key: json['key'] as String,
      title: json['title'] as String? ?? 'Без назви',
      author: authors ?? 'Невідомий автор',
      year: (json['first_publish_year'] as num?)?.toInt(),
      coverId: (json['cover_i'] as num?)?.toInt(),
    );
  }

  factory Book.fromJson(Map<String, dynamic> json) => Book(
        key: json['key'] as String,
        title: json['title'] as String,
        author: json['author'] as String,
        year: (json['year'] as num?)?.toInt(),
        coverId: (json['coverId'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'title': title,
        'author': author,
        'year': year,
        'coverId': coverId,
      };

  String? coverUrl([String size = 'M']) => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';
}
