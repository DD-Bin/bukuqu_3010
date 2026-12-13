import 'package:bukuqu_3010/models/saved_book.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Kontrak penyimpanan daftar "ingin dibaca" (Create, Read, Delete).
/// ReadingListProvider hanya mengenal kontrak ini, bukan SQLite secara langsung,
/// sehingga saat pengujian dapat diganti penyimpanan di memori.
///
/// Sumber: Modul 9 Langkah B.4 (FavoriteStore dan FavoriteDatabase).
abstract interface class ReadingListStore {
  Future<List<SavedBook>> getAll();
  Future<void> insert(SavedBook item);
  Future<void> delete(String id);
}

/// Implementasi ReadingListStore dengan SQLite (package sqflite).
class ReadingListDatabase implements ReadingListStore {
  /// factory dan path dapat diganti dari luar, misalnya saat pengujian.
  ReadingListDatabase({DatabaseFactory? factory, this.path})
      : _factory = factory ?? databaseFactorySqflitePlugin;

  static const _table = 'reading_list';

  /// Naikkan angka ini setiap kali struktur tabel berubah (lalu isi onUpgrade).
  static const _version = 1;

  final DatabaseFactory _factory;
  final String? path; // null = file bukuqu.db di folder database aplikasi
  Database? _db;

  // Dibuka sekali saat pertama dibutuhkan, lalu dipakai ulang.
  // ??= artinya: isi _db hanya jika masih null.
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

  // Dipanggil sekali ketika file database belum ada (instalasi baru).
  // id buku dari Open Library berupa teks (misalnya "OL82563W"),
  // karena itu kolom id bertipe TEXT, berbeda dengan ResepKu (INTEGER).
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

  // READ: semua buku, yang terbaru disimpan di atas
  @override
  Future<List<SavedBook>> getAll() async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(SavedBook.fromMap).toList();
  }

  // CREATE: id yang sudah ada diganti, bukan error
  @override
  Future<void> insert(SavedBook item) async {
    final db = await _database;
    await db.insert(
      _table,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // DELETE: satu baris berdasarkan id.
  // Nilai dikirim lewat whereArgs (bukan digabung ke teks SQL)
  // agar aman dari tanda petik dan SQL injection.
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
