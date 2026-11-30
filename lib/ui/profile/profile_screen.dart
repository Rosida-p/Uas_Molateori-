import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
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

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(90, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (ok == true) _logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          // State: loading
          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // State: error
          if (_viewModel.errorMessage != null) {
            return SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off_rounded,
                          size: 72, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(_viewModel.errorMessage!,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 20),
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
              ),
            );
          }

          // State: empty
          final user = _viewModel.user;
          if (user == null) {
            return const Center(child: Text('Data profil tidak ada'));
          }

          // State: success
          final hasAvatar =
              user.avatar != null && user.avatar!.startsWith('http');

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header gradasi + avatar
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 32,
                    bottom: 40,
                  ),
                  decoration: const BoxDecoration(
                    gradient: AppTheme.gradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 54,
                          backgroundColor: const Color(0xFFE0E7FF),
                          backgroundImage:
                              hasAvatar ? NetworkImage(user.avatar!) : null,
                          child: hasAvatar
                              ? null
                              : const Icon(Icons.person,
                                  size: 56, color: AppTheme.primary),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.fullName ?? user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _item(Icons.phone, 'Telepon', user.phone,
                                Colors.green),
                            _divider(),
                            _item(Icons.wc, 'Gender', user.gender,
                                Colors.pink),
                            _divider(),
                            _item(Icons.cake, 'Tanggal lahir', user.birthDate,
                                Colors.orange),
                            _divider(),
                            _item(Icons.home, 'Alamat', user.address,
                                Colors.blue),
                            _divider(),
                            _item(Icons.location_city, 'Kota', user.city,
                                Colors.teal),
                            _divider(),
                            _item(Icons.map, 'Provinsi', user.province,
                                Colors.deepPurple),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.logout),
                        label: const Text('Logout',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        onPressed: _confirmLogout,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _divider() =>
      Divider(height: 1, indent: 72, color: Colors.grey.shade200);

  // Satu baris info; kalau datanya kosong tampil "-"
  Widget _item(IconData icon, String label, String? value, Color color) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      subtitle: Text(
        (value == null || value.isEmpty) ? '-' : value,
        style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
      ),
    );
  }
}
