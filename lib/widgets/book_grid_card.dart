import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/pages/detail_page.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/widgets/book_cover.dart';
import 'package:bukuqu_3010/widgets/book_hero.dart';
import 'package:bukuqu_3010/widgets/bookmark_icon.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Kartu buku untuk tampilan grid.
/// Sumber: Modul 7 Langkah C.1 (RecipeGridCard), Recipe diganti Book.
class BookGridCard extends StatelessWidget {
  const BookGridCard({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final isSaved = context.watch<ReadingListProvider>().contains(book);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias, // gambar ikut terpotong sesuai sudut Card
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailPage(book: book)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Expanded + Stack: sampul mengisi sisa tinggi kartu,
            // tombol penanda diletakkan di atas sampul.
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  BookHero(
                    bookId: book.id,
                    child: BookCover(url: book.coverUrl(), cacheWidth: 500),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton.filledTonal(
                      tooltip: isSaved
                          ? 'Hapus dari ingin dibaca'
                          : 'Tambah ke ingin dibaca',
                      icon: BookmarkIcon(isSaved: isSaved),
                      onPressed: () =>
                          context.read<ReadingListProvider>().toggle(book),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis, // judul panjang dipotong "…"
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.authorText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
