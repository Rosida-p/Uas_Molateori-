class ApiEndpoints {
  // ---------- DummyJSON ----------
  static const String dummyBase = 'https://dummyjson.com';

  // Auth
  static const String login = '$dummyBase/auth/login';
  static const String profile = '$dummyBase/auth/me';

  // Katalog (todos, dipakai minggu depan)
  static const String todos = '$dummyBase/todos';
}
