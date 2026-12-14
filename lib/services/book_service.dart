import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bukuqu_3010/models/book.dart';
import 'package:http/http.dart' as http;

/// Semua komunikasi BukuQu dengan Open Library ada di class ini.
/// Widget tidak memanggil http secara langsung.
///
/// Struktur class diadaptasi dari Modul 8 Langkah B.1 (RecipeService):
/// client dapat diganti dari luar, ada timeout, dan statusCode diperiksa.
class BookService {
  BookService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _baseUrl = 'https://openlibrary.org';
  static const _timeout = Duration(seconds: 15);

  /// Hanya field ini yang diminta dari server agar respons lebih kecil.
  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,edition_count,subject';

  /// Open Library meminta aplikasi mengirim User-Agent yang jelas.
  static const _headers = {'User-Agent': 'BukuQu/1.0 (tugas kuliah Unand)'};

  /// GET /search.json?q=...&page=... — mencari buku berdasarkan kata kunci.
  /// [page] dimulai dari 1. Setiap halaman berisi paling banyak [limit] buku
  /// (BONUS paginasi: halaman berikutnya dimuat saat daftar digulir ke bawah).
  Future<List<Book>> searchBooks(
    String query, {
    int page = 1,
    int limit = 20,
  }) async {
    // replace(queryParameters: ...) meng-encode spasi dan karakter khusus
    // dengan benar (saran Latihan 1 Modul 8).
    final uri = Uri.parse('$_baseUrl/search.json').replace(
      queryParameters: {
        'q': query,
        'fields': _fields,
        'limit': '$limit',
        'page': '$page',
      },
    );
    final body = await _getJson(uri);
    final docs = body['docs'] as List<dynamic>? ?? const [];
    return docs
        .map((item) => Book.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// GET /works/{id}.json — mengambil deskripsi satu buku untuk halaman detail.
  /// Mengembalikan null bila buku tidak punya deskripsi.
  Future<String?> fetchDescription(String id) async {
    final body = await _getJson(Uri.parse('$_baseUrl/works/$id.json'));
    final description = body['description'];
    // Di Open Library, description kadang berupa String biasa,
    // kadang berupa objek {"type": "...", "value": "..."}.
    if (description is String) return description;
    if (description is Map<String, dynamic>) {
      return description['value'] as String?;
    }
    return null;
  }

  /// Request GET bersama: timeout, cek status, lalu decode JSON.
  /// Error teknis diubah menjadi BookServiceException dengan pesan yang
  /// dimengerti pengguna, lalu ditampilkan oleh FutureBuilder (error state).
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response =
          await _client.get(uri, headers: _headers).timeout(_timeout);
      _checkStatus(response);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw BookServiceException('Server terlalu lama merespons. Coba lagi.');
    } on SocketException {
      throw BookServiceException('Tidak ada koneksi internet.');
    } on http.ClientException {
      // Package http membungkus kegagalan jaringan menjadi ClientException
      throw BookServiceException('Tidak ada koneksi internet.');
    }
  }

  /// Status 2xx berarti berhasil. Selain itu, lempar exception
  /// agar FutureBuilder masuk ke error state. (Modul 8 Langkah B.1)
  void _checkStatus(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BookServiceException(
        'Server menjawab dengan status ${response.statusCode}.',
      );
    }
  }

  void close() => _client.close();
}

class BookServiceException implements Exception {
  BookServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
