class ApiEndpoints {
  // ---------- Mola Store API (login, profile, logout) ----------
  static const String molaBase = 'https://mola.forloop.my.id/api';
  static const String apiKey = 'moL@-2026';

  static const String register = '$molaBase/register';
  static const String login = '$molaBase/login';
  static const String logout = '$molaBase/logout';
  static const String profile = '$molaBase/profile';

  // ---------- DummyJSON (todos, dipakai minggu depan) ----------
  static const String dummyBase = 'https://dummyjson.com';
  static const String todos = '$dummyBase/todos';
}