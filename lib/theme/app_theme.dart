import 'package:flutter/material.dart';

/// Warna utama BukuQu (biru, sama dengan logo).
const Color kSeedColor = Color(0xFF1F5C8B);

/// Tema BukuQu untuk mode terang dan gelap.
///
/// Sebelumnya ThemeData ditulis dua kali di main.dart (theme dan darkTheme).
/// Sekarang satu fungsi dipakai untuk keduanya, cukup beda [brightness].
/// Tampilan dibuat berbeda dari ResepKu: AppBar berwarna, kartu membulat
/// tanpa bayangan, kotak isian berlatar (filled), dan tombol lebih tinggi.
ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: kSeedColor,
    brightness: brightness,
  );
  final rounded14 = BorderRadius.circular(14);
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Poppins', // didaftarkan di pubspec.yaml
    // AppBar berwarna biru, tidak polos seperti bawaan Material 3
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      // Warna tidak berubah saat daftar digulir di bawah AppBar
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onPrimary,
      ),
    ),
    // Kartu membulat tanpa bayangan
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    // Kotak isian berlatar, tanpa garis tepi kecuali saat aktif
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: rounded14,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: rounded14,
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
    // Tombol utama lebar penuh dan lebih tinggi
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: rounded14),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: scheme.secondaryContainer,
    ),
    // SnackBar melayang di atas konten
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
