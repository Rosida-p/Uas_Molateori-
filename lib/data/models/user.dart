class User {
  final int id;
  final String name; // diisi dari username
  final String email;
  final String? phone;
  final String? role;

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

  // Menerima response GET /auth/me dari DummyJSON
  factory User.fromJson(Map<String, dynamic> json) {
    final addr = Map<String, dynamic>.from(json['address'] ?? {});

    final firstName = (json['firstName'] ?? '').toString();
    final lastName = (json['lastName'] ?? '').toString();
    final full = '$firstName $lastName'.trim();

    return User(
      id: json['id'],
      name: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      role: json['role']?.toString(),
      fullName: full.isEmpty ? null : full,
      gender: json['gender']?.toString(),
      birthDate: json['birthDate']?.toString(),
      avatar: json['image']?.toString(),
      address: addr['address']?.toString(),
      city: addr['city']?.toString(),
      province: addr['state']?.toString(),
      postalCode: addr['postalCode']?.toString(),
    );
  }
}
