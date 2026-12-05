import 'dart:typed_data';

// Gambar yang dipilih pengguna, siap dikirim ke server
class UploadImage {
  final Uint8List bytes;
  final String name;

  UploadImage({required this.bytes, required this.name});
}
