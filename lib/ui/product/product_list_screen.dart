import 'package:flutter/material.dart';

import '../../data/models/product.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';
import 'product_viewmodel.dart';
import 'product_image.dart';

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
            TextField(
              controller: minC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga minimum'),
            ),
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

  Widget _thumb(Product p) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ProductImage(url: p.image, width: 56, height: 56),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter',
            onPressed: _openFilter,
          ),
        ],
      ),
      floatingActionButton: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _viewModel.isAdmin
            ? FloatingActionButton(
                onPressed: _openForm,
                child: const Icon(Icons.add),
              )
            : const SizedBox.shrink(),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchC,
              textInputAction: TextInputAction.search,
              onSubmitted: _viewModel.applySearch,
              decoration: InputDecoration(
                hintText: 'Cari produk (min. 2 huruf)',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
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
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _viewModel.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _viewModel.load,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final items = _viewModel.products;
                if (items.isEmpty) {
                  return const Center(child: Text('Produk tidak ditemukan'));
                }

                return RefreshIndicator(
                  onRefresh: _viewModel.load,
                  child: ListView.builder(
                    itemCount: items.length + (_viewModel.hasMore ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == items.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: _viewModel.isLoadingMore
                                ? const CircularProgressIndicator()
                                : OutlinedButton(
                                    onPressed: _viewModel.loadMore,
                                    child: const Text('Muat lebih banyak'),
                                  ),
                          ),
                        );
                      }

                      final p = items[i];
                      return ListTile(
                        leading: _thumb(p),
                        title: Text(p.name),
                        subtitle: Text('${p.priceText}  •  Stok ${p.stock}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openDetail(p),
                      );
                    },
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
