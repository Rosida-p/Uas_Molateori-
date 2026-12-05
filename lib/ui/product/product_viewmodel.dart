import 'package:flutter/foundation.dart';

import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/models/category.dart';
import '../../data/models/upload_image.dart';
import '../../data/repositories/auth_repository.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _repository = ProductRepository();
  final AuthRepository _authRepository = AuthRepository();
  bool _isAdmin = false;
  bool get isAdmin => _isAdmin;

  List<Product> _products = [];
  Product? _detail;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  String? _errorMessage;
  List<ProductCategory> _categories = [];

  String _keyword = '';
  int? _categoryId;
  int? _minPrice;
  int? _maxPrice;
  int _page = 1;

  List<Product> get products => _products;
  Product? get detail => _detail;
  List<ProductCategory> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;
  int? get categoryId => _categoryId;
  int? get minPrice => _minPrice;
  int? get maxPrice => _maxPrice;

  bool get _hasFilter =>
      _categoryId != null || _minPrice != null || _maxPrice != null;

  // Pilih endpoint sesuai input pengguna
  bool get _useSearch => _keyword.length >= 2 && !_hasFilter;
  bool get _useCategory =>
      _keyword.isEmpty &&
      _categoryId != null &&
      _minPrice == null &&
      _maxPrice == null;

  String _clean(Object e) => e.toString().replaceFirst('Exception: ', '');

  Future<List<Product>> _fetch(int page) {
    if (_useSearch) return _repository.search(_keyword);
    if (_useCategory) return _repository.byCategory(_categoryId!);
    return _repository.getAll(
      search: _keyword.isEmpty ? null : _keyword,
      categoryId: _categoryId,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      page: page,
    );
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    _page = 1;
    notifyListeners();

    try {
      _products = await _fetch(1);
      // Pagination hanya untuk GET /products biasa
      _hasMore = !_useSearch && !_useCategory && _products.isNotEmpty;
    } catch (e) {
      _errorMessage = _clean(e);
      _products = [];
      _hasMore = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final next = await _fetch(_page + 1);
      final ids = _products.map((p) => p.id).toSet();
      final fresh = next.where((p) => !ids.contains(p.id)).toList();
      if (fresh.isEmpty) {
        _hasMore = false;
      } else {
        _page++;
        _products = [..._products, ...fresh];
      }
    } catch (_) {
      _hasMore = false;
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> applySearch(String keyword) {
    _keyword = keyword.trim();
    return load();
  }

  Future<void> applyFilter({int? categoryId, int? minPrice, int? maxPrice}) {
    _categoryId = categoryId;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    return load();
  }

  Future<void> loadDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _detail = await _repository.getDetail(id);
    } catch (e) {
      _errorMessage = _clean(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Mengembalikan null kalau berhasil, atau pesan error
  Future<String?> save({
    int? id,
    required Map<String, dynamic> data,
    UploadImage? image,
  }) async {
    try {
      if (id == null) {
        await _repository.create(data, image: image);
      } else {
        await _repository.update(id, data, image: image);
      }
      return null;
    } catch (e) {
      return _clean(e);
    }
  }

  Future<String?> delete(int id) async {
    try {
      await _repository.delete(id);
      return null;
    } catch (e) {
      return _clean(e);
    }
  }

  Future<void> loadCategories() async {
    try {
      _categories = await _repository.getCategories();
    } catch (_) {
      _categories = [];
    }
    notifyListeners();
  }

  // Cek role akun yang sedang login (tombol tambah/edit/hapus cuma untuk admin)
  Future<void> loadRole() async {
    try {
      final user = await _authRepository.getProfile();
      _isAdmin = (user.role ?? '').toLowerCase().contains('admin');
    } catch (_) {
      _isAdmin = false;
    }
    notifyListeners();
  }
}
