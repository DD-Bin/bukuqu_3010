import 'dart:convert';

import 'package:bukuqu_3010/models/book.dart';

/// Satu buku di daftar "ingin dibaca" beserta waktu disimpan.
/// Sumber: Modul 9 Langkah B.3 (model Favorite), Recipe diganti Book.
class SavedBook {
  const SavedBook({required this.book, required this.savedAt});

  final Book book;
  final DateTime savedAt;

  /// Objek -> satu baris tabel. Key Map = nama kolom.
  Map<String, Object?> toMap() {
    return {
      'id': book.id,
      'title': book.title,
      'data': jsonEncode(book.toJson()), // seluruh data buku sebagai teks JSON
      // SQLite tidak punya tipe tanggal: simpan sebagai milidetik
      'saved_at': savedAt.millisecondsSinceEpoch,
    };
  }

  /// Satu baris tabel -> objek. Kebalikan toMap.
  factory SavedBook.fromMap(Map<String, Object?> map) {
    final json = jsonDecode(map['data'] as String);
    return SavedBook(
      book: Book.fromJson(json as Map<String, dynamic>),
      savedAt: DateTime.fromMillisecondsSinceEpoch(map['saved_at'] as int),
    );
  }
}
