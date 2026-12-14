import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/widgets/book_grid_card.dart';
import 'package:flutter/material.dart';

/// Daftar buku dalam bentuk grid (GridView.builder, Modul 7 Langkah C.2).
/// BONUS (responsif): jumlah kolom mengikuti lebar layar memakai
/// LayoutBuilder, jadi di tablet atau mode landscape kolomnya bertambah.
class BookGridView extends StatelessWidget {
  const BookGridView({
    super.key,
    required this.books,
    required this.controller,
  });

  final List<Book> books;
  final ScrollController controller; // dibaca HomePage untuk paginasi

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Satu kartu kira-kira selebar 180 dp: HP potret 2 kolom,
        // HP landscape 3 sampai 4 kolom, tablet lebih banyak (maksimal 6).
        final columns =
            (constraints.maxWidth / 180).floor().clamp(2, 6).toInt();
        return GridView.builder(
          controller: controller,
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            // lebar : tinggi. Sampul buku tinggi (2 : 3) ditambah dua baris teks.
            childAspectRatio: 0.55,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) => BookGridCard(book: books[index]),
        );
      },
    );
  }
}
