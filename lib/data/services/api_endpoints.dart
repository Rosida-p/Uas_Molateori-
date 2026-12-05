class ApiEndpoints {
  // ---------- Mola Store API ----------
  static const String molaBase = 'https://mola.forloop.my.id/api';
  static const String apiKey = 'moL@-2026';

  // Authentication
  static const String register = '$molaBase/register';
  static const String login = '$molaBase/login';
  static const String logout = '$molaBase/logout';

  // Profile
  static const String profile = '$molaBase/profile';

  // Product
  static const String products = '$molaBase/products';
}