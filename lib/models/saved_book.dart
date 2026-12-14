import 'dart:convert';

import 'package:bukuqu_3010/models/book.dart';

class SavedBook {
  const SavedBook({required this.book, required this.savedAt});

  final Book book;
  final DateTime savedAt;

  Map<String, Object?> toMap() {
    return {
      'id': book.id,
      'title': book.title,
      'data': jsonEncode(book.toJson()),
      'saved_at': savedAt.millisecondsSinceEpoch,
    };
  }

  factory SavedBook.fromMap(Map<String, Object?> map) {
    final json = jsonDecode(map['data'] as String);
    return SavedBook(
      book: Book.fromJson(json as Map<String, dynamic>),
      savedAt: DateTime.fromMillisecondsSinceEpoch(map['saved_at'] as int),
    );
  }
}
