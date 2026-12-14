import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/widgets/bookmark_icon.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Tombol penanda "Ingin Dibaca" untuk satu buku.
///
/// Sebelumnya kode tombol ini ditulis tiga kali (BookTile, BookGridCard,
/// DetailPage). Sekarang cukup satu widget yang dipakai di ketiganya.
class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.book,
    this.filled = false,
    this.colored = true,
  });

  final Book book;

  /// true = tombol berlatar (dipakai di atas sampul pada grid)
  final bool filled;

  /// false = ikon memakai warna bawaan, misalnya di AppBar berwarna
  final bool colored;

  @override
  Widget build(BuildContext context) {
    // watch: tombol ikut berubah saat daftar "ingin dibaca" berubah
    final isSaved = context.watch<ReadingListProvider>().contains(book);
    final tooltip =
        isSaved ? 'Hapus dari ingin dibaca' : 'Tambah ke ingin dibaca';
    final icon = BookmarkIcon(
      isSaved: isSaved,
      color: colored ? Theme.of(context).colorScheme.primary : null,
    );
    // read: di dalam callback cukup "membaca", tidak perlu listen
    void onPressed() => context.read<ReadingListProvider>().toggle(book);

    if (filled) {
      return IconButton.filledTonal(
        tooltip: tooltip,
        icon: icon,
        onPressed: onPressed,
      );
    }
    return IconButton(tooltip: tooltip, icon: icon, onPressed: onPressed);
  }
}
