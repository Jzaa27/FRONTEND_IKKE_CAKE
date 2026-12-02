import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/store_model.dart';
import '../../services/store_service.dart';
import '../../services/image_service.dart';

class ManageStoreScreen extends StatefulWidget {
  const ManageStoreScreen({super.key});

  @override
  State<ManageStoreScreen> createState() => _ManageStoreScreenState();
}

class _ManageStoreScreenState extends State<ManageStoreScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _surface = Color(0xFF1B1B1B);
  static const Color _secondarySurface = Color(0xFF252525);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);
  static const Color _danger = Color(0xFFE57373);

  final _formKey = GlobalKey<FormState>();

  final _storeNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankAccountNameController = TextEditingController();
  final _bankAccountNumberController = TextEditingController();

  StoreModel? _store;
  File? _qrisImage;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isUploadingQris = false;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final response = await StoreService.getStore();
      final data = response['data'];

      if (data == null) {
        throw Exception('Data toko tidak ditemukan');
      }

      final store = StoreModel.fromJson(data);

      _store = store;

      _storeNameController.text = store.storeName;
      _descriptionController.text = store.description ?? '';
      _addressController.text = store.address ?? '';
      _phoneController.text = store.phone ?? '';
      _latitudeController.text = store.latitude?.toString() ?? '';
      _longitudeController.text = store.longitude?.toString() ?? '';
      _bankNameController.text = store.bankName ?? '';
      _bankAccountNameController.text = store.bankAccountName ?? '';
      _bankAccountNumberController.text = store.bankAccountNumber ?? '';
    } catch (e) {
      _showMessage('Gagal mengambil data toko: $e');
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final response = await StoreService.updateStore({
        'store_name': _storeNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'latitude': _latitudeController.text.trim().isEmpty
            ? null
            : double.parse(_latitudeController.text.trim()),
        'longitude': _longitudeController.text.trim().isEmpty
            ? null
            : double.parse(_longitudeController.text.trim()),
        'bank_name': _bankNameController.text.trim(),
        'bank_account_name': _bankAccountNameController.text.trim(),
        'bank_account_number': _bankAccountNumberController.text.trim(),
      });

      _showMessage(response['message'] ?? 'Informasi toko berhasil diperbarui');

      await _loadStore();
    } catch (e) {
      _showMessage('Gagal menyimpan informasi toko: $e');
    }

    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _pickQrisImage() async {
    final image = await ImageService.pickFromGallery();

    if (image == null || !mounted) return;

    setState(() => _qrisImage = image);
  }

  Future<void> _uploadQris() async {
    if (_qrisImage == null) {
      _showMessage('Pilih gambar QRIS terlebih dahulu');
      return;
    }

    setState(() => _isUploadingQris = true);

    try {
      final response = await StoreService.uploadQris(image: _qrisImage!);

      if (!mounted) return;

      setState(() => _qrisImage = null);

      _showMessage(response['message'] ?? 'QRIS berhasil diperbarui');

      await _loadStore();
    } catch (e) {
      _showMessage('Gagal mengupload QRIS: $e');
    }

    if (mounted) {
      setState(() => _isUploadingQris = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _gold, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ivory,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(title: title, subtitle: subtitle, icon: icon),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: _ivory, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon == null ? null : Icon(icon, color: _muted, size: 19),
          labelStyle: const TextStyle(color: _muted, fontSize: 13),
          hintStyle: const TextStyle(color: _muted, fontSize: 12),
          filled: true,
          fillColor: _secondarySurface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: _gold, width: 1.2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: _danger),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: _danger),
          ),
        ),
      ),
    );
  }

  Widget _buildQrisSection() {
    final hasExistingQris =
        _store?.qrisImageUrl != null && _store!.qrisImageUrl!.isNotEmpty;

    return _buildSectionCard(
      title: 'Pembayaran QRIS',
      subtitle: 'Kelola kode QR untuk pembayaran pelanggan',
      icon: Icons.qr_code_2_rounded,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _secondarySurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _gold.withValues(alpha: 0.18)),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: _qrisImage != null
                      ? Image.file(_qrisImage!, fit: BoxFit.contain)
                      : hasExistingQris
                      ? Image.network(
                          _store!.qrisImageUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: Colors.grey,
                                size: 55,
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(
                            Icons.qr_code_2_rounded,
                            color: Colors.grey,
                            size: 85,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _qrisImage != null
                    ? 'Gambar QRIS baru dipilih'
                    : hasExistingQris
                    ? 'QRIS toko saat ini'
                    : 'Belum ada gambar QRIS',
                style: const TextStyle(
                  color: _ivory,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Gunakan gambar QRIS yang jelas dan mudah dipindai.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        OutlinedButton.icon(
          onPressed: _isUploadingQris ? null : _pickQrisImage,
          icon: const Icon(Icons.image_outlined),
          label: const Text('Pilih Gambar QRIS'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _gold,
            side: BorderSide(color: _gold.withValues(alpha: 0.5)),
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: _isUploadingQris ? null : _uploadQris,
          icon: _isUploadingQris
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _background,
                  ),
                )
              : const Icon(Icons.cloud_upload_outlined),
          label: Text(_isUploadingQris ? 'Mengupload...' : 'Upload QRIS'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: _background,
            disabledBackgroundColor: _gold.withValues(alpha: 0.4),
            minimumSize: const Size(double.infinity, 49),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _bankNameController.dispose();
    _bankAccountNameController.dispose();
    _bankAccountNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _ivory,
        elevation: 0,
        title: const Text(
          'Pengaturan Toko',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.07),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : RefreshIndicator(
              color: _gold,
              backgroundColor: _surface,
              onRefresh: _loadStore,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.only(bottom: 22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF302719), Color(0xFF1B1B1B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _gold.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: _gold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.storefront_rounded,
                                color: _gold,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Kelola Toko Kamu',
                                    style: TextStyle(
                                      color: _ivory,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    _store?.storeName ?? 'Informasi Toko',
                                    style: const TextStyle(
                                      color: _muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      _buildSectionCard(
                        title: 'Informasi Toko',
                        subtitle: 'Identitas dan kontak toko',
                        icon: Icons.store_outlined,
                        children: [
                          _buildTextField(
                            label: 'Nama Toko',
                            controller: _storeNameController,
                            icon: Icons.storefront_outlined,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama toko wajib diisi';
                              }
                              return null;
                            },
                          ),
                          _buildTextField(
                            label: 'Deskripsi Toko',
                            controller: _descriptionController,
                            icon: Icons.description_outlined,
                            maxLines: 3,
                          ),
                          _buildTextField(
                            label: 'Alamat Toko',
                            controller: _addressController,
                            icon: Icons.location_on_outlined,
                            maxLines: 3,
                          ),
                          _buildTextField(
                            label: 'Nomor Telepon',
                            controller: _phoneController,
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      ),

                      _buildSectionCard(
                        title: 'Lokasi Toko',
                        subtitle: 'Koordinat lokasi toko',
                        icon: Icons.map_outlined,
                        children: [
                          _buildTextField(
                            label: 'Latitude',
                            controller: _latitudeController,
                            icon: Icons.my_location,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }

                              final number = double.tryParse(value.trim());

                              if (number == null) {
                                return 'Latitude harus berupa angka';
                              }

                              if (number < -90 || number > 90) {
                                return 'Latitude harus antara -90 dan 90';
                              }

                              return null;
                            },
                          ),
                          _buildTextField(
                            label: 'Longitude',
                            controller: _longitudeController,
                            icon: Icons.place_outlined,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }

                              final number = double.tryParse(value.trim());

                              if (number == null) {
                                return 'Longitude harus berupa angka';
                              }

                              if (number < -180 || number > 180) {
                                return 'Longitude harus antara -180 dan 180';
                              }

                              return null;
                            },
                          ),
                        ],
                      ),

                      _buildSectionCard(
                        title: 'Informasi Rekening Bank',
                        subtitle: 'Data rekening untuk transfer pelanggan',
                        icon: Icons.account_balance_outlined,
                        children: [
                          _buildTextField(
                            label: 'Nama Bank',
                            controller: _bankNameController,
                            icon: Icons.account_balance,
                          ),
                          _buildTextField(
                            label: 'Nama Pemilik Rekening',
                            controller: _bankAccountNameController,
                            icon: Icons.person_outline,
                          ),
                          _buildTextField(
                            label: 'Nomor Rekening',
                            controller: _bankAccountNumberController,
                            icon: Icons.numbers,
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),

                      _buildQrisSection(),

                      const SizedBox(height: 4),

                      ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveStore,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _background,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isSaving
                              ? 'Menyimpan Pengaturan...'
                              : 'Simpan Pengaturan Toko',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _gold,
                          foregroundColor: _background,
                          disabledBackgroundColor: _gold.withValues(alpha: 0.4),
                          minimumSize: const Size(double.infinity, 55),
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
