import 'package:flutter/material.dart';

/// Ikon penanda yang berganti (kosong <-> terisi) dengan animasi skala.
/// Pola AnimatedSwitcher dari Modul 10 Langkah A.2, dijadikan satu widget
/// agar dipakai sama di daftar, grid, dan halaman detail.
class BookmarkIcon extends StatelessWidget {
  const BookmarkIcon({super.key, required this.isSaved, this.color});

  final bool isSaved;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      // key WAJIB berbeda untuk nilai berbeda. Tanpa key, AnimatedSwitcher
      // menganggap child-nya sama (sama-sama Icon) sehingga tidak beranimasi.
      child: Icon(
        isSaved ? Icons.bookmark : Icons.bookmark_border,
        key: ValueKey(isSaved),
        color: isSaved ? color : null,
      ),
    );
  }
}
