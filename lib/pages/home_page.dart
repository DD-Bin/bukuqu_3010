import 'package:flutter/material.dart';

/// Halaman awal sementara: menampilkan logo dan font Poppins.
/// Akan diganti dengan daftar buku dari API pada langkah berikutnya.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        // Logo di AppBar: pola dari Modul 7 Langkah A.4
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 32),
            const SizedBox(width: 8),
            const Text('BukuQu'),
          ],
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', height: 120),
            const SizedBox(height: 16),
            Text('BukuQu', style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text('Katalog buku dari Open Library', style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
