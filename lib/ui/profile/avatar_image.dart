import 'package:flutter/material.dart';

// Foto profil bulat.
// Di web (Chrome), gambar dari server lain bisa diblokir CORS kalau dimuat
// biasa. Strategi "prefer" memakai elemen <img> milik browser sebagai
// cadangan, jadi foto tetap tampil.
class AvatarImage extends StatelessWidget {
  final String? url;
  final double radius;

  const AvatarImage({super.key, this.url, this.radius = 56});

  @override
  Widget build(BuildContext context) {
    final placeholder = CircleAvatar(
      radius: radius,
      child: Icon(Icons.person, size: radius),
    );

    final link = url;
    if (link == null || !link.startsWith('http')) return placeholder;

    return ClipOval(
      child: SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: Image.network(
          link,
          fit: BoxFit.cover,
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
          errorBuilder: (_, _, _) => placeholder,
        ),
      ),
    );
  }
}
