import '../models/category.dart';
import '../models/product.dart';
import '../models/upload_image.dart';
import '../services/product_service.dart';
import '../services/token_storage.dart';

class ProductRepository {
  final ProductService _service = ProductService();

  Future<String> _token() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Belum login');
    }
    return token;
  }

  Future<List<Product>> getAll({
    String? search,
    int? categoryId,
    int? minPrice,
    int? maxPrice,
    int page = 1,
  }) => _service.getAll(
    search: search,
    categoryId: categoryId,
    minPrice: minPrice,
    maxPrice: maxPrice,
    page: page,
  );

  Future<Product> getDetail(int id) => _service.getDetail(id);

  Future<List<Product>> search(String keyword) => _service.search(keyword);

  Future<List<Product>> byCategory(int categoryId) =>
      _service.byCategory(categoryId);

  Future<List<ProductCategory>> getCategories() => _service.getCategories();

  Future<void> create(Map<String, dynamic> data, {UploadImage? image}) async =>
      _service.create(await _token(), data, image: image);

  Future<void> update(
    int id,
    Map<String, dynamic> data, {
    UploadImage? image,
  }) async => _service.update(await _token(), id, data, image: image);

  Future<void> delete(int id) async => _service.delete(await _token(), id);
}
