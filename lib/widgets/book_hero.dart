import 'package:flutter/material.dart';

/// Hero untuk sampul buku. Tag selalu dibuat di satu tempat agar sampul
/// di daftar, grid, dan detail memakai tag yang sama untuk buku yang sama.
/// Sumber: Modul 10 Langkah A.1 (RecipeHero), recipeId diganti bookId.
class BookHero extends StatelessWidget {
  const BookHero({super.key, required this.bookId, required this.child});

  final String bookId;
  final Widget child;

  /// Tag unik per buku. Jika semua sampul memakai tag yang sama,
  /// Flutter tidak tahu sampul mana yang harus "terbang" dan muncul error.
  static String tagFor(String bookId) => 'book-cover-$bookId';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tagFor(bookId),
      // Yang "terbang" adalah sampul dari halaman asal yang sudah tampil,
      // bukan sampul besar di detail yang mungkin belum selesai dimuat.
      flightShuttleBuilder: (flightContext, animation, direction,
              fromHeroContext, toHeroContext) =>
          (fromHeroContext.widget as Hero).child,
      child: child,
    );
  }
}
