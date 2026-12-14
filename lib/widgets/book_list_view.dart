import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/widgets/book_tile.dart';
import 'package:flutter/material.dart';

class BookListView extends StatelessWidget {
  const BookListView({
    super.key,
    required this.books,
    required this.controller,
    required this.hasMore,
  });

  final List<Book> books;
  final ScrollController controller;
  final bool hasMore;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      itemCount: books.length + 1,
      itemBuilder: (context, index) {
        if (index == books.length) {
          if (hasMore) return const SizedBox(height: 48);
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Semua buku sudah ditampilkan',
              textAlign: TextAlign.center,
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BookTile(book: books[index]),
          ),
        );
      },
    );
  }
}
