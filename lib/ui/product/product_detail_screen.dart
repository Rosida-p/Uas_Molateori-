import 'package:flutter/material.dart';

import '../../data/models/product.dart';
import 'product_form_screen.dart';
import 'product_image.dart';
import 'product_viewmodel.dart';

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
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.red.shade600,
            ),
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

  // Label kecil berbentuk pil (kategori, status, stok)
  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(color: muted)),
          ),
          Expanded(
            child: Text(
              (value == null || value.isEmpty) ? '-' : value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(Product p) {
    final scheme = Theme.of(context).colorScheme;
    final habis = p.stock <= 0;
    final desc = (p.description == null || p.description!.trim().isEmpty)
        ? 'Belum ada deskripsi.'
        : p.description!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // Gambar ditampilkan utuh (contain), bukan dipotong
        Container(
          height: 300,
          decoration: BoxDecoration(
            color: scheme.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: ProductImage(
            url: p.image,
            width: double.infinity,
            height: 300,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (p.categoryName != null)
              _chip(Icons.category, p.categoryName!, scheme.primary),
            _chip(
              p.isActive ? Icons.check_circle : Icons.pause_circle,
              p.isActive ? 'Aktif' : 'Nonaktif',
              p.isActive ? Colors.green.shade700 : Colors.grey.shade600,
            ),
            _chip(
              Icons.inventory_2,
              habis ? 'Stok habis' : 'Stok ${p.stock}',
              habis ? Colors.red.shade400 : scheme.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          p.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          p.priceText,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 20),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title('Deskripsi'),
              Text(desc, style: const TextStyle(height: 1.5)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title('Informasi produk'),
              _infoRow('SKU', p.sku),
              const Divider(height: 1),
              _infoRow('Slug', p.slug),
              const Divider(height: 1),
              _infoRow('Kategori', p.categoryText),
            ],
          ),
        ),
      ],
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
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit',
                  onPressed: () => _edit(p),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red.shade600),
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

              // Batasi lebar konten supaya tidak melebar di layar besar
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: _content(p),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
