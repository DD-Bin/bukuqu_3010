import 'dart:collection';

import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/models/saved_book.dart';
import 'package:bukuqu_3010/services/reading_list_database.dart';
import 'package:flutter/foundation.dart';

class ReadingListProvider extends ChangeNotifier {
  ReadingListProvider(this._store);

  final ReadingListStore _store;
  List<SavedBook> _items = [];

  UnmodifiableListView<SavedBook> get items => UnmodifiableListView(_items);

  int get count => _items.length;

  bool contains(Book book) => _items.any((s) => s.book.id == book.id);

  Future<void> load() async {
    _items = await _store.getAll();
    notifyListeners();
  }

  Future<void> toggle(Book book) async {
    if (contains(book)) {
      _items.removeWhere((s) => s.book.id == book.id);
      notifyListeners();
      await _store.delete(book.id);
    } else {
      final item = SavedBook(book: book, savedAt: DateTime.now());
      _items.insert(0, item);
      notifyListeners();
      await _store.insert(item);
    }
  }
}
