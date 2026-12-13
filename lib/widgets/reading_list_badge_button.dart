import 'package:bukuqu_3010/pages/reading_list_page.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Tombol di AppBar dengan badge jumlah buku "ingin dibaca".
/// Sumber: Modul 6 Langkah C.6 (FavoriteBadgeButton).
/// Dibuat sebagai widget terpisah agar hanya bagian ini yang rebuild
/// ketika jumlahnya berubah.
class ReadingListBadgeButton extends StatelessWidget {
  const ReadingListBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<ReadingListProvider>().count;
    return IconButton(
      tooltip: 'Ingin dibaca',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.bookmarks_outlined),
      ),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ReadingListPage()),
      ),
    );
  }
}
