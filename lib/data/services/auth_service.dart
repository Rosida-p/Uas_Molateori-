import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user.dart';
import 'api_endpoints.dart';

class AuthService {
  Map<String, String> _headers({String? token}) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // POST /auth/login -> mengembalikan accessToken
  Future<String> login(String username, String password) async {
    final res = await http.post(
      Uri.parse(ApiEndpoints.login),
      headers: _headers(),
      body: jsonEncode({
        'username': username,
        'password': password,
        'expiresInMins': 60,
      }),
    );

    final body = jsonDecode(res.body);
    if (res.statusCode == 200 && body['accessToken'] != null) {
      return body['accessToken'];
    }
    throw Exception(body['message'] ?? 'Login gagal');
  }

  // GET /auth/me -> mengembalikan data user
  Future<User> getProfile(String token) async {
    final res = await http.get(
      Uri.parse(ApiEndpoints.profile),
      headers: _headers(token: token),
    );

    final body = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return User.fromJson(body);
    }
    throw Exception(body['message'] ?? 'Gagal memuat profil');
  }

  // DummyJSON tidak punya endpoint logout,
  // jadi cukup hapus token lokal (dilakukan di AuthRepository)
  Future<void> logout(String token) async {}
}
