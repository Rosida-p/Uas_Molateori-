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

  // Kartu putih dengan judul bagian
  Widget _section({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _imageSection() {
    final scheme = Theme.of(context).colorScheme;
    return _section(
      icon: Icons.image_outlined,
      title: 'Foto produk',
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: scheme.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: _newImage != null
              ? Image.memory(_newImage!.bytes, fit: BoxFit.contain)
              : ProductImage(
                  url: widget.product?.image,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.contain,
                ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _saving ? null : _pickImage,
                icon: const Icon(Icons.upload_outlined),
                label: Text(
                  _newImage == null ? 'Pilih gambar' : 'Ganti gambar',
                ),
              ),
            ),
            if (_newImage != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => setState(() => _newImage = null),
                child: const Text('Batalkan'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Opsional. Gunakan gambar jpg atau png.',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _basicSection() {
    return _section(
      icon: Icons.edit_note,
      title: 'Informasi dasar',
      children: [
        TextFormField(
          controller: _nameC,
          decoration: const InputDecoration(labelText: 'Nama produk'),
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
              ),
              items: cats
                  .map(
                    (c) =>
                        DropdownMenuItem<int>(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _categoryId = v),
              validator: (v) =>
                  (!_isEdit && v == null) ? 'Kategori wajib dipilih' : null,
            );
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _descC,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Deskripsi',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  // SKU dan slug hanya diisi saat tambah baru
  Widget _identitySection() {
    return _section(
      icon: Icons.qr_code_2,
      title: 'Kode produk',
      children: [
        TextFormField(
          controller: _skuC,
          decoration: const InputDecoration(
            labelText: 'SKU',
            helperText: 'Harus unik, contoh: HP-TES-001',
          ),
          validator: (v) => _required(v, 'SKU'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _slugC,
          decoration: const InputDecoration(
            labelText: 'Slug (opsional)',
            helperText: 'Kosongkan untuk dibuat otomatis dari nama',
          ),
        ),
      ],
    );
  }

  Widget _priceStockSection() {
    return _section(
      icon: Icons.sell_outlined,
      title: 'Harga dan stok',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  prefixText: 'Rp ',
                ),
                validator: (v) => _number(v, 'Harga'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _stockC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok'),
                validator: (v) => _number(v, 'Stok'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statusSection() {
    return _section(
      icon: Icons.toggle_on_outlined,
      title: 'Status',
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Produk aktif'),
          subtitle: Text(
            _active ? 'Tampil di daftar produk' : 'Disembunyikan dari daftar',
          ),
          value: _active,
          onChanged: (v) => setState(() => _active = v),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _imageSection(),
                  _basicSection(),
                  if (!_isEdit) _identitySection(),
                  _priceStockSection(),
                  _statusSection(),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(_isEdit ? Icons.save_outlined : Icons.add),
                      label: Text(
                        _isEdit ? 'Simpan perubahan' : 'Tambah produk',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
