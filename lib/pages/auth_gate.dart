import 'package:bukuqu_3010/pages/home_page.dart';
import 'package:bukuqu_3010/pages/login_page.dart';
import 'package:bukuqu_3010/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Menentukan halaman pertama berdasarkan status login.
/// Tidak ada Navigator.push: saat status berubah, StreamBuilder
/// melakukan build ulang dan menampilkan halaman yang sesuai.
///
/// Sumber: Modul 10 Langkah B.5 (AuthGate), tanpa perubahan berarti.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Stream dibuat SEKALI di initState, sama seperti Future pada FutureBuilder.
  // Jika dibuat di build(), setiap rebuild akan berlangganan stream baru.
  late final Stream<String?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = context.read<AuthService>().authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: _authStream,
      builder: (context, snapshot) {
        // Menunggu Firebase memeriksa sesi login yang tersimpan
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final email = snapshot.data;
        return email == null ? const LoginPage() : const HomePage();
      },
    );
  }
}
