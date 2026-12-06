import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/upload_image.dart';
import '../../data/models/user.dart';
import 'avatar_image.dart';
import 'edit_profile_viewmodel.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _viewModel = EditProfileViewModel();
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameC;
  late final TextEditingController _fullNameC;
  late final TextEditingController _phoneC;
  late final TextEditingController _addressC;
  late final TextEditingController _cityC;
  late final TextEditingController _provinceC;
  late final TextEditingController _postalC;

  String? _gender;
  DateTime? _birthDate;
  UploadImage? _newAvatar;

  // Nilai gender yang dikirim ke API (sesuaikan dengan docs kalau berbeda)
  static const _genderOptions = {'male': 'Laki-laki', 'female': 'Perempuan'};

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _nameC = TextEditingController(text: u.name);
    _fullNameC = TextEditingController(text: u.fullName ?? '');
    _phoneC = TextEditingController(text: u.phone ?? '');
    _addressC = TextEditingController(text: u.address ?? '');
    _cityC = TextEditingController(text: u.city ?? '');
    _provinceC = TextEditingController(text: u.province ?? '');
    _postalC = TextEditingController(text: u.postalCode ?? '');
    _gender = (u.gender == null || u.gender!.isEmpty) ? null : u.gender;
    if (u.birthDate != null && u.birthDate!.length >= 10) {
      _birthDate = DateTime.tryParse(u.birthDate!.substring(0, 10));
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _fullNameC.dispose();
    _phoneC.dispose();
    _addressC.dispose();
    _cityC.dispose();
    _provinceC.dispose();
    _postalC.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickAvatar() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    var name = file.name;
    if (!name.contains('.')) name = '$name.jpg';

    if (!mounted) return;
    setState(() => _newAvatar = UploadImage(bytes: bytes, name: name));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = <String, dynamic>{
      'name': _nameC.text.trim(),
      'phone': _phoneC.text.trim(),
      'full_name': _fullNameC.text.trim(),
      'address': _addressC.text.trim(),
      'city': _cityC.text.trim(),
      'province': _provinceC.text.trim(),
      'postal_code': _postalC.text.trim(),
      if (_gender != null) 'gender': _gender,
      if (_birthDate != null) 'birth_date': _fmtDate(_birthDate!),
    };

    final error = await _viewModel.save(data, avatar: _newAvatar);
    if (!mounted) return;

    if (error == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profil diperbarui')));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _deleteAvatar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus foto profil?'),
        content: const Text('Foto profil akan dihapus dari akunmu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final error = await _viewModel.deleteAvatar();
    if (!mounted) return;

    if (error == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Foto profil dihapus')));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final oldAvatar = widget.user.avatar;
    final hasOldAvatar = oldAvatar != null && oldAvatar.startsWith('http');

    // Kalau gender dari server di luar pilihan, tetap ditampilkan
    final genderItems = <String, String>{
      ..._genderOptions,
      if (_gender != null && !_genderOptions.containsKey(_gender))
        _gender!: _gender!,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final saving = _viewModel.isSaving;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: saving ? null : _pickAvatar,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        _newAvatar != null
                            ? CircleAvatar(
                                radius: 56,
                                backgroundImage: MemoryImage(_newAvatar!.bytes),
                              )
                            : AvatarImage(url: oldAvatar, radius: 56),
                        const CircleAvatar(
                          radius: 18,
                          child: Icon(Icons.camera_alt, size: 18),
                        ),
                      ],
                    ),
                  ),
                  if (hasOldAvatar && _newAvatar == null)
                    TextButton.icon(
                      onPressed: saving ? null : _deleteAvatar,
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text(
                        'Hapus foto',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameC,
                    decoration: const InputDecoration(
                      labelText: 'Nama',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _required(v, 'Nama'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _fullNameC,
                    decoration: const InputDecoration(
                      labelText: 'Nama lengkap',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneC,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telepon',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: _gender,
                    decoration: const InputDecoration(
                      labelText: 'Gender',
                      border: OutlineInputBorder(),
                    ),
                    items: genderItems.entries
                        .map((e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _gender = v),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal lahir',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _birthDate == null ? '-' : _fmtDate(_birthDate!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressC,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Alamat',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cityC,
                    decoration: const InputDecoration(
                      labelText: 'Kota',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _provinceC,
                    decoration: const InputDecoration(
                      labelText: 'Provinsi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _postalC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Kode pos',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: saving ? null : _submit,
                      child: saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
