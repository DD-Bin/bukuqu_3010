import 'package:bukuqu_3010/models/saved_book.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract interface class ReadingListStore {
  Future<List<SavedBook>> getAll();
  Future<void> insert(SavedBook item);
  Future<void> delete(String id);
}

class ReadingListDatabase implements ReadingListStore {
  ReadingListDatabase({DatabaseFactory? factory, this.path})
      : _factory = factory ?? databaseFactorySqflitePlugin;

  static const _table = 'reading_list';

  static const _version = 1;

  final DatabaseFactory _factory;
  final String? path;
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dbPath =
        path ?? p.join(await _factory.getDatabasesPath(), 'bukuqu.db');
    return _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        data TEXT NOT NULL,
        saved_at INTEGER NOT NULL
      )
    ''');
  }

  @override
  Future<List<SavedBook>> getAll() async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(SavedBook.fromMap).toList();
  }

  @override
  Future<void> insert(SavedBook item) async {
    final db = await _database;
    await db.insert(
      _table,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
