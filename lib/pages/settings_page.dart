import 'package:bukuqu_3010/providers/settings_provider.dart';
import 'package:bukuqu_3010/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final email = context.read<AuthService>().currentEmail;
    final scheme = Theme.of(context).colorScheme;
    final initial =
        (email == null || email.isEmpty) ? '?' : email[0].toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: Text(initial),
                ),
                title: Text(email ?? '-'),
                subtitle: const Text('Akun yang sedang masuk'),
              ),
            ),
          ),
          const _SectionTitle('Tampilan'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            value: settings.isDark,
            onChanged: settings.setDark,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.grid_view),
            title: const Text('Tampilan grid'),
            subtitle: const Text('Daftar buku ditampilkan dalam beberapa kolom'),
            value: settings.isGrid,
            onChanged: settings.setGrid,
          ),
          const _SectionTitle('Akun'),
          ListTile(
            leading: Icon(Icons.logout, color: scheme.error),
            title: Text('Keluar', style: TextStyle(color: scheme.error)),
            onTap: () {
              final auth = context.read<AuthService>();
              Navigator.of(context).popUntil((route) => route.isFirst);
              auth.signOut();
            },
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Pengaturan tersimpan di HP dan tetap ada walaupun aplikasi '
              'ditutup.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
