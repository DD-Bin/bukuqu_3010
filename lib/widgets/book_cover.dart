import 'package:flutter/material.dart';

/// Sampul buku dari internet, lengkap dengan loading state dan error state.
///
/// Diadaptasi dari Modul 7 Langkah B.1 (RecipeImage). Tambahan: bila buku
/// tidak punya sampul (url kosong), langsung tampilkan gambar placeholder.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.url, this.cacheWidth});

  final String url;

  /// Lebar (pixel) saat gambar di-decode. Sampul kecil cukup di-decode kecil,
  /// sehingga memory yang dipakai jauh lebih sedikit.
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    return Image.network(
      url,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      // Loading state: dipanggil berkali-kali selama gambar diunduh.
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child; // unduhan selesai
        return ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Center(child: Icon(Icons.menu_book_outlined)),
        );
      },
      // Error state: URL salah atau tidak ada koneksi.
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }

  Widget _placeholder() =>
      Image.asset('assets/images/placeholder.png', fit: BoxFit.cover);
}
