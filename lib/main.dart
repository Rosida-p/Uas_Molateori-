import 'package:flutter/material.dart';
import 'ui/splash/splash_screen.dart';
import 'ui/login/login_screen.dart';
import 'ui/register/register_screen.dart';
import 'ui/profile/profile_screen.dart';
import 'ui/theme/app_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mola App',
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}