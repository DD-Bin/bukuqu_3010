import 'dart:async';

import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/pages/settings_page.dart';
import 'package:bukuqu_3010/providers/settings_provider.dart';
import 'package:bukuqu_3010/services/book_service.dart';
import 'package:bukuqu_3010/widgets/book_grid_card.dart';
import 'package:bukuqu_3010/widgets/book_tile.dart';
import 'package:bukuqu_3010/widgets/error_view.dart';
import 'package:bukuqu_3010/widgets/reading_list_badge_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman daftar buku dari Open Library.
///
/// Pola FutureBuilder, _reload, dan pull-to-refresh diadaptasi dari
/// Modul 8 Langkah B.4. Tambahan: kotak pencarian dan keadaan "kosong".
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Kata kunci awal saat aplikasi dibuka (sama dengan URL API yang didaftarkan).
  static const _defaultQuery = 'subject:fiction';

  final _searchController = TextEditingController();

  /// BONUS (debounce): menunda pencarian sampai pengguna berhenti mengetik.
  /// Tanpa debounce, mengetik "harry" akan mengirim 5 request (h, ha, har, ...).
  Timer? _debounce;
  static const _debounceDelay = Duration(milliseconds: 500);

  String _query = _defaultQuery;
  late Future<List<Book>> _booksFuture;

  @override
  void initState() {
    super.initState();
    // Future dibuat SEKALI di initState, bukan di build().
    // Jika ditulis di build(), setiap setState akan mengirim request baru.
    _booksFuture = context.read<BookService>().searchBooks(_query);
  }

  @override
  void dispose() {
    _searchController.dispose(); // controller wajib di-dispose
    _debounce?.cancel(); // timer yang masih berjalan dibatalkan
    super.dispose();
  }

  /// Membuat Future baru, lalu setState agar FutureBuilder memakainya.
  /// Dipakai tombol "Coba lagi" dan pull-to-refresh.
  void _reload() {
    setState(() {
      _booksFuture = context.read<BookService>().searchBooks(_query);
    });
  }

  /// Dipanggil setiap kali isi kotak pencarian berubah.
  /// Timer lama dibatalkan, lalu timer baru dimulai. Pencarian baru benar-benar
  /// dijalankan jika selama 500 ms tidak ada ketikan lagi.
  void _onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () {
      // Halaman mungkin sudah ditutup ketika timer selesai
      if (!mounted) return;
      // Kata kunci sama dengan yang sedang tampil: tidak perlu request ulang
      final query = text.trim().isEmpty ? _defaultQuery : text.trim();
      if (query == _query) return;
      _search(text);
    });
  }

  /// Menjalankan pencarian: dari tombol cari di keyboard, tombol hapus,
  /// atau dari timer debounce.
  void _search(String text) {
    _debounce?.cancel(); // tombol cari ditekan: tidak perlu menunggu timer
    final query = text.trim();
    setState(() {
      _query = query.isEmpty ? _defaultQuery : query;
      _booksFuture = context.read<BookService>().searchBooks(_query);
    });
  }

  /// Dipanggil RefreshIndicator saat daftar ditarik ke bawah.
  /// onRefresh wajib mengembalikan Future agar indikator tahu kapan berhenti.
  Future<void> _refresh() async {
    _reload();
    try {
      await _booksFuture;
    } catch (_) {
      // error sudah ditampilkan oleh FutureBuilder
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pilihan list/grid dibaca dari SettingsProvider (tersimpan di HP)
    final settings = context.watch<SettingsProvider>();
    final isGrid = settings.isGrid;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 32),
            const SizedBox(width: 8),
            // Flexible: judul boleh mengecil bila AppBar penuh tombol (Modul 9)
            const Flexible(
              child: Text('BukuQu', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isGrid ? 'Tampilan list' : 'Tampilan grid',
            icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
            // tidak perlu setState: setGrid memanggil notifyListeners
            onPressed: () => settings.setGrid(!isGrid),
          ),
          const ReadingListBadgeButton(),
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged, // bonus: debounce
              onSubmitted: _search, // tombol cari di keyboard tetap berfungsi
              decoration: InputDecoration(
                hintText: 'Cari judul atau penulis',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _search('');
                  },
                ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          // Expanded: daftar mengisi sisa layar di dalam Column (Modul 7)
          Expanded(
            child: FutureBuilder<List<Book>>(
              future: _booksFuture,
              builder: (context, snapshot) {
                final isLoading =
                    snapshot.connectionState == ConnectionState.waiting;

                // 1. Loading state (hanya bila belum ada data sama sekali)
                if (isLoading && !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 2. Error state, lengkap dengan tombol coba lagi
                if (snapshot.hasError) {
                  return ErrorView(
                    message: 'Gagal memuat buku.\n${snapshot.error}',
                    onRetry: _reload,
                  );
                }

                // 3. Keadaan kosong: request berhasil tetapi tidak ada hasil
                final books = snapshot.data ?? [];
                if (books.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Tidak ada buku untuk "$_query".\n'
                        'Coba kata kunci lain.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                // 4. Data state
                return Column(
                  children: [
                    // Saat mencari ulang, data lama tetap tampil dan
                    // garis progres kecil menandakan request sedang berjalan.
                    if (isLoading) const LinearProgressIndicator(),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refresh,
                        child: isGrid ? _buildGrid(books) : _buildList(books),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Book> books) {
    return ListView.builder(
      itemCount: books.length,
      // BONUS (responsif): di layar lebar daftar tidak melebar penuh,
      // tetapi dibatasi 720 dp di tengah agar tetap mudah dibaca.
      itemBuilder: (context, index) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: BookTile(book: books[index]),
        ),
      ),
    );
  }

  /// Grid (Modul 7 Langkah C.2).
  /// BONUS (responsif): jumlah kolom mengikuti lebar layar memakai
  /// LayoutBuilder, jadi di tablet atau mode landscape kolomnya bertambah.
  Widget _buildGrid(List<Book> books) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Satu kartu kira-kira selebar 180 dp: HP potret 2 kolom,
        // HP landscape 3 sampai 4 kolom, tablet lebih banyak (maksimal 6).
        final columns = (constraints.maxWidth / 180).floor().clamp(2, 6).toInt();
        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            // lebar : tinggi. Sampul buku tinggi (2 : 3) ditambah dua baris teks.
            childAspectRatio: 0.55,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) => BookGridCard(book: books[index]),
        );
      },
    );
  }
}
