import 'dart:convert';

import 'package:bukuqu_3010/models/book.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// BONUS (cache offline): menyimpan hasil API terakhir di SQLite, sehingga
/// daftar buku tetap tampil ketika tidak ada internet.
///
/// Kontrak dipisah dari implementasi (pola Modul 9 Langkah B.4), sehingga
/// test dapat memakai cache di memori.
abstract interface class BookCache {
  /// Menyimpan halaman pertama hasil pencarian [query].
  Future<void> save(String query, List<Book> books);

  /// Mengambil hasil tersimpan untuk [query], atau null bila belum pernah ada.
  Future<List<Book>?> load(String query);
}

/// Implementasi BookCache dengan SQLite.
/// Memakai file database sendiri (bukuqu_cache.db), terpisah dari daftar
/// Ingin Dibaca, sehingga versi database Ingin Dibaca tidak perlu dinaikkan.
class BookCacheDatabase implements BookCache {
  BookCacheDatabase({DatabaseFactory? factory, this.path})
      : _factory = factory ?? databaseFactorySqflitePlugin;

  static const _table = 'book_cache';

  final DatabaseFactory _factory;
  final String? path;
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dbPath =
        path ?? p.join(await _factory.getDatabasesPath(), 'bukuqu_cache.db');
    return _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        // Satu baris per kata kunci; data = daftar buku dalam bentuk JSON
        onCreate: (db, version) => db.execute('''
          CREATE TABLE $_table (
            query TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            saved_at INTEGER NOT NULL
          )
        '''),
      ),
    );
  }

  @override
  Future<void> save(String query, List<Book> books) async {
    final db = await _database;
    await db.insert(
      _table,
      {
        'query': query,
        // Book.toJson memakai key yang sama dengan API (Modul 9 Langkah B.2)
        'data': jsonEncode(books.map((b) => b.toJson()).toList()),
        'saved_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace, // kata kunci sama: timpa
    );
  }

  @override
  Future<List<Book>?> load(String query) async {
    final db = await _database;
    final rows = await db.query(
      _table,
      where: 'query = ?',
      whereArgs: [query],
    );
    if (rows.isEmpty) return null;
    final list = jsonDecode(rows.first['data'] as String) as List<dynamic>;
    return list
        .map((item) => Book.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
