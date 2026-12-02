
import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/loading_widget.dart';

class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailScreen> createState() =>
      _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _surface = Color(0xFF1B1B1B);
  static const Color _surfaceLight = Color(0xFF252525);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);

  late OrderModel _order;

  List<dynamic> _history = [];

  bool _isLoading = true;
  bool _isCancelling = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detailResponse =
          await OrderService.getOrderDetail(_order.id);

      dynamic detailData = detailResponse;

      if (detailData is Map) {
        detailData = detailData['data'] ?? detailData;

        if (detailData is Map) {
          detailData = detailData['order'] ?? detailData;
        }
      }

      if (detailData is Map && detailData.containsKey('id')) {
        _order = OrderModel.fromJson(
          Map<String, dynamic>.from(detailData),
        );
      }

      final historyResponse =
          await OrderService.getOrderHistory(_order.id);

      dynamic historyData = historyResponse;

      if (historyData is Map) {
        historyData = historyData['data'] ?? historyData;

        if (historyData is Map) {
          historyData = historyData['history'] ??
              historyData['items'] ??
              [];
        }
      }

      if (!mounted) return;

      setState(() {
        _history = historyData is List ? historyData : [];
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
        return 'Pesanan Diproses';
      case 'preparing':
        return 'Sedang Disiapkan';
      case 'ready':
        return 'Siap Diambil';
      case 'completed':
        return 'Pesanan Selesai';
      case 'cancelled':
        return 'Pesanan Dibatalkan';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
      case 'ready':
        return const Color(0xFF65C18C);
      case 'cancelled':
        return const Color(0xFFE57373);
      case 'awaiting_payment':
      case 'waiting_confirmation':
      case 'waiting_verification':
        return _gold;
      default:
        return const Color(0xFF75A9E8);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'awaiting_payment':
        return Icons.payments_outlined;
      case 'waiting_confirmation':
      case 'waiting_verification':
        return Icons.hourglass_top_rounded;
      case 'processing':
        return Icons.sync_rounded;
      case 'preparing':
        return Icons.cake_outlined;
      case 'ready':
        return Icons.shopping_bag_outlined;
      case 'completed':
        return Icons.check_circle_outline_rounded;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }

  String _paymentLabel(String method) {
    switch (method) {
      case 'bank_transfer':
        return 'Transfer Bank';
      case 'qris':
        return 'QRIS';
      case 'cod':
        return 'Bayar di Tempat (COD)';
      default:
        return method;
    }
  }

  bool get _canCancel {
    return _order.status == 'awaiting_payment' ||
        _order.status == 'waiting_confirmation';
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFE57373),
                  size: 42,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Batalkan Pesanan?',
                  style: TextStyle(
                    color: _ivory,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Apakah kamu yakin ingin membatalkan pesanan ini?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _ivory,
                          side: const BorderSide(
                            color: Color(0xFF454545),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                        ),
                        child: const Text('Tidak'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFFE57373),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                        ),
                        child: const Text('Ya, Batalkan'),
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

    if (confirmed != true) return;

    setState(() {
      _isCancelling = true;
    });

    try {
      await OrderService.cancelOrder(_order.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil dibatalkan'),
          backgroundColor: Color(0xFF287A50),
        ),
      );

      await _loadDetail();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membatalkan pesanan: $e'),
          backgroundColor: const Color(0xFFB44343),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCancelling = false;
        });
      }
    }
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF303030),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: _gold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: _ivory,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: _muted,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value.isEmpty ? '-' : value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: _ivory,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final color = _statusColor(_order.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF29251D),
            _surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: _gold.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STATUS PESANAN',
            style: TextStyle(
              color: _muted,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _statusIcon(_order.status),
                  color: color,
                  size: 27,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusLabel(_order.status),
                      style: TextStyle(
                        color: color,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Pantau perkembangan pesananmu di sini',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(
              color: Color(0xFF454035),
              height: 1,
            ),
          ),
          const Text(
            'NOMOR PESANAN',
            style: TextStyle(
              color: _muted,
              fontSize: 10,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 7),
          SelectableText(
            _order.orderNumber,
            style: const TextStyle(
              color: _gold,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: _muted,
                size: 14,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _order.createdAt ?? '-',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistory() {
    if (_history.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surfaceLight,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.info_outline,
              color: _muted,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Belum ada riwayat perubahan status.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final validHistory = _history.whereType<Map>().toList();

    return Column(
      children: List.generate(validHistory.length, (index) {
        final item = validHistory[index];

        final status = item['status']?.toString() ?? '';
        final date = item['created_at']?.toString() ?? '';

        final note =
            item['note']?.toString() ??
            item['description']?.toString() ??
            '';

        final color = _statusColor(status);
        final isLast = index == validHistory.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 30,
                child: Column(
                  children: [
                    Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: const Color(0xFF454545),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 8,
                    bottom: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _statusLabel(status),
                        style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (date.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          date,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                      if (note.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Text(
                          note,
                          style: const TextStyle(
                            color: _ivory,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTotalPayment() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF29251D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _gold.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL PEMBAYARAN',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Jumlah yang harus dibayarkan',
                  style: TextStyle(
                    color: _ivory,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              AppConstants.formatRupiah(_order.totalPrice),
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: _gold,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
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
            const Icon(
              Icons.cloud_off_outlined,
              color: _gold,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Detail',
              style: TextStyle(
                color: _ivory,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadDetail,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _background,
              ),
            ),
          ],
        ),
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
        centerTitle: false,
        title: const Text(
          'Detail Pesanan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadDetail,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(
              message: 'Memuat detail pesanan...',
            )
          : _errorMessage != null
              ? _buildError()
              : RefreshIndicator(
                  color: _gold,
                  backgroundColor: _surface,
                  onRefresh: _loadDetail,
                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      10,
                      18,
                      30,
                    ),
                    children: [
                      _buildStatusCard(),

                      const SizedBox(height: 18),

                      _sectionCard(
                        title: 'Informasi Pengambilan',
                        icon: Icons.storefront_outlined,
                        children: [
                          _buildInfo(
                            'Tanggal Pengambilan',
                            _order.deliveryDate ?? '-',
                          ),
                          _buildInfo(
                            'Waktu Pengambilan',
                            _order.deliveryTime ?? '-',
                          ),
                          _buildInfo(
                            'Catatan',
                            _order.notes ?? '-',
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      _sectionCard(
                        title: 'Pembayaran',
                        icon:
                            Icons.account_balance_wallet_outlined,
                        children: [
                          _buildInfo(
                            'Metode Pembayaran',
                            _paymentLabel(
                              _order.paymentMethod,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildTotalPayment(),
                        ],
                      ),

                      const SizedBox(height: 14),

                      _sectionCard(
                        title: 'Riwayat Pesanan',
                        icon: Icons.history_rounded,
                        children: [
                          _buildHistory(),
                        ],
                      ),

                      if (_canCancel) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 54,
                          child: OutlinedButton.icon(
                            onPressed: _isCancelling
                                ? null
                                : _cancelOrder,
                            icon: _isCancelling
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFE57373),
                                    ),
                                  )
                                : const Icon(
                                    Icons.cancel_outlined,
                                  ),
                            label: Text(
                              _isCancelling
                                  ? 'Memproses...'
                                  : 'Batalkan Pesanan',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  const Color(0xFFE57373),
                              side: const BorderSide(
                                color: Color(0xFFE57373),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(15),
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      const Center(
                        child: Text(
                          'Terima kasih telah memesan di Cake PO',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
