import 'package:book_library/main.dart';
import 'package:book_library/models/book.dart';
import 'package:book_library/services/open_library_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('без сесії відкривається екран входу', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(BookLibraryApp(prefs: prefs));
    expect(find.text('Вхід'), findsOneWidget);
    expect(find.text('Увійти'), findsOneWidget);
  });

  test('Book.fromSearch обробляє відсутні поля', () {
    final book = Book.fromSearch({'key': '/works/OL1W'});
    expect(book.author, 'Невідомий автор');
    expect(book.coverUrl(), isNull);
  });

  test('опис у форматі об\'єкта та некоректні обкладинки', () {
    final details = OpenLibraryService.parseDetails({
      'description': {'type': '/type/text', 'value': 'Text'},
      'covers': [-1, 42],
    });
    expect(details.description, 'Text');
    expect(details.coverId, 42);
  });
}
