import 'package:bukuqu_3010/pages/detail_page.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/widgets/book_cover.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman daftar "ingin dibaca" yang tersimpan di SQLite.
/// Sumber: Modul 6 Langkah C.5 (Consumer) dan Modul 9 Langkah C.4
/// versi ListView.separated + Dismissible (geser untuk menghapus).
class ReadingListPage extends StatelessWidget {
  const ReadingListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ingin Dibaca')),
      body: Consumer<ReadingListProvider>(
        builder: (context, readingList, child) {
          if (readingList.count == 0) {
            return const Center(
              child: Text(
                'Belum ada buku.\nTekan ikon penanda di daftar buku.',
                textAlign: TextAlign.center,
              ),
            );
          }
          final items = readingList.items;
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final book = items[index].book;
              // Gesture selain tap: geser ke kiri untuk menghapus.
              // key wajib unik dan stabil, jadi memakai id buku, bukan index.
              return Dismissible(
                key: ValueKey(book.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  readingList.toggle(book);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${book.title} dihapus dari daftar')),
                  );
                },
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      width: 48,
                      height: 72,
                      child: BookCover(
                        url: book.coverUrl(size: 'S'),
                        cacheWidth: 144,
                      ),
                    ),
                  ),
                  title: Text(book.title),
                  subtitle: Text(book.authorText),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailPage(book: book),
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'Hapus dari daftar',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => readingList.toggle(book),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
