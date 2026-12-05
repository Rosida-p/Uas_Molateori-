import 'package:flutter/material.dart';

import '../../data/models/product.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';
import 'product_image.dart';
import 'product_viewmodel.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _viewModel = ProductViewModel();
  final _searchC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.load();
    _viewModel.loadRole();
  }

  @override
  void dispose() {
    _searchC.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openDetail(Product p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id)),
    );
    _viewModel.load();
  }

  Future<void> _openForm() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ProductFormScreen()),
    );
    if (saved == true) _viewModel.load();
  }

  Future<void> _openFilter() async {
    final catC = TextEditingController(
      text: _viewModel.categoryId?.toString() ?? '',
    );
    final minC = TextEditingController(
      text: _viewModel.minPrice?.toString() ?? '',
    );
    final maxC = TextEditingController(
      text: _viewModel.maxPrice?.toString() ?? '',
    );

    final apply = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Filter produk'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: catC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'ID kategori'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga minimum'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: maxC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga maksimum'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              catC.clear();
              minC.clear();
              maxC.clear();
              Navigator.pop(ctx, true);
            },
            child: const Text('Reset'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );

    if (apply == true) {
      await _viewModel.applyFilter(
        categoryId: int.tryParse(catC.text.trim()),
        minPrice: int.tryParse(minC.text.trim()),
        maxPrice: int.tryParse(maxC.text.trim()),
      );
    }
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _card(Product p) {
    final scheme = Theme.of(context).colorScheme;
    final habis = p.stock <= 0;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () => _openDetail(p),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar memenuhi sisa tinggi kartu
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: scheme.primary.withAlpha(24)),
                  LayoutBuilder(
                    builder: (context, c) => ProductImage(
                      url: p.image,
                      width: c.maxWidth,
                      height: c.maxHeight,
                    ),
                  ),
                  if (!p.isActive)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _badge('Nonaktif', Colors.black54),
                    ),
                  if (habis)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _badge('Habis', Colors.red.shade400),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    p.categoryName ?? ' ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 36,
                    child: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    p.priceText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    habis ? 'Stok habis' : 'Stok ${p.stock}',
                    style: TextStyle(
                      fontSize: 12,
                      color: habis
                          ? Colors.red.shade400
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(IconData icon, String text, {Widget? action}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Filter',
            onPressed: _openFilter,
          ),
        ],
      ),
      floatingActionButton: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _viewModel.isAdmin
            ? FloatingActionButton.extended(
                onPressed: _openForm,
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              )
            : const SizedBox.shrink(),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _searchC,
              textInputAction: TextInputAction.search,
              onSubmitted: _viewModel.applySearch,
              decoration: InputDecoration(
                hintText: 'Cari produk (min. 2 huruf)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchC.clear();
                    _viewModel.applySearch('');
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                if (_viewModel.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_viewModel.errorMessage != null) {
                  return _message(
                    Icons.wifi_off,
                    _viewModel.errorMessage!,
                    action: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(140, 44),
                      ),
                      onPressed: _viewModel.load,
                      child: const Text('Coba lagi'),
                    ),
                  );
                }

                final items = _viewModel.products;
                if (items.isEmpty) {
                  return _message(Icons.search_off, 'Produk tidak ditemukan');
                }

                return RefreshIndicator(
                  onRefresh: _viewModel.load,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 220,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, i) => _card(items[i]),
                            childCount: items.length,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: _viewModel.hasMore
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  96,
                                ),
                                child: Center(
                                  child: _viewModel.isLoadingMore
                                      ? const CircularProgressIndicator()
                                      : OutlinedButton(
                                          onPressed: _viewModel.loadMore,
                                          child: const Text(
                                            'Muat lebih banyak',
                                          ),
                                        ),
                                ),
                              )
                            : const SizedBox(height: 96),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
