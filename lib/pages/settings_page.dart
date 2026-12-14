import 'package:bukuqu_3010/providers/settings_provider.dart';
import 'package:bukuqu_3010/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman Pengaturan dan Profil.
/// Sumber: Modul 9 Langkah A.5 (SettingsPage), ditambah bagian akun dan
/// tombol Keluar dari Modul 10 Langkah B.8.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    // Profil: email akun yang sedang masuk (Modul 10 Langkah B.8)
    final email = context.read<AuthService>().currentEmail;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            value: settings.isDark,
            onChanged: settings.setDark,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.grid_view),
            title: const Text('Tampilan grid'),
            subtitle: const Text('Daftar buku ditampilkan dalam dua kolom'),
            value: settings.isGrid,
            onChanged: settings.setGrid,
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Pengaturan tersimpan di HP'),
            subtitle: Text('Pilihan tetap ada walaupun aplikasi ditutup.'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(email ?? '-'),
            subtitle: const Text('Akun yang sedang masuk'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () {
              final auth = context.read<AuthService>();
              // Tutup semua halaman di atas AuthGate lebih dulu, lalu logout.
              // Tanpa popUntil, halaman Pengaturan tetap tampil di atas
              // LoginPage. AuthGate otomatis menampilkan LoginPage.
              Navigator.of(context).popUntil((route) => route.isFirst);
              auth.signOut();
            },
          ),
        ],
      ),
    );
  }
}
