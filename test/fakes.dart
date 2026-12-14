import 'dart:async';

import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/models/saved_book.dart';
import 'package:bukuqu_3010/services/auth_service.dart';
import 'package:bukuqu_3010/services/book_cache.dart';
import 'package:bukuqu_3010/services/reading_list_database.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({String? signedInAs, this.password = 'rahasia123'})
      : _email = signedInAs;

  final String password;
  final _changes = StreamController<String?>.broadcast();
  String? _email;

  @override
  Stream<String?> authStateChanges() async* {
    yield _email;
    yield* _changes.stream;
  }

  @override
  String? get currentEmail => _email;

  void _set(String? email) {
    _email = email;
    _changes.add(email);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (password != this.password) {
      throw AuthException('Email atau password salah.');
    }
    _set(email);
  }

  @override
  Future<void> register(String email, String password) async => _set(email);

  @override
  Future<void> signOut() async => _set(null);
}

class MemoryReadingListStore implements ReadingListStore {
  final List<SavedBook> rows = [];

  @override
  Future<List<SavedBook>> getAll() async {
    return [...rows]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  @override
  Future<void> insert(SavedBook item) async {
    rows.removeWhere((s) => s.book.id == item.book.id);
    rows.add(item);
  }

  @override
  Future<void> delete(String id) async {
    rows.removeWhere((s) => s.book.id == id);
  }
}

class MemoryBookCache implements BookCache {
  final Map<String, List<Book>> saved = {};

  @override
  Future<void> save(String query, List<Book> books) async {
    saved[query] = [...books];
  }

  @override
  Future<List<Book>?> load(String query) async => saved[query];
}
