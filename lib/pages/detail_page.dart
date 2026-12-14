import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/services/book_service.dart';
import 'package:bukuqu_3010/widgets/book_cover.dart';
import 'package:bukuqu_3010/widgets/book_hero.dart';
import 'package:bukuqu_3010/widgets/bookmark_icon.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman detail buku. Objek Book dikirim dari halaman daftar
/// melalui constructor (pola Modul 6 Langkah A.5).
class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.book});

  final Book book;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<String?> _descriptionFuture;

  @override
  void initState() {
    super.initState();
    // Future dibuat SEKALI di initState, bukan di build() (Modul 8 Langkah B.4)
    _loadDescription();
  }

  void _loadDescription() {
    _descriptionFuture =
        context.read<BookService>().fetchDescription(widget.book.id);
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final textTheme = Theme.of(context).textTheme;
    final isSaved = context.watch<ReadingListProvider>().contains(book);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          IconButton(
            tooltip: isSaved ? 'Hapus dari ingin dibaca' : 'Tambah ke ingin dibaca',
            icon: BookmarkIcon(isSaved: isSaved),
            onPressed: () => context.read<ReadingListProvider>().toggle(book),
          ),
        ],
      ),
      // BONUS (responsif): isi detail dibatasi 720 dp dan diletakkan di tengah,
      // sehingga di tablet atau landscape teks tidak melebar terlalu panjang.
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox(
              width: 180,
              height: 270,
              // Tag sama dengan di daftar dan grid, jadi sampul beranimasi
              child: BookHero(
                bookId: book.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BookCover(url: book.coverUrl(size: 'L')),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(book.title, style: textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(book.authorText, style: textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.event_outlined, size: 18),
                label: Text('Terbit ${book.yearText}'),
              ),
              Chip(
                avatar: const Icon(Icons.library_books_outlined, size: 18),
                label: Text('${book.editionCount} edisi'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Deskripsi', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          // Deskripsi diambil dari endpoint kedua: GET /works/{id}.json
          FutureBuilder<String?>(
            future: _descriptionFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Row(
                  children: [
                    Expanded(child: Text('Gagal memuat deskripsi. ${snapshot.error}')),
                    TextButton(
                      onPressed: () => setState(_loadDescription),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                );
              }
              final description = snapshot.data;
              if (description == null || description.trim().isEmpty) {
                return const Text('Belum ada deskripsi untuk buku ini.');
              }
              return Text(description, style: textTheme.bodyMedium);
            },
          ),
          if (book.subjects.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Subjek', style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final subject in book.subjects) Chip(label: Text(subject)),
              ],
            ),
          ],
        ],
          ),
        ),
      ),
    );
  }
}
