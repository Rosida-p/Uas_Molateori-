import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import 'api_endpoints.dart';

class AuthService {
  // Header untuk semua endpoint
  Map<String, String> _headers({String? token}) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'api-key': ApiEndpoints.apiKey,
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // POST /login -> mengembalikan token
  Future<String> login(String email, String password) async {
    final res = await http.post(
      Uri.parse(ApiEndpoints.login),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );

    final body = jsonDecode(res.body);
    if (res.statusCode == 200 && body['success'] == true) {
      return body['data']['token'];
    }
    throw Exception(body['message'] ?? 'Login gagal');
  }

  // POST /register -> daftar akun baru
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await http.post(
      Uri.parse(ApiEndpoints.register),
      headers: _headers(),
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    final body = jsonDecode(res.body);
    if ((res.statusCode == 200 || res.statusCode == 201) &&
        body['success'] == true) {
      return;
    }
    throw Exception(body['message'] ?? 'Registrasi gagal');
  }

  // GET /profile -> mengembalikan data user
  Future<User> getProfile(String token) async {
    final res = await http.get(
      Uri.parse(ApiEndpoints.profile),
      headers: _headers(token: token),
    );

    final body = jsonDecode(res.body);
    if (res.statusCode == 200 && body['success'] == true) {
      return User.fromJson(body['data']);
    }
    throw Exception(body['message'] ?? 'Gagal memuat profil');
  }

  // POST /logout -> hapus token di server
  Future<void> logout(String token) async {
    await http.post(
      Uri.parse(ApiEndpoints.logout),
      headers: _headers(token: token),
    );
  }
}