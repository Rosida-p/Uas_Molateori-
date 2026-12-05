import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

class AuthRepository {
  final AuthService _service = AuthService();

  // Login: kirim ke API, lalu simpan token
  Future<void> login(String email, String password) async {
    final token = await _service.login(email, password);
    await TokenStorage.saveToken(token);
  }

  // Register: kirim data pendaftaran ke API
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _service.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  // Cek apakah ada token tersimpan (dipakai Splash)
  Future<bool> hasToken() async {
    final token = await TokenStorage.getToken();
    return token != null && token.isNotEmpty;
  }

  // Ambil profil memakai token tersimpan
  Future<User> getProfile() async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('Belum login');
    }
    return _service.getProfile(token);
  }

  // Logout: beritahu server, lalu hapus token lokal
  Future<void> logout() async {
    final token = await TokenStorage.getToken();
    try {
      if (token != null) {
        await _service.logout(token);
      }
    } catch (_) {
      // Kalau server gagal dihubungi, token lokal tetap dihapus
    }
    await TokenStorage.clearToken();
  }
}