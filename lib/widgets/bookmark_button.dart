import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/widgets/bookmark_icon.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.book,
    this.filled = false,
    this.colored = true,
  });

  final Book book;

  final bool filled;

  final bool colored;

  @override
  Widget build(BuildContext context) {
    final isSaved = context.watch<ReadingListProvider>().contains(book);
    final tooltip =
        isSaved ? 'Hapus dari ingin dibaca' : 'Tambah ke ingin dibaca';
    final icon = BookmarkIcon(
      isSaved: isSaved,
      color: colored ? Theme.of(context).colorScheme.primary : null,
    );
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
