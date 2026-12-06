import 'package:flutter/foundation.dart';

import '../../data/models/upload_image.dart';
import '../../data/repositories/profile_repository.dart';

class EditProfileViewModel extends ChangeNotifier {
  final ProfileRepository _repository = ProfileRepository();

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  // Mengembalikan null kalau berhasil, atau pesan error
  Future<String?> save(
    Map<String, dynamic> data, {
    UploadImage? avatar,
  }) async {
    _isSaving = true;
    notifyListeners();

    String? error;
    try {
      await _repository.update(data, avatar: avatar);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    _isSaving = false;
    notifyListeners();
    return error;
  }

  // Hapus foto profil. Mengembalikan null kalau berhasil, atau pesan error
  Future<String?> deleteAvatar() async {
    _isSaving = true;
    notifyListeners();

    String? error;
    try {
      await _repository.deleteAvatar();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    _isSaving = false;
    notifyListeners();
    return error;
  }
}
