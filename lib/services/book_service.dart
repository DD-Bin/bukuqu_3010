import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bukuqu_3010/models/book.dart';
import 'package:http/http.dart' as http;

class BookService {
  BookService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _baseUrl = 'https://openlibrary.org';
  static const _timeout = Duration(seconds: 15);

  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,edition_count,subject';

  static const _headers = {'User-Agent': 'BukuQu/1.0 (tugas kuliah Unand)'};

  Future<List<Book>> searchBooks(
    String query, {
    int page = 1,
    int limit = 20,
  }) async {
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

  Future<String?> fetchDescription(String id) async {
    final body = await _getJson(Uri.parse('$_baseUrl/works/$id.json'));
    final description = body['description'];
    if (description is String) return description;
    if (description is Map<String, dynamic>) {
      return description['value'] as String?;
    }
    return null;
  }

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
      throw BookServiceException('Tidak ada koneksi internet.');
    }
  }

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
