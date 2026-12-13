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
    super.dispose();
  }

  /// Membuat Future baru, lalu setState agar FutureBuilder memakainya.
  /// Dipakai tombol "Coba lagi" dan pull-to-refresh.
  void _reload() {
    setState(() {
      _booksFuture = context.read<BookService>().searchBooks(_query);
    });
  }

  /// Dipanggil saat pengguna menekan tombol cari di keyboard.
  void _search(String text) {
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
              onSubmitted: _search,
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
      itemBuilder: (context, index) => BookTile(book: books[index]),
    );
  }

  /// Grid dua kolom (Modul 7 Langkah C.2).
  Widget _buildGrid(List<Book> books) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        // lebar : tinggi. Sampul buku tinggi (2 : 3) ditambah dua baris teks.
        childAspectRatio: 0.55,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) => BookGridCard(book: books[index]),
    );
  }
}
