import 'package:flutter/material.dart';

class BookHero extends StatelessWidget {
  const BookHero({super.key, required this.bookId, required this.child});

  final String bookId;
  final Widget child;

  static String tagFor(String bookId) => 'book-cover-$bookId';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tagFor(bookId),
      flightShuttleBuilder: (flightContext, animation, direction,
              fromHeroContext, toHeroContext) =>
          (fromHeroContext.widget as Hero).child,
      child: child,
    );
  }
}
