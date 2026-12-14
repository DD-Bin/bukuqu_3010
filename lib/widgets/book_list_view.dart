import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/widgets/book_tile.dart';
import 'package:flutter/material.dart';

/// Daftar buku dalam bentuk list (ListView.builder, Modul 7).
/// Satu baris tambahan di akhir untuk keterangan paginasi.
class BookListView extends StatelessWidget {
  const BookListView({
    super.key,
    required this.books,
    required this.controller,
    required this.hasMore,
  });

  final List<Book> books;
  final ScrollController controller; // dibaca HomePage untuk paginasi
  final bool hasMore; // false = semua buku sudah dimuat

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      itemCount: books.length + 1,
      itemBuilder: (context, index) {
        if (index == books.length) {
          // Akhir daftar: ruang kosong selama masih ada halaman berikutnya
          if (hasMore) return const SizedBox(height: 48);
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Semua buku sudah ditampilkan',
              textAlign: TextAlign.center,
            ),
          );
        }
        // BONUS (responsif): di layar lebar daftar dibatasi 720 dp di tengah
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BookTile(book: books[index]),
          ),
        );
      },
    );
  }
}
