import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Menampilkan gambar produk (jpg/png/svg) dengan placeholder kalau kosong atau gagal
class ProductImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.url,
    this.width,
    required this.height,
    this.fit = BoxFit.cover,
  });

  bool get _valid => url != null && url!.startsWith('http');

  bool get _isSvg => url!.toLowerCase().split('?').first.endsWith('.svg');

  Widget _placeholder(IconData icon) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      child: Icon(icon, size: height > 100 ? 64 : 28),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Produk tanpa gambar
    if (!_valid) return _placeholder(Icons.inventory_2);

    final broken = _placeholder(Icons.image_not_supported);

    if (_isSvg && !kIsWeb) {
      return SvgPicture.network(
        url!,
        width: width,
        height: height,
        fit: fit,
        placeholderBuilder: (_) => SizedBox(
          width: width,
          height: height,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        errorBuilder: (_, __, ___) => broken,
      );
    }

    return Image.network(
      url!,
      width: width,
      height: height,
      fit: fit,
      // Di web: pakai elemen HTML supaya gambar dari server lain tidak diblok CORS
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (_, __, ___) => broken,
    );
  }
}
