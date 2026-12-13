import 'dart:collection';

import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/models/saved_book.dart';
import 'package:bukuqu_3010/services/reading_list_database.dart';
import 'package:flutter/foundation.dart';

/// State bersama: daftar buku "ingin dibaca".
/// Isinya disimpan di memori agar widget dapat membacanya tanpa await,
/// dan setiap perubahan ditulis ke ReadingListStore (SQLite).
///
/// Sumber: Modul 6 Langkah C.1, lalu Modul 9 Langkah B.5
/// (FavoriteProvider yang memakai database).
class ReadingListProvider extends ChangeNotifier {
  ReadingListProvider(this._store);

  final ReadingListStore _store;
  List<SavedBook> _items = [];

  // Tampilan baca-saja: widget tidak dapat mengubah isi list secara langsung
  UnmodifiableListView<SavedBook> get items => UnmodifiableListView(_items);

  int get count => _items.length;

  /// Dibandingkan berdasarkan id, bukan objeknya, karena objek Book
  /// dibuat ulang dari JSON setiap kali data dimuat dari API.
  bool contains(Book book) => _items.any((s) => s.book.id == book.id);

  /// Mengisi memori dari database saat aplikasi dibuka.
  Future<void> load() async {
    _items = await _store.getAll();
    notifyListeners();
  }

  Future<void> toggle(Book book) async {
    if (contains(book)) {
      _items.removeWhere((s) => s.book.id == book.id);
      notifyListeners(); // tampilan berubah lebih dulu
      await _store.delete(book.id); // lalu ditulis ke database
    } else {
      final item = SavedBook(book: book, savedAt: DateTime.now());
      _items.insert(0, item); // terbaru di atas, sama dengan urutan query
      notifyListeners();
      await _store.insert(item);
    }
  }
}
