import 'package:bukuqu_3010/pages/detail_page.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman daftar "ingin dibaca".
/// Sumber: Modul 6 Langkah C.5 (FavoritePage) dengan Consumer.
/// Builder Consumer dijalankan ulang setiap kali notifyListeners() dipanggil.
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
          return ListView(
            children: [
              for (final book in readingList.items)
                ListTile(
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
            ],
          );
        },
      ),
    );
  }
}
