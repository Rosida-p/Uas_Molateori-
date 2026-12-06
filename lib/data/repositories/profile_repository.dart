import '../models/upload_image.dart';
import '../services/profile_service.dart';
import '../services/token_storage.dart';

class ProfileRepository {
  final ProfileService _service = ProfileService();

  Future<void> update(Map<String, dynamic> data, {UploadImage? avatar}) async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('Belum login');
    }
    await _service.update(token, data, avatar: avatar);
  }

  Future<void> deleteAvatar() async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('Belum login');
    }
    await _service.deleteAvatar(token);
  }
}
