import 'package:flutter/material.dart';

/// Kotak pencarian di beranda beserta tombol hapus.
/// Dipisah dari HomePage agar HomePage hanya berisi logika data.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged; // setiap ketikan (untuk debounce)
  final ValueChanged<String> onSubmitted; // tombol cari di keyboard
  final VoidCallback onClear; // tombol hapus (X)

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: 'Cari judul atau penulis',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'Hapus pencarian',
            icon: const Icon(Icons.clear),
            onPressed: onClear,
          ),
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}
