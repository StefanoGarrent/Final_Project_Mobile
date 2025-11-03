import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import '../services/auth_provider.dart';
import 'order_list_page.dart';
import '../models/app_user.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _usernameController = TextEditingController();
  final _nomorHpController = TextEditingController();
  final _kesanPesanController = TextEditingController();
  final _passwordController = TextEditingController();
  XFile? _pickedImage;
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _nomorHpController.dispose();
    _kesanPesanController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _loadProfileData() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user != null) {
      _usernameController.text = auth.user!.username;
      _nomorHpController.text = auth.user!.nomorHp ?? '';
      _kesanPesanController.text = auth.user!.kesanPesan ?? '';
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
      if (image != null) {
        setState(() {
          _pickedImage = image;
        });
      }
    } catch (e) {}
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.user;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }
    String? newAvatarPath;
    try {
      if (_pickedImage != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = 'profile_pic_${currentUser.id}.jpg';
        final newPath = '${appDir.path}/$fileName';
        await File(_pickedImage!.path).copy(newPath);
        newAvatarPath = newPath;
      }

      final updatedUser = AppUser(
        id: currentUser.id,
        email: currentUser.email,
        username: _usernameController.text.trim(),
        nomorHp: _nomorHpController.text.trim(),
        kesanPesan: _kesanPesanController.text.trim(),
        avatarUrl: newAvatarPath ?? currentUser.avatarUrl,
      );

      final String result = await authProvider.updateProfile(updatedUser);
      if (result == 'sukses') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Profil berhasil diperbarui!'),
              backgroundColor: Colors.green));
          setState(() {
            _isEditing = false;
            _pickedImage = null;
          });
        }
      } else {
        throw Exception(result);
      }
    } catch (e) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updatePassword() async {
    final newPassword = _passwordController.text.trim();
    if (newPassword.isEmpty) return;
    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Password minimal 6 karakter.'),
          backgroundColor: Colors.red));
      return;
    }
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final String result = await authProvider.updatePassword(newPassword);
    if (result == 'sukses') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Password berhasil diganti!'),
            backgroundColor: Colors.green));
        _passwordController.clear();
        setState(() {
          _isEditing = false;
        });
      }
    } else {}
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_isEditing ? 'Ubah Profil' : 'Profil Saya'),
            actions: [
              _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : _isEditing
                      ? TextButton(
                          onPressed: () {
                            setState(() {
                              _isEditing = false;
                              _pickedImage = null;
                            });
                          },
                          child: Text('Batal',
                              style: TextStyle(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                  fontWeight: FontWeight.w600)),
                        )
                      : IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            _loadProfileData();
                            setState(() {
                              _isEditing = true;
                            });
                          },
                        )
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _isEditing
                  ? _buildForm(auth)
                  : _buildStaticInfo(auth),
        );
      },
    );
  }

  Widget _buildStaticInfo(AuthProvider auth) {
    final user = auth.user;
    if (user == null) {
      return const Center(child: Text('User tidak ditemukan.'));
    }
    final avatarPath = user.avatarUrl;

    Widget buildInfoRow(IconData icon, String label, String value) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 0),
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label),
        subtitle: Text(
          value.isEmpty ? '-' : value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w500),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[300],
              backgroundImage: (avatarPath != null && avatarPath.isNotEmpty)
                  ? FileImage(File(avatarPath))
                  : null,
              child: (avatarPath == null || avatarPath.isEmpty)
                  ? const Icon(Icons.person, size: 50, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
            leading: Icon(Icons.receipt_long_outlined,
                color: Theme.of(context).colorScheme.primary),
            title: const Text("Daftar Pesanan"),
            subtitle: const Text("Lihat riwayat checkout Anda"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OrderListPage()),
              );
            },
          ),
          const Divider(),
          buildInfoRow(Icons.person_outline, "Username", user.username),
          buildInfoRow(Icons.email_outlined, "Email", user.email),
          buildInfoRow(Icons.phone_outlined, "Nomor HP", user.nomorHp ?? ''),
          buildInfoRow(
              Icons.notes_outlined, "Kesan dan Pesan", user.kesanPesan ?? ''),
        ],
      ),
    );
  }

  Widget _buildForm(AuthProvider auth) {
    final avatarPath = auth.user?.avatarUrl;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[300],
              backgroundImage: _pickedImage != null
                  ? FileImage(File(_pickedImage!.path))
                  : (avatarPath != null && avatarPath.isNotEmpty)
                      ? FileImage(File(avatarPath))
                      : null,
              child: (_pickedImage == null &&
                      (avatarPath == null || avatarPath.isEmpty))
                  ? const Icon(Icons.person, size: 50, color: Colors.white)
                  : null,
            ),
          ),
          Center(
            child: TextButton(
              onPressed: _pickImage,
              child: const Text('Ganti Foto Profil'),
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: Key(auth.user?.email ?? ''),
            initialValue: auth.user?.email ?? 'Tidak ada email',
            decoration: const InputDecoration(
                labelText: 'Email',
                filled: true,
                fillColor: Color(0xFFf0f0f0)),
            readOnly: true,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nomorHpController,
            decoration: const InputDecoration(labelText: 'Nomor HP'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _kesanPesanController,
            decoration: const InputDecoration(labelText: 'Kesan dan Pesan'),
            minLines: 3,
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _updateProfile,
            child: const Text('Simpan Perubahan Biodata'),
          ),
          const Divider(height: 48, thickness: 1),
          Text(
            'Ganti Password',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(
                labelText: 'Password Baru (Kosongi jika tidak ingin ganti)'),
            obscureText: true,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _updatePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surface,
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              side: BorderSide(color: Colors.grey[400]!),
            ),
            child: const Text('Simpan Password Baru'),
          ),
        ],
      ),
    );
  }
}
