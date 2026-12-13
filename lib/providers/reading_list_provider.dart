import 'package:bukuqu_3010/models/book.dart';
import 'package:flutter/foundation.dart';

/// State bersama: daftar buku "ingin dibaca".
/// Dipakai di daftar buku, halaman detail, badge AppBar, dan halaman
/// Ingin Dibaca, sehingga harus disimpan di atas (Provider), bukan setState.
///
/// Sumber: Modul 6 Langkah C.1 (FavoriteProvider), Recipe diganti Book.
class ReadingListProvider extends ChangeNotifier {
  final List<Book> _items = [];

  // Dari luar hanya boleh dibaca, tidak boleh diubah langsung
  List<Book> get items => List.unmodifiable(_items);

  int get count => _items.length;

  /// Dibandingkan berdasarkan id, bukan objeknya, karena objek Book
  /// dibuat ulang dari JSON setiap kali data dimuat dari API.
  bool contains(Book book) => _items.any((b) => b.id == book.id);

  void toggle(Book book) {
    if (contains(book)) {
      _items.removeWhere((b) => b.id == book.id);
    } else {
      _items.add(book);
    }
    notifyListeners(); // beri tahu semua widget yang "mendengarkan"
  }
}
