import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/widgets/book_grid_card.dart';
import 'package:flutter/material.dart';

class BookGridView extends StatelessWidget {
  const BookGridView({
    super.key,
    required this.books,
    required this.controller,
  });

  final List<Book> books;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            (constraints.maxWidth / 180).floor().clamp(2, 6).toInt();
        return GridView.builder(
          controller: controller,
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.55,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) => BookGridCard(book: books[index]),
        );
      },
    );
  }
}
