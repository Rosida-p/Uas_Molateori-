class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? role;

  // Dari bagian "profile"
  final String? fullName;
  final String? gender;
  final String? birthDate;
  final String? avatar;
  final String? address;
  final String? city;
  final String? province;
  final String? postalCode;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role,
    this.fullName,
    this.gender,
    this.birthDate,
    this.avatar,
    this.address,
    this.city,
    this.province,
    this.postalCode,
  });

  // Menerima isi "data" dari response GET /profile
    factory User.fromJson(Map data) {
    final user = Map<String, dynamic>.from(data['user']);
    final profile = Map<String, dynamic>.from(data['profile'] ?? {});

    // Server mengirim path ("avatars/x.jpg") dan/atau avatar_url (link penuh).
    // Layar profil butuh link penuh yang diawali http.
    String? avatar = (profile['avatar_url'] ?? profile['avatar']) as String?;
    if (avatar != null && avatar.isNotEmpty && !avatar.startsWith('http')) {
      avatar = 'https://mola.forloop.my.id/storage/$avatar';
    }

    return User(
      id: user['id'],
      name: user['name'],
      email: user['email'],
      phone: user['phone'],
      role: user['role'],
      fullName: profile['full_name'],
      gender: profile['gender'],
      birthDate: profile['birth_date'],
      avatar: avatar,
      address: profile['address'],
      city: profile['city'],
      province: profile['province'],
      postalCode: profile['postal_code'],
    );
  }
}