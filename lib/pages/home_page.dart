import 'dart:async';

import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/pages/settings_page.dart';
import 'package:bukuqu_3010/providers/settings_provider.dart';
import 'package:bukuqu_3010/services/book_cache.dart';
import 'package:bukuqu_3010/services/book_service.dart';
import 'package:bukuqu_3010/widgets/book_grid_card.dart';
import 'package:bukuqu_3010/widgets/book_tile.dart';
import 'package:bukuqu_3010/widgets/error_view.dart';
import 'package:bukuqu_3010/widgets/reading_list_badge_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman daftar buku dari Open Library.
///
/// Empat keadaan data (loading, data, kosong, error + coba lagi) dan
/// pull-to-refresh mengikuti Modul 8 Langkah B.4. Karena ada BONUS paginasi
/// (infinite scroll), FutureBuilder diganti state biasa: daftar buku disimpan
/// di [_books] dan halaman berikutnya DITAMBAHKAN ke daftar itu.
/// BONUS cache offline: halaman pertama setiap kata kunci disimpan di SQLite
/// dan ditampilkan kembali bila request gagal.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Kata kunci awal saat aplikasi dibuka (sama dengan URL API yang didaftarkan).
  static const _defaultQuery = 'subject:fiction';

  /// Jumlah buku per halaman API.
  static const _pageSize = 20;

  final _searchController = TextEditingController();

  /// Membaca posisi gulir untuk memuat halaman berikutnya (paginasi).
  final _scrollController = ScrollController();

  /// BONUS (debounce): menunda pencarian sampai pengguna berhenti mengetik.
  /// Tanpa debounce, mengetik "harry" akan mengirim 5 request (h, ha, har, ...).
  Timer? _debounce;
  static const _debounceDelay = Duration(milliseconds: 500);

  String _query = _defaultQuery;
  final List<Book> _books = []; // semua buku yang sudah dimuat
  int _page = 0; // halaman terakhir yang sudah dimuat
  bool _loading = true; // sedang memuat halaman pertama
  bool _loadingMore = false; // sedang memuat halaman berikutnya
  bool _hasMore = true; // apakah masih ada halaman berikutnya
  Object? _error; // error saat memuat halaman pertama

  /// BONUS (cache offline): true bila daftar yang tampil berasal dari cache
  /// karena request ke API gagal (misalnya tidak ada internet).
  bool _fromCache = false;

  /// Nomor permintaan. Jika pengguna mencari kata lain sebelum request lama
  /// selesai, hasil request lama diabaikan agar tidak menimpa hasil baru.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _searchController.dispose(); // controller wajib di-dispose
    _scrollController.dispose();
    _debounce?.cancel(); // timer yang masih berjalan dibatalkan
    super.dispose();
  }

  /// Memuat halaman pertama: saat dibuka, mencari, coba lagi, dan refresh.
  Future<void> _loadFirstPage() async {
    // Dibaca sebelum await (aturan yang sama dengan LoginPage)
    final service = context.read<BookService>();
    final cache = context.read<BookCache>();
    final query = _query;
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
    });
    try {
      final books = await service.searchBooks(query, limit: _pageSize);
      // Halaman sudah ditutup, atau sudah ada pencarian yang lebih baru
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _books
          ..clear()
          ..addAll(books);
        _page = 1;
        // Halaman penuh berarti kemungkinan masih ada halaman berikutnya
        _hasMore = books.length == _pageSize;
        _fromCache = false;
      });
      // Simpan hasil terbaru ke cache. Kegagalan cache tidak boleh
      // mengganggu tampilan, jadi errornya diabaikan.
      cache.save(query, books).catchError((_) {});
    } catch (e) {
      // Request gagal: coba tampilkan hasil tersimpan untuk kata kunci ini
      List<Book>? cached;
      try {
        cached = await cache.load(query);
      } catch (_) {
        // cache gagal dibaca: diperlakukan seperti tidak ada cache
      }
      final saved = cached; // final agar aman dipakai di dalam setState
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _books.clear();
        if (saved != null && saved.isNotEmpty) {
          _books.addAll(saved);
          _fromCache = true;
          _hasMore = false; // halaman berikutnya butuh internet
          _error = null;
        } else {
          _fromCache = false;
          _error = e; // tidak ada cache: tampilkan error state
        }
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _loading = false);
      }
    }
  }

  /// BONUS (paginasi): memuat halaman berikutnya lalu menambahkannya
  /// ke akhir daftar. Dipanggil saat daftar digulir mendekati bawah.
  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore || _error != null) return;
    if (_fromCache) return; // mode offline: tidak memuat halaman berikutnya
    final service = context.read<BookService>();
    final messenger = ScaffoldMessenger.of(context);
    final requestId = _requestId;
    setState(() => _loadingMore = true);
    try {
      final books = await service.searchBooks(
        _query,
        page: _page + 1,
        limit: _pageSize,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _books.addAll(books);
        _page++;
        _hasMore = books.length == _pageSize;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      // Daftar yang sudah tampil tetap ada; cukup beri tahu lewat SnackBar
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal memuat buku berikutnya. $e')),
      );
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _loadingMore = false);
      }
    }
  }

  /// Dipanggil setiap kali daftar digulir. Jika sisa jarak ke bawah
  /// kurang dari 300 piksel, halaman berikutnya mulai dimuat.
  void _onScroll() {
    if (_scrollController.position.extentAfter < 300) _loadMore();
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
    _query = query.isEmpty ? _defaultQuery : query;
    // Hasil baru dimulai dari atas daftar
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _loadFirstPage();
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
          Expanded(child: _buildBody(isGrid)),
        ],
      ),
    );
  }

  /// Memilih tampilan sesuai keadaan data (W4).
  Widget _buildBody(bool isGrid) {
    // 1. Loading state (hanya bila belum ada data sama sekali)
    if (_loading && _books.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Error state, lengkap dengan tombol coba lagi
    if (_error != null) {
      return ErrorView(
        message: 'Gagal memuat buku.\n$_error',
        onRetry: _loadFirstPage,
      );
    }

    // 3. Keadaan kosong: request berhasil tetapi tidak ada hasil
    if (_books.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Tidak ada buku untuk "$_query".\nCoba kata kunci lain.',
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
        if (_loading) const LinearProgressIndicator(),
        // BONUS (cache offline): penanda bahwa data berasal dari cache,
        // tetap dengan tombol coba lagi (error state tetap terlihat).
        if (_fromCache) _buildOfflineBanner(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadFirstPage, // tarik ke bawah = muat ulang
            child: isGrid ? _buildGrid() : _buildList(),
          ),
        ),
        // Garis progres di bawah saat halaman berikutnya sedang dimuat
        if (_loadingMore) const LinearProgressIndicator(),
      ],
    );
  }

  /// Pita di atas daftar saat menampilkan data dari cache (mode offline).
  Widget _buildOfflineBanner() {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tidak ada koneksi internet. Menampilkan data tersimpan.',
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
            TextButton(
              onPressed: _loadFirstPage,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      controller: _scrollController,
      // Satu baris tambahan di akhir untuk keterangan paginasi
      itemCount: _books.length + 1,
      itemBuilder: (context, index) {
        if (index == _books.length) return _buildListEnd();
        // BONUS (responsif): di layar lebar daftar tidak melebar penuh,
        // tetapi dibatasi 720 dp di tengah agar tetap mudah dibaca.
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BookTile(book: _books[index]),
          ),
        );
      },
    );
  }

  /// Keterangan di akhir daftar: semua buku sudah dimuat, atau ruang kosong
  /// tempat halaman berikutnya akan muncul.
  Widget _buildListEnd() {
    if (_hasMore) return const SizedBox(height: 48);
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Text('Semua buku sudah ditampilkan', textAlign: TextAlign.center),
    );
  }

  /// Grid (Modul 7 Langkah C.2).
  /// BONUS (responsif): jumlah kolom mengikuti lebar layar memakai
  /// LayoutBuilder, jadi di tablet atau mode landscape kolomnya bertambah.
  Widget _buildGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Satu kartu kira-kira selebar 180 dp: HP potret 2 kolom,
        // HP landscape 3 sampai 4 kolom, tablet lebih banyak (maksimal 6).
        final columns = (constraints.maxWidth / 180).floor().clamp(2, 6).toInt();
        return GridView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            // lebar : tinggi. Sampul buku tinggi (2 : 3) ditambah dua baris teks.
            childAspectRatio: 0.55,
          ),
          itemCount: _books.length,
          itemBuilder: (context, index) => BookGridCard(book: _books[index]),
        );
      },
    );
  }
}
