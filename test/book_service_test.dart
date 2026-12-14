// Unit test BookService memakai MockClient (tanpa internet).
// Pola MockClient diadaptasi dari Modul 8 Latihan 3 dan Modul 9 Bagian D.
import 'dart:convert';

import 'package:bukuqu_3010/services/book_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('searchBooks mengirim query yang benar dan membaca docs', () async {
    late Uri requested;
    final client = MockClient((request) async {
      requested = request.url; // simpan URL untuk diperiksa
      return http.Response(
        jsonEncode({
          'numFound': 2,
          'docs': [
            {'key': '/works/OL1W', 'title': 'Buku Satu'},
            {'key': '/works/OL2W', 'title': 'Buku Dua'},
          ],
        }),
        200,
      );
    });

    final books = await BookService(client: client).searchBooks('fiksi');

    expect(requested.path, '/search.json');
    expect(requested.queryParameters['q'], 'fiksi');
    expect(requested.queryParameters['limit'], '20');
    expect(requested.queryParameters['page'], '1'); // halaman pertama
    expect(books.map((b) => b.title), ['Buku Satu', 'Buku Dua']);
  });

  test('status selain 2xx dilempar sebagai BookServiceException', () async {
    final client = MockClient((request) async => http.Response('error', 500));

    // expectLater + await: menunggu Future selesai dengan error
    await expectLater(
      BookService(client: client).searchBooks('apa saja'),
      throwsA(isA<BookServiceException>()),
    );
  });

  test('fetchDescription membaca deskripsi berbentuk String atau Map',
      () async {
    final client = MockClient((request) async {
      // OL1W: description berupa String, OL2W: berupa objek {value: ...}
      final body = request.url.path.contains('OL1W')
          ? {'description': 'Deskripsi biasa'}
          : {
              'description': {'type': '/type/text', 'value': 'Deskripsi objek'},
            };
      return http.Response(jsonEncode(body), 200);
    });
    final service = BookService(client: client);

    expect(await service.fetchDescription('OL1W'), 'Deskripsi biasa');
    expect(await service.fetchDescription('OL2W'), 'Deskripsi objek');
  });
}
