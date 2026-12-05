import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/product.dart';
import '../models/upload_image.dart';
import 'api_endpoints.dart';

class ProductService {
  String get _base => '${ApiEndpoints.molaBase}/products';

  Map<String, String> _headers({String? token, bool json = false}) => {
    'Accept': 'application/json',
    'api-key': ApiEndpoints.apiKey,
    if (json) 'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // Decode response, lempar Exception kalau status bukan 2xx
  dynamic _decode(http.Response res) {
    dynamic body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {
      body = null;
    }

    final ok = res.statusCode >= 200 && res.statusCode < 300;
    if (ok) return body;

    String? message;
    if (body is Map) {
      message = body['message']?.toString();
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        message = first is List && first.isNotEmpty
            ? first.first.toString()
            : first.toString();
      }
    }
    if (res.statusCode == 401 || res.statusCode == 403) {
      message ??= 'Aksi ini butuh akun admin';
    }
    throw Exception(message ?? 'Permintaan gagal (${res.statusCode})');
  }

  List<Product> _parseList(dynamic body) {
    dynamic data = body is Map ? (body['data'] ?? body['products']) : body;
    if (data is Map) {
      data = data['data'] ?? data['products'] ?? data['items'];
    }
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Product _parseOne(dynamic body) {
    dynamic data = body is Map ? (body['data'] ?? body) : body;
    if (data is Map && data['product'] is Map) data = data['product'];
    return Product.fromJson(Map<String, dynamic>.from(data as Map));
  }

  // GET /products?search=&category_id=&min_price=&max_price=&page=
  Future<List<Product>> getAll({
    String? search,
    int? categoryId,
    int? minPrice,
    int? maxPrice,
    int page = 1,
  }) async {
    final params = <String, String>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (categoryId != null) 'category_id': '$categoryId',
      if (minPrice != null) 'min_price': '$minPrice',
      if (maxPrice != null) 'max_price': '$maxPrice',
      'page': '$page',
    };
    final uri = Uri.parse(_base).replace(queryParameters: params);
    final res = await http.get(uri, headers: _headers());
    return _parseList(_decode(res));
  }

  // GET /products/{id}
  Future<Product> getDetail(int id) async {
    final res = await http.get(Uri.parse('$_base/$id'), headers: _headers());
    return _parseOne(_decode(res));
  }

  // GET /products/search?keyword=
  Future<List<Product>> search(String keyword) async {
    final uri = Uri.parse('$_base/search')
        .replace(queryParameters: {'keyword': keyword});
    final res = await http.get(uri, headers: _headers());
    return _parseList(_decode(res));
  }

  // GET /products/category/{categoryId}
  Future<List<Product>> byCategory(int categoryId) async {
    final res = await http.get(
      Uri.parse('$_base/category/$categoryId'),
      headers: _headers(),
    );
    return _parseList(_decode(res));
  }

  // GET /categories
  Future<List<ProductCategory>> getCategories() async {
    final res = await http.get(
      Uri.parse('${ApiEndpoints.molaBase}/categories'),
      headers: _headers(),
    );
    final body = _decode(res);
    final data = body is Map ? body['data'] : null;
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((e) => ProductCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  // Kirim multipart/form-data (dipakai kalau ada gambar).
  // Content-Type sengaja tidak diisi, boundary dibuat otomatis oleh http.
  Future<void> _sendMultipart({
    required Uri uri,
    required String token,
    required Map<String, dynamic> data,
    required UploadImage image,
  }) async {
    final req = http.MultipartRequest('POST', uri);
    req.headers.addAll(_headers(token: token));

    data.forEach((key, value) {
      if (value == null) return;
      req.fields[key] = value is bool ? (value ? '1' : '0') : value.toString();
    });

    req.files.add(
      http.MultipartFile.fromBytes('image', image.bytes, filename: image.name),
    );

    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    _decode(res);
  }

  // POST /products (API Key + Admin Token)
  Future<void> create(
    String token,
    Map<String, dynamic> data, {
    UploadImage? image,
  }) async {
    if (image != null) {
      return _sendMultipart(
        uri: Uri.parse(_base),
        token: token,
        data: data,
        image: image,
      );
    }

    final res = await http.post(
      Uri.parse(_base),
      headers: _headers(token: token, json: true),
      body: jsonEncode(data),
    );
    _decode(res);
  }

  // PUT /products/{id} (API Key + Admin Token)
  Future<void> update(
    String token,
    int id,
    Map<String, dynamic> data, {
    UploadImage? image,
  }) async {
    if (image != null) {
      // Sesuai docs: ganti gambar lewat POST multipart + _method=PUT
      return _sendMultipart(
        uri: Uri.parse('$_base/$id'),
        token: token,
        data: {...data, '_method': 'PUT'},
        image: image,
      );
    }

    final res = await http.put(
      Uri.parse('$_base/$id'),
      headers: _headers(token: token, json: true),
      body: jsonEncode(data),
    );
    _decode(res);
  }

  // DELETE /products/{id} (API Key + Admin Token)
  Future<void> delete(String token, int id) async {
    final res = await http.delete(
      Uri.parse('$_base/$id'),
      headers: _headers(token: token),
    );
    _decode(res);
  }
}
