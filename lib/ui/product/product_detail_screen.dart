import 'package:flutter/material.dart';

import '../../data/models/product.dart';
import 'product_form_screen.dart';
import 'product_viewmodel.dart';
import 'product_image.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _viewModel = ProductViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.loadDetail(widget.productId);
    _viewModel.loadRole();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _edit(Product p) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)),
    );
    if (saved == true) _viewModel.loadDetail(widget.productId);
  }

  Future<void> _delete(Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('"${p.name}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final error = await _viewModel.delete(p.id);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Widget _row(IconData icon, String label, String? value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text((value == null || value.isEmpty) ? '-' : value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final p = _viewModel.detail;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Produk'),
            actions: [
              if (p != null && _viewModel.isAdmin) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit',
                  onPressed: () => _edit(p),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: 'Hapus',
                  onPressed: () => _delete(p),
                ),
              ],
            ],
          ),
          body: Builder(
            builder: (context) {
              if (_viewModel.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (_viewModel.errorMessage != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _viewModel.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (p == null) {
                return const Center(child: Text('Data produk tidak ada'));
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ProductImage(
                      url: p.image,
                      width: double.infinity,
                      height: 220,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.priceText,
                    style: TextStyle(
                      fontSize: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _row(Icons.inventory, 'Stok', '${p.stock}'),
                        _row(Icons.qr_code, 'SKU', p.sku),
                        _row(Icons.category, 'Kategori', p.categoryText),

                        _row(
                          Icons.toggle_on,
                          'Status',
                          p.isActive ? 'Aktif' : 'Nonaktif',
                        ),
                        _row(Icons.description, 'Deskripsi', p.description),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
