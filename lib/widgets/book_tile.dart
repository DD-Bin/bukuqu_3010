import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/pages/detail_page.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/widgets/book_cover.dart';
import 'package:bukuqu_3010/widgets/book_hero.dart';
import 'package:bukuqu_3010/widgets/bookmark_icon.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Satu baris buku di daftar. Pola dari Modul 6 (RecipeTile) dan
/// Modul 7 Langkah B.2 (thumbnail dengan sudut membulat).
class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    // watch: widget ini ikut rebuild saat daftar "ingin dibaca" berubah
    final isSaved = context.watch<ReadingListProvider>().contains(book);
    return ListTile(
      leading: SizedBox(
        width: 48,
        height: 72, // rasio sampul buku kira-kira 2 : 3
        // Sampul "terbang" ke halaman detail (tag sama dengan di DetailPage)
        child: BookHero(
          bookId: book.id,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            // 48 dp x 3 (kepadatan layar umum) = 144 pixel
            child: BookCover(url: book.coverUrl(size: 'S'), cacheWidth: 144),
          ),
        ),
      ),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${book.authorText}\n${book.yearText} • ${book.editionCount} edisi',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: true,
      trailing: IconButton(
        tooltip: isSaved ? 'Hapus dari ingin dibaca' : 'Tambah ke ingin dibaca',
        icon: BookmarkIcon(
          isSaved: isSaved,
          color: Theme.of(context).colorScheme.primary,
        ),
        // read: di dalam callback cukup "membaca", tidak perlu listen
        onPressed: () => context.read<ReadingListProvider>().toggle(book),
      ),
      // Passing data lewat constructor (Modul 4 dan Modul 6)
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => DetailPage(book: book)),
      ),
    );
  }
}
