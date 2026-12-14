import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/pages/detail_page.dart';
import 'package:bukuqu_3010/widgets/book_cover.dart';
import 'package:bukuqu_3010/widgets/book_hero.dart';
import 'package:bukuqu_3010/widgets/bookmark_button.dart';
import 'package:flutter/material.dart';

/// Satu buku di tampilan list, berbentuk kartu.
/// Gagasan dari Modul 6 (RecipeTile) dan Modul 7 (thumbnail membulat),
/// tetapi tampilannya dibuat berbeda: kartu dengan sampul lebih besar
/// dan label kecil untuk tahun terbit serta jumlah edisi.
class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        clipBehavior: Clip.antiAlias, // efek sentuh ikut sudut kartu
        child: InkWell(
          // Passing data lewat constructor (Modul 4 dan Modul 6)
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetailPage(book: book)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 64,
                  height: 96, // rasio sampul buku kira-kira 2 : 3
                  // Sampul "terbang" ke halaman detail (tag sama dengan Detail)
                  child: BookHero(
                    bookId: book.id,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      // 64 dp x 3 (kepadatan layar umum) = 192 pixel
                      child: BookCover(
                        url: book.coverUrl(size: 'M'),
                        cacheWidth: 192,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.authorText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _InfoLabel(
                            icon: Icons.event_outlined,
                            text: book.yearText,
                          ),
                          _InfoLabel(
                            icon: Icons.library_books_outlined,
                            text: '${book.editionCount} edisi',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                BookmarkButton(book: book),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Label kecil berikon, misalnya tahun terbit atau jumlah edisi.
class _InfoLabel extends StatelessWidget {
  const _InfoLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSecondaryContainer),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
          ),
        ],
      ),
    );
  }
}
