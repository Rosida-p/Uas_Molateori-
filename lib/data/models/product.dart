class Product {
  final int id;
  final int? categoryId;
  final String? categoryName;
  final String name;
  final String? slug;
  final String? sku;
  final String? description;
  final double price;
  final int stock;
  final bool isActive;
  final String? image;

  Product({
    required this.id,
    this.categoryId,
    this.categoryName,
    required this.name,
    this.slug,
    this.sku,
    this.description,
    required this.price,
    required this.stock,
    required this.isActive,
    this.image,
  });

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? double.tryParse(v.toString())?.toInt();
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final active = json['is_active'];

    // Kategori bisa berupa field biasa atau objek bersarang
    final cat = json['category'];
    int? catId = _toInt(json['category_id']);
    String? catName = json['category_name']?.toString();
    if (cat is Map) {
      catId ??= _toInt(cat['id']);
      catName ??= cat['name']?.toString();
    } else if (cat is String) {
      catName ??= cat;
    }

    return Product(
      id: _toInt(json['id']) ?? 0,
      categoryId: catId,
      categoryName: catName,
      name: (json['name'] ?? '').toString(),
      slug: json['slug']?.toString(),
      sku: json['sku']?.toString(),
      description: json['description']?.toString(),
      price: _toDouble(json['price']),
      stock: _toInt(json['stock']) ?? 0,
      isActive: active == null
          ? true
          : (active == true || active.toString() == '1'),
      image: (json['image_url'] ?? json['image'])?.toString(),
    );
  }

  bool get hasImage => image != null && image!.startsWith('http');

  // Contoh: "Laptop (ID 1)", atau salah satunya kalau hanya ada satu
  String? get categoryText {
    if (categoryName != null && categoryId != null) {
      return '$categoryName (ID $categoryId)';
    }
    return categoryName ?? categoryId?.toString();
  }

  // Contoh: 5299000 -> "Rp 5.299.000"
  String get priceText {
    final s = price.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }
}
