import 'package:bukuqu_3010/firebase_options.dart';
import 'package:bukuqu_3010/pages/auth_gate.dart';
import 'package:bukuqu_3010/providers/reading_list_provider.dart';
import 'package:bukuqu_3010/providers/settings_provider.dart';
import 'package:bukuqu_3010/services/auth_service.dart';
import 'package:bukuqu_3010/services/book_cache.dart';
import 'package:bukuqu_3010/services/book_service.dart';
import 'package:bukuqu_3010/services/reading_list_database.dart';
import 'package:bukuqu_3010/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final settings = SettingsProvider();
  final readingList = ReadingListProvider(ReadingListDatabase());
  await Future.wait([settings.load(), readingList.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: readingList),
        Provider<AuthService>(create: (context) => FirebaseAuthService()),
        Provider<BookCache>(create: (context) => BookCacheDatabase()),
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
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}
