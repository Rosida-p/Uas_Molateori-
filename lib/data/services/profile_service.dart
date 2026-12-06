import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/upload_image.dart';
import 'api_endpoints.dart';

class ProfileService {
  Map<String, String> _headers({required String token, bool json = false}) => {
        'Accept': 'application/json',
        'api-key': ApiEndpoints.apiKey,
        if (json) 'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  // Lempar Exception kalau status bukan 2xx
  void _check(http.Response res, String fallback) {
    dynamic body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {
      body = null;
    }

    final ok = res.statusCode >= 200 && res.statusCode < 300;
    if (ok) return;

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
    throw Exception(message ?? '$fallback (${res.statusCode})');
  }

  // Update profil:
  // 1) PUT  /profile         -> data teks (nama, alamat, dst.)
  // 2) POST /profile/avatar  -> foto (kalau ada foto baru)
  Future<void> update(
    String token,
    Map<String, dynamic> data, {
    UploadImage? avatar,
  }) async {
    final res = await http.put(
      Uri.parse(ApiEndpoints.profile),
      headers: _headers(token: token, json: true),
      body: jsonEncode(data),
    );
    _check(res, 'Gagal menyimpan profil');

    if (avatar != null) {
      await uploadAvatar(token, avatar);
    }
  }

  // POST /profile/avatar (multipart, field: avatar)
  Future<void> uploadAvatar(String token, UploadImage avatar) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiEndpoints.profile}/avatar'),
    );
    req.headers.addAll(_headers(token: token));
    req.files.add(
      http.MultipartFile.fromBytes('avatar', avatar.bytes,
          filename: avatar.name),
    );

    final res = await http.Response.fromStream(await req.send());
    _check(res, 'Gagal mengunggah foto');
  }

  // DELETE /profile/avatar -> hapus foto profil
  Future<void> deleteAvatar(String token) async {
    final res = await http.delete(
      Uri.parse('${ApiEndpoints.profile}/avatar'),
      headers: _headers(token: token),
    );
    _check(res, 'Gagal menghapus foto');
  }
}
