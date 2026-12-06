import 'package:flutter/material.dart';

import '../product/product_list_screen.dart';
import 'avatar_image.dart';
import 'edit_profile_screen.dart';
import 'profile_viewmodel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _viewModel = ProfileViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.loadProfile();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await _viewModel.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          // State: loading
          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // State: error
          if (_viewModel.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_viewModel.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _viewModel.loadProfile,
                      child: const Text('Coba lagi'),
                    ),
                    TextButton(
                      onPressed: _logout,
                      child: const Text('Login ulang'),
                    ),
                  ],
                ),
              ),
            );
          }

          // State: empty
          final user = _viewModel.user;
          if (user == null) {
            return const Center(child: Text('Data profil tidak ada'));
          }

          // State: success
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                AvatarImage(url: user.avatar, radius: 56),
                const SizedBox(height: 16),
                Text(
                  user.fullName ?? user.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(user.email),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      _item(Icons.phone, 'Telepon', user.phone),
                      _item(Icons.wc, 'Gender', user.gender),
                      _item(Icons.cake, 'Tanggal lahir', user.birthDate),
                      _item(Icons.home, 'Alamat', user.address),
                      _item(Icons.location_city, 'Kota', user.city),
                      _item(Icons.map, 'Provinsi', user.province),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Profile'),
                    onPressed: () async {
                      final updated = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(user: user),
                        ),
                      );
                      if (updated == true) _viewModel.loadProfile();
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.storefront),
                    label: const Text('Lihat Produk'),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductListScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    onPressed: _logout,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Satu baris info; kalau datanya kosong tampil "-"
  Widget _item(IconData icon, String label, String? value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text((value == null || value.isEmpty) ? '-' : value),
    );
  }
}
