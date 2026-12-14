// Unit test model Book: membaca JSON dari Open Library.
// Pola test fromJson mengikuti Modul 8 Latihan 3.
import 'package:bukuqu_3010/models/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson membaca semua field dari respons search.json', () {
    final book = Book.fromJson({
      'key': '/works/OL82563W',
      'title': 'Laskar Pelangi',
      'author_name': ['Andrea Hirata'],
      'first_publish_year': 2005,
      'cover_i': 12345,
      'edition_count': 7,
      'subject': ['Fiction', 'Indonesia'],
    });

    expect(book.id, 'OL82563W'); // awalan "/works/" dibuang
    expect(book.title, 'Laskar Pelangi');
    expect(book.authorText, 'Andrea Hirata');
    expect(book.yearText, '2005');
    expect(book.editionCount, 7);
    expect(book.subjects, ['Fiction', 'Indonesia']);
    expect(
      book.coverUrl(size: 'S'),
      'https://covers.openlibrary.org/b/id/12345-S.jpg',
    );
  });

  test('field yang tidak ada diberi nilai bawaan, tidak crash', () {
    final book = Book.fromJson({'key': '/works/OL1W'});

    expect(book.title, 'Tanpa judul');
    expect(book.authorText, 'Penulis tidak diketahui');
    expect(book.yearText, '-');
    expect(book.editionCount, 0);
    expect(book.coverUrl(), ''); // tanpa sampul -> placeholder
  });

  test('toJson lalu fromJson menghasilkan buku yang sama', () {
    const original = Book(
      id: 'OL2W',
      title: 'Bumi Manusia',
      authors: ['Pramoedya Ananta Toer'],
      editionCount: 3,
      firstPublishYear: 1980,
      coverId: 99,
    );
    final copy = Book.fromJson(original.toJson());

    expect(copy.id, original.id);
    expect(copy.title, original.title);
    expect(copy.authors, original.authors);
    expect(copy.firstPublishYear, original.firstPublishYear);
    expect(copy.coverId, original.coverId);
  });
}
