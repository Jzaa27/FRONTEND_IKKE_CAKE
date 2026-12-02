import 'package:flutter/material.dart';

import '../../models/cart_model.dart';
import '../../models/schedule_model.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../services/schedule_service.dart';
import '../../utils/app_constants.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _surface = Color(0xFF1B1B1B);
  static const Color _surfaceLight = Color(0xFF252525);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);

  List<CartModel> _cartItems = [];
  List<ScheduleModel> _schedules = [];

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  String _paymentMethod = 'bank_transfer';

  final TextEditingController _notesController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCheckoutData();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadCheckoutData() async {
    try {
      final responses = await Future.wait([
        CartService.getCart(),
        ScheduleService.getSchedules(),
      ]);

      dynamic cartData = responses[0];

      if (cartData is Map) {
        cartData = cartData['data'] ?? cartData['items'] ?? [];
      }

      if (cartData is Map) {
        cartData = cartData['items'] ?? cartData['cart'] ?? [];
      }

      dynamic scheduleData = responses[1];

      if (scheduleData is Map) {
        scheduleData = scheduleData['data'] ?? [];
      }

      if (scheduleData is Map) {
        scheduleData = scheduleData['schedules'] ?? [];
      }

      if (!mounted) return;

      setState(() {
        _cartItems = (cartData as List)
            .map((item) => CartModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();

        _schedules = (scheduleData as List)
            .map(
              (item) => ScheduleModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();

        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // TOTAL HARGA MENGGUNAKAN DOUBLE
  double get _totalPrice {
    return _cartItems.fold(0.0, (total, item) => total + item.subtotal);
  }

  int get _totalItems {
    return _cartItems.fold(0, (total, item) => total + item.quantity);
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  String _displayDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  ScheduleModel? _getScheduleForDate(DateTime date) {
    for (final schedule in _schedules) {
      if (schedule.dayOfWeek == date.weekday) {
        return schedule;
      }
    }

    return null;
  }

  TimeOfDay? _parseTime(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    final parts = value.split(':');

    if (parts.length < 2) {
      return null;
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  DateTime? _findFirstOpenDate() {
    final today = DateTime.now();

    for (int i = 0; i <= 90; i++) {
      final date = DateTime(today.year, today.month, today.day + i);

      final schedule = _getScheduleForDate(date);

      if (schedule != null && schedule.isOpen) {
        return date;
      }
    }

    return null;
  }

  bool _isTimeWithinSchedule(TimeOfDay time, ScheduleModel schedule) {
    final openTime = _parseTime(schedule.openTime);
    final closeTime = _parseTime(schedule.closeTime);

    if (openTime == null || closeTime == null) {
      return false;
    }

    final selectedMinutes = time.hour * 60 + time.minute;

    final openMinutes = openTime.hour * 60 + openTime.minute;

    final closeMinutes = closeTime.hour * 60 + closeTime.minute;

    return selectedMinutes >= openMinutes && selectedMinutes < closeMinutes;
  }

  Future<void> _selectDate() async {
    final firstOpenDate = _findFirstOpenDate();

    if (firstOpenDate == null) {
      _showMessage('Belum ada jadwal toko yang buka dalam 90 hari ke depan.');
      return;
    }

    final initialDate =
        _selectedDate != null &&
            (_getScheduleForDate(_selectedDate!)?.isOpen ?? false)
        ? _selectedDate!
        : firstOpenDate;

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      ),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      selectableDayPredicate: (day) {
        final schedule = _getScheduleForDate(day);
        return schedule != null && schedule.isOpen;
      },
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _gold,
              onPrimary: _background,
              surface: _surface,
              onSurface: _ivory,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: _surface),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = date;
        _selectedTime = null;
      });
    }
  }

  Future<void> _selectTime() async {
    if (_selectedDate == null) {
      _showMessage('Silakan pilih tanggal terlebih dahulu.');
      return;
    }

    final schedule = _getScheduleForDate(_selectedDate!);

    if (schedule == null || !schedule.isOpen) {
      _showMessage('Toko tutup pada tanggal tersebut.');
      return;
    }

    final openTime = _parseTime(schedule.openTime);
    final closeTime = _parseTime(schedule.closeTime);

    if (openTime == null || closeTime == null) {
      _showMessage('Jadwal jam operasional toko belum lengkap.');
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? openTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _gold,
              onPrimary: _background,
              surface: _surface,
              onSurface: _ivory,
            ),
            timePickerTheme: const TimePickerThemeData(
              backgroundColor: _surface,
              dialBackgroundColor: _surfaceLight,
              dialHandColor: _gold,
              hourMinuteColor: _surfaceLight,
              hourMinuteTextColor: _ivory,
              dayPeriodColor: _surfaceLight,
              dayPeriodTextColor: _ivory,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null && mounted) {
      if (!_isTimeWithinSchedule(time, schedule)) {
        _showMessage(
          'Silakan pilih jam antara '
          '${_formatTime(openTime)} sampai '
          '${_formatTime(closeTime)}.',
        );
        return;
      }

      setState(() {
        _selectedTime = time;
      });
    }
  }

  Future<void> _submitOrder() async {
    if (_cartItems.isEmpty) {
      _showMessage('Keranjang masih kosong.');
      return;
    }

    if (_selectedDate == null) {
      _showMessage('Silakan pilih tanggal pesanan.');
      return;
    }

    if (_selectedTime == null) {
      _showMessage('Silakan pilih jam pesanan.');
      return;
    }

    final schedule = _getScheduleForDate(_selectedDate!);

    if (schedule == null || !schedule.isOpen) {
      _showMessage('Toko tutup pada tanggal tersebut.');
      return;
    }

    if (!_isTimeWithinSchedule(_selectedTime!, schedule)) {
      _showMessage('Jam pesanan berada di luar jam operasional toko.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await OrderService.checkout(
        deliveryDate: _formatDate(_selectedDate!),
        deliveryTime: _formatTime(_selectedTime!),
        paymentMethod: _paymentMethod,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: _surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: _gold, width: 0.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_outline,
                      color: _gold,
                      size: 42,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Pesanan Berhasil!',
                    style: TextStyle(
                      color: _ivory,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pesanan kamu berhasil dibuat. '
                    'Silakan lanjutkan proses pembayaran '
                    'sesuai metode yang dipilih.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, height: 1.6),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: _background,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
                        'Selesai',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      _showMessage('Gagal membuat pesanan: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _surfaceLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: _ivory, size: 20),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: _ivory,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _errorMessage != null
          ? _buildErrorState()
          : _cartItems.isEmpty
          ? _buildEmptyState()
          : _buildCheckoutContent(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, color: _gold, size: 55),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Checkout',
              style: TextStyle(
                color: _ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _loadCheckoutData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _background,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: _gold,
                size: 45,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Keranjang Masih Kosong',
              style: TextStyle(
                color: _ivory,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan produk terlebih dahulu '
              'sebelum melanjutkan checkout.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, height: 1.5),
            ),
            const SizedBox(height: 22),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: const BorderSide(color: _gold),
              ),
              child: const Text('Kembali ke Keranjang'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutContent() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 25),
            children: [
              _buildProgressHeader(),
              const SizedBox(height: 25),
              _buildSectionTitle(
                'Ringkasan Pesanan',
                subtitle: 'Periksa kembali produk pilihanmu',
              ),
              const SizedBox(height: 14),
              _buildProductList(),
              const SizedBox(height: 27),
              _buildSectionTitle(
                'Jadwal Pesanan',
                subtitle: 'Pilih waktu pengambilan kue',
              ),
              const SizedBox(height: 14),
              _buildScheduleCard(),
              const SizedBox(height: 27),
              _buildSectionTitle(
                'Metode Pembayaran',
                subtitle: 'Pilih cara pembayaran yang tersedia',
              ),
              const SizedBox(height: 14),
              _buildPaymentOptions(),
              const SizedBox(height: 27),
              _buildSectionTitle(
                'Catatan Pesanan',
                subtitle: 'Tambahkan permintaan khusus jika ada',
              ),
              const SizedBox(height: 14),
              _buildNotesField(),
              const SizedBox(height: 25),
              _buildPaymentSummary(),
            ],
          ),
        ),
        _buildBottomButton(),
      ],
    );
  }

  Widget _buildProgressHeader() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _gold.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: _gold,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Satu langkah lagi!',
                  style: TextStyle(
                    color: _ivory,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Ada $_totalItems produk dalam pesananmu',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_outlined, color: _gold, size: 24),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _ivory,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12)),
        ],
      ],
    );
  }

  Widget _buildProductList() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          ..._cartItems.map(_buildProductItem),
          const Divider(color: Colors.white12, height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total produk',
                style: TextStyle(color: _muted, fontSize: 13),
              ),
              Text(
                '$_totalItems item',
                style: const TextStyle(
                  color: _ivory,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(CartModel item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _surfaceLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.cake_outlined, color: _gold, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ivory,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${item.quantity} x '
                  '${AppConstants.formatRupiah(item.price)}',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            AppConstants.formatRupiah(item.subtotal),
            style: const TextStyle(
              color: _gold,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
    final schedule = _selectedDate == null
        ? null
        : _getScheduleForDate(_selectedDate!);

    final openTime = _parseTime(schedule?.openTime);
    final closeTime = _parseTime(schedule?.closeTime);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          _buildScheduleField(
            icon: Icons.calendar_month_outlined,
            title: 'Tanggal Pengambilan',
            value: _selectedDate == null
                ? 'Pilih tanggal'
                : _displayDate(_selectedDate!),
            onTap: _selectDate,
          ),
          const SizedBox(height: 13),
          Container(height: 1, color: Colors.white12),
          const SizedBox(height: 13),
          _buildScheduleField(
            icon: Icons.access_time_rounded,
            title: 'Jam Pengambilan',
            value: _selectedTime == null
                ? 'Pilih jam'
                : _formatTime(_selectedTime!),
            onTap: _selectTime,
          ),
          if (schedule != null &&
              schedule.isOpen &&
              openTime != null &&
              closeTime != null) ...[
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: _gold, size: 17),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Jam operasional: '
                      '${_formatTime(openTime)} - '
                      '${_formatTime(closeTime)}',
                      style: const TextStyle(color: _gold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleField({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: _surfaceLight,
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
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: _ivory,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: _muted),
        ],
      ),
    );
  }

  Widget _buildPaymentOptions() {
    return RadioGroup<String>(
      groupValue: _paymentMethod,
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _paymentMethod = value;
        });
      },
      child: Column(
        children: [
          _buildPaymentOption(
            value: 'bank_transfer',
            title: 'Transfer Bank',
            subtitle: 'Pembayaran melalui transfer bank',
            icon: Icons.account_balance_outlined,
          ),
          const SizedBox(height: 10),
          _buildPaymentOption(
            value: 'qris',
            title: 'QRIS',
            subtitle: 'Pembayaran menggunakan QRIS',
            icon: Icons.qr_code_2_rounded,
          ),
          const SizedBox(height: 10),
          _buildPaymentOption(
            value: 'cod',
            title: 'COD',
            subtitle: 'Bayar saat pesanan diterima',
            icon: Icons.payments_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _paymentMethod == value;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? _gold.withValues(alpha: 0.08) : _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? _gold : Colors.white.withValues(alpha: 0.06),
          width: isSelected ? 1.2 : 1,
        ),
      ),
      child: RadioListTile<String>(
        value: value,
        activeColor: _gold,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        controlAffinity: ListTileControlAffinity.trailing,
        secondary: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: _surfaceLight,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: _gold, size: 21),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: _ivory,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: TextField(
        controller: _notesController,
        maxLines: 4,
        style: const TextStyle(color: _ivory, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Contoh: Tuliskan catatan pesanan...',
          hintStyle: const TextStyle(color: _muted, fontSize: 12),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(bottom: 55),
            child: Icon(Icons.edit_note_rounded, color: _gold),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _gold, width: 1),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _gold.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal produk',
                style: TextStyle(color: _muted, fontSize: 13),
              ),
              Text(
                AppConstants.formatRupiah(_totalPrice),
                style: const TextStyle(color: _ivory, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(color: Colors.white12),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  color: _ivory,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                AppConstants.formatRupiah(_totalPrice),
                style: const TextStyle(
                  color: _gold,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 20),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    AppConstants.formatRupiah(_totalPrice),
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _background,
                    disabledBackgroundColor: _gold.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _background,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Buat Pesanan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 7),
                            Icon(Icons.arrow_forward_rounded, size: 17),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
