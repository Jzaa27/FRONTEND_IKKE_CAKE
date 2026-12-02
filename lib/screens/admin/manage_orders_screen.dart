import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../utils/app_constants.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _card = Color(0xFF1B1B1B);
  static const Color _surface = Color(0xFF252525);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);
  static const Color _green = Color(0xFF81C784);
  static const Color _red = Color(0xFFE57373);
  static const Color _blue = Color(0xFF64B5F6);
  static const Color _orange = Color(0xFFFFB74D);

  List<OrderModel> _orders = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await OrderService.getAdminOrders();

      dynamic result = response;

      if (result is Map) {
        result = result['data'] ?? result['orders'] ?? result['items'] ?? [];
      }

      if (result is Map) {
        result = result['orders'] ?? result['items'] ?? [];
      }

      if (result is! List) {
        throw Exception('Format data pesanan tidak sesuai.');
      }

      final orders = result
          .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      if (!mounted) return;

      setState(() {
        _orders = orders;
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

  String _statusLabel(String status) {
    switch (status) {
      case 'awaiting_payment':
        return 'Menunggu Pembayaran';
      case 'waiting_confirmation':
        return 'Menunggu Konfirmasi';
      case 'waiting_verification':
        return 'Menunggu Verifikasi';
      case 'processing':
        return 'Diproses';
      case 'preparing':
        return 'Sedang Disiapkan';
      case 'ready':
        return 'Siap Diambil';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return _green;
      case 'cancelled':
        return _red;
      case 'ready':
        return _blue;
      case 'processing':
      case 'preparing':
        return _gold;
      default:
        return _orange;
    }
  }

  List<String> _availableStatuses(String currentStatus) {
    switch (currentStatus) {
      case 'waiting_confirmation':
        return ['processing', 'cancelled'];
      case 'awaiting_payment':
        return ['cancelled'];
      case 'processing':
        return ['preparing'];
      case 'preparing':
        return ['ready'];
      case 'ready':
        return ['completed'];
      default:
        return [];
    }
  }

  Future<void> _changeStatus(OrderModel order, String newStatus) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Ubah Status Pesanan',
            style: TextStyle(color: _ivory, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Ubah status pesanan ${order.orderNumber} menjadi '
            '${_statusLabel(newStatus)}?',
            style: const TextStyle(color: _muted, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal', style: TextStyle(color: _muted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _background,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Ya, Ubah',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await OrderService.updateOrderStatus(order.id, newStatus);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Status pesanan berhasil diubah.'),
          backgroundColor: _card,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _loadOrders();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status: $e'),
          backgroundColor: _red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildStatusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            _statusLabel(status),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final availableStatuses = _availableStatuses(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _surface),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: _gold,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NOMOR PESANAN',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.orderNumber,
                        style: const TextStyle(
                          color: _ivory,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(order.status),
              ],
            ),

            const SizedBox(height: 18),
            const Divider(color: _surface, height: 1),
            const SizedBox(height: 17),

            const Text(
              'TOTAL PEMBAYARAN',
              style: TextStyle(
                color: _muted,
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              AppConstants.formatRupiah(order.totalPrice),
              style: const TextStyle(
                color: _gold,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 17),

            _buildInfoRow(
              Icons.account_balance_wallet_outlined,
              'Metode Pembayaran',
              order.paymentMethod,
            ),

            if (order.deliveryDate != null)
              _buildInfoRow(
                Icons.calendar_today_outlined,
                'Tanggal Pengambilan',
                order.deliveryDate!,
              ),

            if (order.deliveryTime != null)
              _buildInfoRow(
                Icons.access_time,
                'Waktu Pengambilan',
                order.deliveryTime!,
              ),

            if (order.notes != null && order.notes!.isNotEmpty)
              _buildInfoRow(Icons.notes_outlined, 'Catatan', order.notes!),

            if (availableStatuses.isNotEmpty) ...[
              const SizedBox(height: 17),
              const Divider(color: _surface, height: 1),
              const SizedBox(height: 15),

              const Text(
                'TINDAKAN PESANAN',
                style: TextStyle(
                  color: _gold,
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: availableStatuses.map((status) {
                  final isCancel = status == 'cancelled';

                  return OutlinedButton(
                    onPressed: () => _changeStatus(order, status),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isCancel ? _red : _gold,
                      side: BorderSide(color: isCancel ? _red : _gold),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 11,
                      ),
                    ),
                    child: Text(
                      _statusLabel(status),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ] else ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: _muted, size: 17),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tidak ada tindakan status berikutnya.',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: _muted),
          const SizedBox(width: 10),
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _ivory,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final total = _orders.length;

    final waiting = _orders.where((order) {
      return order.status == 'waiting_confirmation' ||
          order.status == 'awaiting_payment';
    }).length;

    final processing = _orders.where((order) {
      return order.status == 'processing' || order.status == 'preparing';
    }).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF302819), Color(0xFF1B1B1B)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: _gold,
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manajemen Pesanan',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$total Pesanan',
                      style: const TextStyle(
                        color: _ivory,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 13),

        Row(
          children: [
            _buildSummaryCard(
              'Menunggu',
              waiting.toString(),
              Icons.hourglass_empty,
              _orange,
            ),
            const SizedBox(width: 10),
            _buildSummaryCard(
              'Diproses',
              processing.toString(),
              Icons.sync,
              _gold,
            ),
            const SizedBox(width: 10),
            _buildSummaryCard(
              'Selesai',
              _orders
                  .where((order) => order.status == 'completed')
                  .length
                  .toString(),
              Icons.check_circle_outline,
              _green,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _surface),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                color: _ivory,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(title, style: const TextStyle(color: _muted, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 55, color: _red),
            const SizedBox(height: 15),
            const Text(
              'Gagal Memuat Pesanan',
              style: TextStyle(
                color: _ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadOrders,
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _background,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return RefreshIndicator(
      onRefresh: _loadOrders,
      color: _gold,
      backgroundColor: _card,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 150),
          Icon(Icons.receipt_long_outlined, size: 75, color: _gold),
          SizedBox(height: 18),
          Center(
            child: Text(
              'Belum Ada Pesanan',
              style: TextStyle(
                color: _ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'Pesanan pelanggan akan muncul di sini.',
              style: TextStyle(color: _muted),
            ),
          ),
        ],
      ),
    );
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
          'Kelola Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            onPressed: _loadOrders,
            icon: const Icon(Icons.refresh, color: _gold),
            tooltip: 'Muat Ulang',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _errorMessage != null
          ? _buildError()
          : _orders.isEmpty
          ? _buildEmpty()
          : RefreshIndicator(
              onRefresh: _loadOrders,
              color: _gold,
              backgroundColor: _card,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                children: [
                  _buildSummary(),
                  const SizedBox(height: 28),
                  const Text(
                    'DAFTAR PESANAN',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 12,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ..._orders.map(_buildOrderCard),
                ],
              ),
            ),
    );
  }
}
