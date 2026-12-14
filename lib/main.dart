import 'package:bukuqu_3010/firebase_options.dart';
import 'package:bukuqu_3010/pages/auth_gate.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/providers/settings_provider.dart';
import 'package:bukuqu_3010/services/auth_service.dart';
import 'package:bukuqu_3010/services/book_cache.dart';
import 'package:bukuqu_3010/services/book_service.dart';
import 'package:bukuqu_3010/services/reading_list_database.dart';
import 'package:bukuqu_3010/widgets/identity_footer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Struktur MaterialApp mengikuti Modul 6 Langkah A.4 dan Modul 7 Langkah A.3.
// Perbedaan: warna tema biru (menyesuaikan logo BukuQu) dan judul aplikasi.
const Color kSeedColor = Color(0xFF1F5C8B);

Future<void> main() async {
  // Wajib sebelum memakai plugin di dalam main (Modul 9 Langkah A.3)
  WidgetsFlutterBinding.ensureInitialized();

  // Menghubungkan aplikasi dengan project Firebase milik sendiri
  // (Modul 10 Langkah B.7). Harus di-await sebelum runApp.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Pengaturan dibaca sebelum runApp, agar tampilan pertama
  // langsung memakai tema yang benar (tidak berkedip terang).
  final settings = SettingsProvider();
  final readingList = ReadingListProvider(ReadingListDatabase());
  // Keduanya dimuat bersamaan, lalu ditunggu sampai selesai (Modul 9 B.6)
  await Future.wait([settings.load(), readingList.load()]);

  runApp(
    MultiProvider(
      providers: [
        // .value karena objeknya sudah dibuat di atas
        ChangeNotifierProvider.value(value: settings),
        // State bersama "ingin dibaca", isinya dari SQLite
        ChangeNotifierProvider.value(value: readingList),
        // Provider biasa: perubahan status login dikirim lewat Stream
        Provider<AuthService>(create: (context) => FirebaseAuthService()),
        // BONUS cache offline: hasil API terakhir disimpan di SQLite
        Provider<BookCache>(create: (context) => BookCacheDatabase()),
        // Provider biasa (Modul 8 Langkah B.2): BookService tidak menyimpan
        // state yang berubah, jadi tidak perlu ChangeNotifier.
        Provider(
          create: (context) => BookService(),
          dispose: (context, service) => service.close(),
        ),
      ],
      child: const BukuQuApp(),
    ),
  );
}

class BukuQuApp extends StatelessWidget {
  const BukuQuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;
    return MaterialApp(
      title: 'BukuQu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: kSeedColor,
        fontFamily: 'Poppins', // didaftarkan di pubspec.yaml
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: kSeedColor,
        brightness: Brightness.dark,
        fontFamily: 'Poppins',
      ),
      // MaterialApp memilih theme atau darkTheme berdasarkan themeMode
      themeMode: themeMode,
      // builder membungkus Navigator, jadi footer tampil di semua halaman
      builder: (context, child) => IdentityFooter(child: child!),
      home: const AuthGate(), // login dulu, baru HomePage
    );
  }
}
