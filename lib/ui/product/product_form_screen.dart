import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/product.dart';
import '../../data/models/upload_image.dart';
import 'product_image.dart';
import 'product_viewmodel.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product; // null = tambah baru, ada isi = edit

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _viewModel = ProductViewModel();
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _nameC = TextEditingController();
  final _slugC = TextEditingController();
  final _skuC = TextEditingController();
  final _descC = TextEditingController();
  final _priceC = TextEditingController();
  final _stockC = TextEditingController();
  int? _categoryId;
  bool _active = true;
  bool _saving = false;
  UploadImage? _newImage;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _viewModel.loadCategories();

    final p = widget.product;
    if (p != null) {
      _categoryId = p.categoryId;
      _nameC.text = p.name;
      _slugC.text = p.slug ?? '';
      _skuC.text = p.sku ?? '';
      _descC.text = p.description ?? '';
      _priceC.text = p.price.round().toString();
      _stockC.text = p.stock.toString();
      _active = p.isActive;
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _slugC.dispose();
    _skuC.dispose();
    _descC.dispose();
    _priceC.dispose();
    _stockC.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  String _slugify(String s) => s
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    // Pastikan nama file punya ekstensi supaya diterima server
    var name = file.name;
    if (!name.contains('.')) name = '$name.jpg';

    if (!mounted) return;
    setState(() => _newImage = UploadImage(bytes: bytes, name: name));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final name = _nameC.text.trim();
    final desc = _descC.text.trim();

    // Field dasar (sama seperti contoh body PUT di docs)
    final data = <String, dynamic>{
      'name': name,
      'price': int.parse(_priceC.text.trim()),
      'stock': int.parse(_stockC.text.trim()),
      'is_active': _active,
    };

    final old = widget.product;
    if (old == null) {
      // Tambah baru: semua field dikirim
      data['category_id'] = _categoryId!;
      data['description'] = desc;
      data['slug'] = _slugC.text.trim().isEmpty
          ? _slugify(name)
          : _slugC.text.trim();
      data['sku'] = _skuC.text.trim();
    } else {
      // Edit: kategori dan deskripsi hanya dikirim kalau diubah
      if (_categoryId != null && _categoryId != old.categoryId) {
        data['category_id'] = _categoryId!;
      }
      if (desc != (old.description ?? '')) {
        data['description'] = desc;
      }
    }

    final error = await _viewModel.save(
      id: old?.id,
      data: data,
      image: _newImage,
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (error == null) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  String? _number(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label wajib diisi';
    if (int.tryParse(v.trim()) == null) return '$label harus berupa angka';
    return null;
  }

  Widget _imageSection() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 180,
            width: double.infinity,
            child: _newImage != null
                ? Image.memory(_newImage!.bytes, fit: BoxFit.cover)
                : ProductImage(
                    url: widget.product?.image,
                    width: double.infinity,
                    height: 180,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickImage,
              icon: const Icon(Icons.image),
              label: Text(_newImage == null ? 'Pilih gambar' : 'Ganti gambar'),
            ),
            if (_newImage != null)
              TextButton(
                onPressed: () => setState(() => _newImage = null),
                child: const Text('Batalkan'),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _imageSection(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameC,
                decoration: const InputDecoration(
                  labelText: 'Nama produk',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _required(v, 'Nama'),
              ),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  final cats = _viewModel.categories;
                  final selected = cats.any((c) => c.id == _categoryId)
                      ? _categoryId
                      : null;

                  return DropdownButtonFormField<int>(
                    value: selected,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _isEdit ? 'Kategori (opsional)' : 'Kategori',
                      helperText: cats.isEmpty ? 'Memuat kategori...' : null,
                      border: const OutlineInputBorder(),
                    ),
                    items: cats
                        .map(
                          (c) => DropdownMenuItem<int>(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _categoryId = v),
                    validator: (v) => (!_isEdit && v == null)
                        ? 'Kategori wajib dipilih'
                        : null,
                  );
                },
              ),
              const SizedBox(height: 12),
              if (!_isEdit) ...[
                TextFormField(
                  controller: _slugC,
                  decoration: const InputDecoration(
                    labelText: 'Slug (kosongkan untuk otomatis)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _skuC,
                  decoration: const InputDecoration(
                    labelText: 'SKU',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _required(v, 'SKU'),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _descC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga (Rp)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _number(v, 'Harga'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stockC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _number(v, 'Stok'),
              ),
              SwitchListTile(
                title: const Text('Produk aktif'),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEdit ? 'Simpan perubahan' : 'Tambah produk'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
