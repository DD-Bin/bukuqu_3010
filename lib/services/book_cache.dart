import 'dart:convert';

import 'package:bukuqu_3010/models/book.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract interface class BookCache {
  Future<void> save(String query, List<Book> books);

  Future<List<Book>?> load(String query);
}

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
        'data': jsonEncode(books.map((b) => b.toJson()).toList()),
        'saved_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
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
