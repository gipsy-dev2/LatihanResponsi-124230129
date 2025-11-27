import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/amiibo.dart';
import '../services/favorites_service.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();

  List<Amiibo> _allAmiibo = [];
  List<Amiibo> _filteredAmiibo = [];

  bool _isLoading = true;
  String? _error;

  // search
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _loadAmiibo();
    _searchController.addListener(_onSearchChanged);
  }

  Future<void> _loadAmiibo() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final list = await _api.fetchAll();
      setState(() {
        _allAmiibo = list;
        _filteredAmiibo = List<Amiibo>.from(_allAmiibo);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        // Tampilkan pesan error
        _error = 'Gagal memuat data Amiibo. Cek koneksi internet Anda.'; 
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged() {
    // debounce
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(_searchController.text);
    });
  }

  void _performSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _filteredAmiibo = List<Amiibo>.from(_allAmiibo);
      });
      return;
    }

    final List<Amiibo> results = _allAmiibo.where((a) {
      final name = (a.name).toLowerCase();
      final character = (a.character).toLowerCase();
      final gameSeries = (a.gameSeries).toLowerCase();
      return name.contains(q) || character.contains(q) || gameSeries.contains(q);
    }).toList();

    setState(() {
      _filteredAmiibo = results;
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomePage(context),
      const FavoritesScreen(),
    ];
    return Scaffold(
      body: pages[_index],
      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Koleksi'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorit'),
        ],
      ),
    );
  }

  Widget _buildHomePage(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          // Bagian pencarian
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _buildSearchField(),
            ),
          ),
          _buildContent(context),
        ],
      ),
    );
  }
  
  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      title: const Text('Nitendo Amiibo Collection'),
      centerTitle: true,
      pinned: true,
      expandedHeight: 0,
      forceElevated: true,
    );
  }

  // Widget Field Pencarian
  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari nama, karakter, atau game series...',
        prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _performSearch('');
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[200],
        contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
      ),
      onSubmitted: (v) => _performSearch(v),
    );
  }

  // Widget konten utama
  Widget _buildContent(BuildContext context) {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 40),
              const SizedBox(height: 8),
              Text('Error: $_error', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadAmiibo,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredAmiibo.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
            child: Text(
          'Tidak ada hasil yang cocok.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        )),
      );
    }

    // GridView
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.7,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, idx) {
            final item = _filteredAmiibo[idx];
            return _buildAmiiboCard(context, item);
          },
          childCount: _filteredAmiibo.length,
        ),
      ),
    );
  }

  // Widget kartu
  Widget _buildAmiiboCard(BuildContext context, Amiibo item) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DetailScreen(amiibo: item)),
        );
      },
      borderRadius: BorderRadius.circular(15),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Hero(
                    tag: item.name,
                    child: Image.network(
                      item.image,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(child: Icon(Icons.image_not_supported, color: Colors.grey));
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.gameSeries,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Consumer<FavoritesService>(
                builder: (context, favSvc, _) {
                  final isFav = favSvc.isFavorite(item);
                  return IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.grey),
                    onPressed: () {
                      if (isFav) {
                        favSvc.remove(item);
                        _showSnackbar(context, 'Dihapus dari favorit: ${item.name}', Icons.favorite_border);
                      } else {
                        favSvc.add(item);
                        _showSnackbar(context, 'Ditambahkan ke favorit: ${item.name}', Icons.favorite);
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fungsi Snackbar
  void _showSnackbar(BuildContext context, String message, IconData icon) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }
}