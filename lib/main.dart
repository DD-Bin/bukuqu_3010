import 'package:bukuqu_3010/pages/home_page.dart';
import 'package:bukuqu_3010/widgets/identity_footer.dart';
import 'package:flutter/material.dart';

// Struktur MaterialApp mengikuti Modul 6 Langkah A.4 dan Modul 7 Langkah A.3.
// Perbedaan: warna tema biru (menyesuaikan logo BukuQu) dan judul aplikasi.
const Color kSeedColor = Color(0xFF1F5C8B);

void main() {
  runApp(const BukuQuApp());
}

class BukuQuApp extends StatelessWidget {
  const BukuQuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BukuQu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: kSeedColor,
        fontFamily: 'Poppins', // didaftarkan di pubspec.yaml
      ),
      // builder membungkus Navigator, jadi footer tampil di semua halaman
      builder: (context, child) => IdentityFooter(child: child!),
      home: const HomePage(),
    );
  }
}
