
import 'dart:io';

import 'package:flutter/material.dart';

import '../../services/payment_service.dart';
import '../../services/image_service.dart';
import '../../utils/app_colors.dart';

class PaymentScreen extends StatefulWidget {
  final int orderId;
  final String paymentMethod;
  final String? qrisImageUrl;

  const PaymentScreen({
    super.key,
    required this.orderId,
    required this.paymentMethod,
    this.qrisImageUrl,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  File? _selectedImage;

  bool _isUploading = false;

  // Memilih gambar dari galeri
  Future<void> _pickGallery() async {
    final image = await ImageService.pickFromGallery();

    if (image != null && mounted) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  // Mengambil gambar dari kamera
  Future<void> _pickCamera() async {
    final image = await ImageService.pickFromCamera();

    if (image != null && mounted) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  // Pilihan sumber gambar
  Future<void> _showImagePicker() async {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickCamera();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Upload bukti pembayaran
  Future<void> _uploadProof() async {
    if (_selectedImage == null) {
      _showMessage('Silakan pilih bukti pembayaran terlebih dahulu.');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      await PaymentService.uploadPaymentProof(
        orderId: widget.orderId,
        image: _selectedImage!,
      );

      if (!mounted) return;

      _showMessage('Bukti pembayaran berhasil dikirim.');

      Navigator.pop(context, true);
    } catch (e) {
      _showMessage('Gagal mengirim bukti pembayaran: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String get _paymentTitle {
    switch (widget.paymentMethod) {
      case 'bank_transfer':
        return 'Transfer Bank';
      case 'qris':
        return 'Pembayaran QRIS';
      case 'cod':
        return 'Cash on Delivery';
      default:
        return 'Pembayaran';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCod = widget.paymentMethod == 'cod';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 65,
            color: AppColors.primary,
          ),

          const SizedBox(height: 15),

          Center(
            child: Text(
              _paymentTitle,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Text(
              'Nomor pesanan: ${widget.orderId}',
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),

          const SizedBox(height: 30),

          if (isCod)
            _buildCodInfo()
          else ...[
            if (widget.paymentMethod == 'bank_transfer')
              _buildBankTransferInfo(),

            if (widget.paymentMethod == 'qris')
              _buildQrisInfo(),

            const SizedBox(height: 25),

            const Text(
              'Upload Bukti Pembayaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 12),

            GestureDetector(
              onTap: _showImagePicker,
              child: Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: AppColors.secondary,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: _selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 55,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Pilih Foto Bukti Pembayaran',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Galeri atau Kamera',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.contain,
                        ),
                      ),
              ),
            ),

            if (_selectedImage != null)
              TextButton.icon(
                onPressed: _showImagePicker,
                icon: const Icon(Icons.edit),
                label: const Text('Ganti Foto'),
              ),

            const SizedBox(height: 20),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _uploadProof,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isUploading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Kirim Bukti Pembayaran',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBankTransferInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Transfer Bank',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Silakan gunakan informasi rekening resmi toko '
            'untuk melakukan pembayaran.',
          ),
          SizedBox(height: 8),
          Text(
            'Informasi nomor rekening akan ditampilkan '
            'setelah data rekening toko dihubungkan.',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrisInfo() {
    final imageUrl = widget.qrisImageUrl ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            'Scan QRIS untuk Membayar',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          if (imageUrl.isNotEmpty)
            Image.network(
              imageUrl,
              height: 230,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return _qrisUnavailable();
              },
            )
          else
            _qrisUnavailable(),
        ],
      ),
    );
  }

  Widget _qrisUnavailable() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(
            Icons.qr_code_2,
            size: 65,
            color: AppColors.secondary,
          ),
          SizedBox(height: 10),
          Text(
            'Gambar QRIS toko belum tersedia.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCodInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.payments_outlined,
            size: 65,
            color: AppColors.success,
          ),
          SizedBox(height: 15),
          Text(
            'Pembayaran COD',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Silakan lakukan pembayaran saat pesanan '
            'diterima sesuai ketentuan toko.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
