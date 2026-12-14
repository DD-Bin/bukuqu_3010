// Unit test ReadingListProvider dengan penyimpanan di memori (tanpa SQLite).
// Pola diadaptasi dari Modul 9 Bagian D.
import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  const book = Book(id: 'OL1W', title: 'Buku Uji', authors: [], editionCount: 1);

  test('toggle menambah lalu menghapus, dan ikut tersimpan di store',
      () async {
    final store = MemoryReadingListStore();
    final provider = ReadingListProvider(store);
    var notified = 0;
    provider.addListener(() => notified++);

    await provider.toggle(book);
    expect(provider.contains(book), isTrue);
    expect(provider.count, 1);
    expect(store.rows.length, 1); // ditulis ke penyimpanan

    await provider.toggle(book);
    expect(provider.contains(book), isFalse);
    expect(store.rows, isEmpty);
    expect(notified, 2); // setiap perubahan memanggil notifyListeners
  });

  test('load membaca isi penyimpanan saat aplikasi dibuka', () async {
    final store = MemoryReadingListStore();
    await ReadingListProvider(store).toggle(book);

    // Provider baru = aplikasi dibuka ulang
    final reopened = ReadingListProvider(store);
    await reopened.load();

    expect(reopened.contains(book), isTrue);
  });
}
