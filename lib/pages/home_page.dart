import 'dart:async';

import 'package:bukuqu_3010/models/book.dart';
import 'package:bukuqu_3010/pages/settings_page.dart';
import 'package:bukuqu_3010/providers/settings_provider.dart';
import 'package:bukuqu_3010/services/book_cache.dart';
import 'package:bukuqu_3010/services/book_service.dart';
import 'package:bukuqu_3010/widgets/book_grid_view.dart';
import 'package:bukuqu_3010/widgets/book_list_view.dart';
import 'package:bukuqu_3010/widgets/empty_view.dart';
import 'package:bukuqu_3010/widgets/error_view.dart';
import 'package:bukuqu_3010/widgets/offline_banner.dart';
import 'package:bukuqu_3010/widgets/reading_list_badge_button.dart';
import 'package:bukuqu_3010/widgets/search_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _defaultQuery = 'subject:fiction';

  static const _pageSize = 20;

  final _searchController = TextEditingController();

  final _scrollController = ScrollController();

  Timer? _debounce;
  static const _debounceDelay = Duration(milliseconds: 500);

  String _query = _defaultQuery;
  final List<Book> _books = [];
  int _page = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  Object? _error;

  bool _fromCache = false;

  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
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
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _books
          ..clear()
          ..addAll(books);
        _page = 1;
        _hasMore = books.length == _pageSize;
        _fromCache = false;
      });
      cache.save(query, books).catchError((_) {});
    } catch (e) {
      List<Book>? cached;
      try {
        cached = await cache.load(query);
      } catch (_) {
      }
      final saved = cached;
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _books.clear();
        if (saved != null && saved.isNotEmpty) {
          _books.addAll(saved);
          _fromCache = true;
          _hasMore = false;
          _error = null;
        } else {
          _fromCache = false;
          _error = e;
        }
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore || _error != null) return;
    if (_fromCache) return;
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
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal memuat buku berikutnya. $e')),
      );
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _loadingMore = false);
      }
    }
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 300) _loadMore();
  }

  void _onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () {
      if (!mounted) return;
      final query = text.trim().isEmpty ? _defaultQuery : text.trim();
      if (query == _query) return;
      _search(text);
    });
  }

  void _search(String text) {
    _debounce?.cancel();
    final query = text.trim();
    _query = query.isEmpty ? _defaultQuery : query;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _loadFirstPage();
  }

  Future<void> _reload() {
    _debounce?.cancel();
    final text = _searchController.text.trim();
    _query = text.isEmpty ? _defaultQuery : text;
    return _loadFirstPage();
  }

  void _clearSearch() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _search('');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isGrid = settings.isGrid;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 32),
            const SizedBox(width: 8),
            const Flexible(
              child: Text('BukuQu', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isGrid ? 'Tampilan list' : 'Tampilan grid',
            icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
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
          SearchField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            onSubmitted: _search,
            onClear: _clearSearch,
          ),
          if (_query != _defaultQuery) _buildSearchChip(),
          Expanded(child: _buildBody(isGrid)),
        ],
      ),
    );
  }

  Widget _buildBody(bool isGrid) {
    if (_loading && _books.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return ErrorView(
        message: 'Gagal memuat buku.\n$_error',
        onRetry: _reload,
      );
    }

    if (_books.isEmpty) {
      return EmptyView(
        message: 'Tidak ada buku untuk "$_query".\nCoba kata kunci lain.',
      );
    }

    return Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        if (_fromCache) OfflineBanner(onRetry: _reload),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: isGrid
                ? BookGridView(books: _books, controller: _scrollController)
                : BookListView(
                    books: _books,
                    controller: _scrollController,
                    hasMore: _hasMore,
                  ),
          ),
        ),
        if (_loadingMore) const LinearProgressIndicator(),
      ],
    );
  }

  Widget _buildSearchChip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InputChip(
          avatar: const Icon(Icons.search, size: 18),
          label: Text(
            'Hasil untuk "$_query"',
            overflow: TextOverflow.ellipsis,
          ),
          onDeleted: _clearSearch,
          deleteButtonTooltipMessage: 'Kembali ke daftar awal',
        ),
      ),
    );
  }
}
