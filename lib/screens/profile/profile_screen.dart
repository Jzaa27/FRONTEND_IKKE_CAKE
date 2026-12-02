
import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/profile_service.dart';
import '../../services/auth_service.dart';
import '../../services/image_service.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color background = Color(0xFF101010);
  static const Color surface = Color(0xFF1B1B1B);
  static const Color surfaceLight = Color(0xFF252525);
  static const Color gold = Color(0xFFD6B779);
  static const Color ivory = Color(0xFFF5F1E8);
  static const Color muted = Color(0xFF999999);
  static const Color danger = Color(0xFFE05B5B);

  UserModel? _user;

  bool _isLoading = true;
  bool _isUploading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ProfileService.getProfile();

      dynamic data = response;

      if (data is Map) {
        data = data['data'] ?? data;

        if (data is Map) {
          data = data['user'] ?? data;
        }
      }

      if (data is! Map) {
        throw Exception('Format data profil tidak valid');
      }

      final user = UserModel.fromJson(
        Map<String, dynamic>.from(data),
      );

      if (!mounted) return;

      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _changeProfileImage() async {
    final image = await ImageService.pickFromGallery();

    if (image == null || !mounted) return;

    setState(() {
      _isUploading = true;
    });

    try {
      await ProfileService.uploadProfileImage(image);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui'),
        ),
      );

      await _loadProfile();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengunggah foto: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _deleteProfileImage() async {
    final confirmed = await _showConfirmationDialog(
      title: 'Hapus Foto Profil?',
      message: 'Foto profil akan dihapus dari akun kamu.',
      confirmText: 'Hapus Foto',
      isDanger: true,
    );

    if (confirmed != true) return;

    try {
      await ProfileService.deleteProfileImage();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil dihapus'),
        ),
      );

      await _loadProfile();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus foto: $e'),
        ),
      );
    }
  }

  Future<bool?> _showConfirmationDialog({
    required String title,
    required String message,
    required String confirmText,
    bool isDanger = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isDanger
                      ? Icons.warning_amber_rounded
                      : Icons.logout_rounded,
                  color: isDanger ? danger : gold,
                  size: 42,
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ivory,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: muted,
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ivory,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDanger ? danger : gold,
                          foregroundColor:
                              isDanger ? Colors.white : background,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          confirmText,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Foto Profil',
                  style: TextStyle(
                    color: ivory,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                _buildSheetOption(
                  icon: Icons.photo_library_outlined,
                  title: 'Ganti Foto Profil',
                  onTap: () {
                    Navigator.pop(context);
                    _changeProfileImage();
                  },
                ),
                if (_user?.imageUrl != null &&
                    _user!.imageUrl!.isNotEmpty)
                  _buildSheetOption(
                    icon: Icons.delete_outline,
                    title: 'Hapus Foto Profil',
                    color: danger,
                    onTap: () {
                      Navigator.pop(context);
                      _deleteProfileImage();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSheetOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = ivory,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: muted,
      ),
    );
  }

  Future<void> _editProfile() async {
    if (_user == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          user: _user!,
        ),
      ),
    );

    if (!mounted) return;

    _loadProfile();
  }

  Future<void> _logout() async {
    final confirmed = await _showConfirmationDialog(
      title: 'Keluar dari Akun?',
      message: 'Kamu perlu login kembali untuk mengakses akun ini.',
      confirmText: 'Logout',
    );

    if (confirmed != true) return;

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal logout: $e'),
        ),
      );
    }
  }

  Widget _buildInfo({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: gold,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    color: ivory,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: const TextStyle(
          color: ivory,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final user = _user!;

    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: gold.withValues(alpha: 0.20),
        ),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF29251D),
            Color(0xFF1B1B1B),
            Color(0xFF171717),
          ],
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gold,
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 53,
                  backgroundColor: surfaceLight,
                  backgroundImage:
                      user.imageUrl != null && user.imageUrl!.isNotEmpty
                          ? NetworkImage(user.imageUrl!)
                          : null,
                  child: user.imageUrl == null || user.imageUrl!.isEmpty
                      ? const Icon(
                          Icons.person_rounded,
                          size: 55,
                          color: gold,
                        )
                      : null,
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: _isUploading ? null : _showImageOptions,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: gold,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: surface,
                        width: 3,
                      ),
                    ),
                    child: _isUploading
                        ? const Padding(
                            padding: EdgeInsets.all(7),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: background,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: background,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ivory,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            user.email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: gold.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: gold,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  user.role == 'admin' ? 'Administrator' : 'Customer',
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Divider(
            color: Colors.white.withValues(alpha: 0.08),
            height: 1,
          ),
          const SizedBox(height: 17),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.workspace_premium_outlined,
                color: gold,
                size: 17,
              ),
              SizedBox(width: 8),
              Text(
                'IKEE Cake Member',
                style: TextStyle(
                  color: ivory,
                  fontSize: 12,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAccountInformation() {
    final user = _user!;

    return Container(
      padding: const EdgeInsets.fromLTRB(17, 20, 17, 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Informasi Akun'),
          _buildInfo(
            icon: Icons.person_outline,
            title: 'Nama Lengkap',
            value: user.name,
          ),
          Divider(
            color: Colors.white.withValues(alpha: 0.06),
            height: 1,
          ),
          _buildInfo(
            icon: Icons.email_outlined,
            title: 'Email',
            value: user.email,
          ),
          Divider(
            color: Colors.white.withValues(alpha: 0.06),
            height: 1,
          ),
          _buildInfo(
            icon: Icons.phone_outlined,
            title: 'Nomor Telepon',
            value: user.phone ?? '-',
          ),
          Divider(
            color: Colors.white.withValues(alpha: 0.06),
            height: 1,
          ),
          _buildInfo(
            icon: Icons.location_on_outlined,
            title: 'Alamat',
            value: user.address ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _editProfile,
        icon: const Icon(Icons.edit_outlined, size: 19),
        label: const Text(
          'Edit Profil',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: background,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout_rounded, size: 19),
        label: const Text(
          'Logout',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: danger,
          side: BorderSide(
            color: danger.withValues(alpha: 0.45),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: danger,
              size: 55,
            ),
            const SizedBox(height: 16),
            const Text(
              'Profil Tidak Dapat Dimuat',
              style: TextStyle(
                color: ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: background,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: ivory,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: ivory,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadProfile,
            tooltip: 'Refresh profil',
            icon: const Icon(
              Icons.refresh_rounded,
              color: gold,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: gold),
            )
          : _errorMessage != null
              ? _buildErrorState()
              : _user == null
                  ? const Center(
                      child: Text(
                        'Data profil tidak ditemukan',
                        style: TextStyle(color: ivory),
                      ),
                    )
                  : RefreshIndicator(
                      color: gold,
                      backgroundColor: surface,
                      onRefresh: _loadProfile,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
                        children: [
                          _buildProfileHeader(),
                          const SizedBox(height: 25),
                          _buildAccountInformation(),
                          const SizedBox(height: 25),
                          _buildEditButton(),
                          const SizedBox(height: 12),
                          _buildLogoutButton(),
                          const SizedBox(height: 25),
                          const Center(
                            child: Text(
                              'IKEE CAKE  •  PREMIUM CAKE EXPERIENCE',
                              style: TextStyle(
                                color: muted,
                                fontSize: 10,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
