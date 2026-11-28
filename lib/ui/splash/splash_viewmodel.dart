import '../../data/repositories/auth_repository.dart';

class SplashViewModel {
  final AuthRepository _repository = AuthRepository();

  // Menentukan layar tujuan setelah splash selesai
  Future<String> getNextRoute() async {
    // Beri waktu animasi Lottie tampil
    await Future.delayed(const Duration(seconds: 10));

    final hasToken = await _repository.hasToken();
    if (!hasToken) return '/login';

    // Pastikan token masih berlaku dengan mencoba ambil profil
    try {
      await _repository.getProfile();
      return '/profile';
    } catch (_) {
      // Token kedaluwarsa atau tidak valid
      await _repository.logout();
      return '/login';
    }
  }
}