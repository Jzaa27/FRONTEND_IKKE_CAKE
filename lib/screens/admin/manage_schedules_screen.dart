import 'package:flutter/material.dart';

import '../../models/schedule_model.dart';
import '../../services/schedule_service.dart';

class ManageSchedulesScreen extends StatefulWidget {
  const ManageSchedulesScreen({super.key});

  @override
  State<ManageSchedulesScreen> createState() => _ManageSchedulesScreenState();
}

class _ManageSchedulesScreenState extends State<ManageSchedulesScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _surface = Color(0xFF1B1B1B);
  static const Color _secondarySurface = Color(0xFF252525);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);
  static const Color _success = Color(0xFF81C784);
  static const Color _danger = Color(0xFFE57373);

  List<ScheduleModel> _schedules = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final response = await ScheduleService.getSchedules();

      final List<dynamic> data = response['data'] ?? [];

      _schedules = data
          .map<ScheduleModel>((item) => ScheduleModel.fromJson(item))
          .toList();
    } catch (e) {
      _showMessage('Gagal mengambil jadwal: $e');
    }

    if (mounted) {
      setState(() => _isLoading = false);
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

  void _showScheduleDialog({ScheduleModel? schedule}) {
    final bool isEdit = schedule != null;

    int selectedDay = schedule?.dayOfWeek ?? 1;
    bool isOpen = schedule?.isOpen ?? true;

    TimeOfDay? openTime = _parseTime(schedule?.openTime);
    TimeOfDay? closeTime = _parseTime(schedule?.closeTime);

    final maxOrdersController = TextEditingController(
      text: schedule?.maxOrders.toString() ?? '20',
    );

    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: _surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(color: _gold.withValues(alpha: 0.2)),
              ),
              title: Text(
                isEdit ? 'Edit Jadwal' : 'Tambah Jadwal',
                style: const TextStyle(
                  color: _ivory,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Atur hari dan waktu operasional toko.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),

                    const SizedBox(height: 20),

                    if (!isEdit) ...[
                      _dialogLabel('Hari Operasional'),
                      DropdownButtonFormField<int>(
                        initialValue: selectedDay,
                        dropdownColor: _secondarySurface,
                        style: const TextStyle(color: _ivory),
                        decoration: _dialogInputDecoration(
                          'Pilih hari',
                          Icons.calendar_today_outlined,
                        ),
                        items: List.generate(
                          7,
                          (index) => DropdownMenuItem<int>(
                            value: index + 1,
                            child: Text(days[index]),
                          ),
                        ),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedDay = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 18),
                    ],

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _secondarySurface,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Toko Buka',
                          style: TextStyle(
                            color: _ivory,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          isOpen
                              ? 'Toko menerima pesanan'
                              : 'Toko tidak menerima pesanan',
                          style: const TextStyle(color: _muted, fontSize: 11),
                        ),
                        value: isOpen,
                        activeThumbColor: _gold,
                        onChanged: (value) {
                          setDialogState(() {
                            isOpen = value;
                          });
                        },
                      ),
                    ),

                    if (isOpen) ...[
                      const SizedBox(height: 20),

                      _dialogLabel('Jam Operasional'),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTimePicker(
                              title: 'Jam Buka',
                              time: openTime,
                              defaultTime: const TimeOfDay(hour: 8, minute: 0),
                              onSelected: (value) {
                                setDialogState(() {
                                  openTime = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTimePicker(
                              title: 'Jam Tutup',
                              time: closeTime,
                              defaultTime: const TimeOfDay(hour: 17, minute: 0),
                              onSelected: (value) {
                                setDialogState(() {
                                  closeTime = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 20),

                    _dialogLabel('Kapasitas Pesanan'),

                    TextFormField(
                      controller: maxOrdersController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: _ivory),
                      decoration: _dialogInputDecoration(
                        'Contoh: 20',
                        Icons.shopping_bag_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal', style: TextStyle(color: _muted)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final int? maxOrders = int.tryParse(
                      maxOrdersController.text.trim(),
                    );

                    if (maxOrders == null || maxOrders < 0) {
                      _showMessage('Maksimal pesanan tidak valid');
                      return;
                    }

                    if (isOpen) {
                      if (openTime == null || closeTime == null) {
                        _showMessage('Pilih jam buka dan tutup');
                        return;
                      }

                      if (_timeToMinutes(openTime!) >=
                          _timeToMinutes(closeTime!)) {
                        _showMessage('Jam tutup harus setelah jam buka');
                        return;
                      }
                    }

                    final Map<String, dynamic> data = {
                      if (!isEdit) 'day_of_week': selectedDay,
                      'open_time': isOpen ? _formatTime(openTime!) : null,
                      'close_time': isOpen ? _formatTime(closeTime!) : null,
                      'is_open': isOpen ? 1 : 0,
                      'max_orders': maxOrders,
                    };

                    try {
                      if (isEdit) {
                        await ScheduleService.updateSchedule(schedule.id, data);
                      } else {
                        await ScheduleService.createSchedule(data);
                      }

                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext);

                      _showMessage(
                        isEdit
                            ? 'Jadwal berhasil diperbarui'
                            : 'Jadwal berhasil ditambahkan',
                      );

                      await _loadSchedules();
                    } catch (e) {
                      _showMessage('Gagal menyimpan jadwal: $e');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _background,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      maxOrdersController.dispose();
    });
  }

  Widget _dialogLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: _ivory,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  InputDecoration _dialogInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted),
      prefixIcon: Icon(icon, color: _muted, size: 19),
      filled: true,
      fillColor: _secondarySurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _gold),
      ),
    );
  }

  Widget _buildTimePicker({
    required String title,
    required TimeOfDay? time,
    required TimeOfDay defaultTime,
    required ValueChanged<TimeOfDay> onSelected,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time ?? defaultTime,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: _gold,
                  onPrimary: _background,
                  surface: _surface,
                  onSurface: _ivory,
                ),
              ),
              child: child!,
            );
          },
        );

        if (picked != null) {
          onSelected(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: _secondarySurface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: _gold.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 9),
            Row(
              children: [
                const Icon(Icons.access_time, color: _gold, size: 17),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    time?.format(context) ?? '--:--',
                    style: const TextStyle(
                      color: _ivory,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  TimeOfDay? _parseTime(String? value) {
    if (value == null || value.isEmpty) return null;

    final parts = value.split(':');

    if (parts.length < 2) return null;

    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  int _timeToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  Future<void> _deleteSchedule(ScheduleModel schedule) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Jadwal?',
          style: TextStyle(color: _ivory, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus jadwal ${schedule.dayName}?',
          style: const TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: _muted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ScheduleService.deleteSchedule(schedule.id);

      _showMessage('Jadwal berhasil dihapus');

      await _loadSchedules();
    } catch (e) {
      _showMessage('Gagal menghapus jadwal: $e');
    }
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                color: _ivory,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: _muted, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(ScheduleModel schedule) {
    final statusColor = schedule.isOpen ? _success : _danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: _gold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.dayName,
                      style: const TextStyle(
                        color: _ivory,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      schedule.isOpen
                          ? '${schedule.openTime ?? '-'} - ${schedule.closeTime ?? '-'}'
                          : 'Tidak beroperasi',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      schedule.isOpen ? 'Buka' : 'Tutup',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: _secondarySurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.shopping_bag_outlined, color: _gold, size: 19),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'Maksimal pesanan',
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                ),
                Text(
                  '${schedule.maxOrders} pesanan',
                  style: const TextStyle(
                    color: _ivory,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showScheduleDialog(schedule: schedule);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _gold,
                    side: BorderSide(color: _gold.withValues(alpha: 0.35)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _deleteSchedule(schedule),
                  icon: const Icon(Icons.delete_outline, size: 17),
                  label: const Text('Hapus'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _danger,
                    side: BorderSide(color: _danger.withValues(alpha: 0.3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 110),
        Icon(
          Icons.calendar_month_outlined,
          size: 75,
          color: _gold.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'Belum Ada Jadwal',
            style: TextStyle(
              color: _ivory,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Tambahkan jadwal operasional toko kamu.',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final openCount = _schedules.where((schedule) => schedule.isOpen).length;
    final closedCount = _schedules.length - openCount;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _ivory,
        elevation: 0,
        title: const Text(
          'Jadwal Toko',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleDialog(),
        backgroundColor: _gold,
        foregroundColor: _background,
        elevation: 3,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Jadwal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : RefreshIndicator(
              color: _gold,
              backgroundColor: _surface,
              onRefresh: _loadSchedules,
              child: _schedules.isEmpty
                  ? _buildEmptyState()
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(18),
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          margin: const EdgeInsets.only(bottom: 20),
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
                          child: const Row(
                            children: [
                              Icon(
                                Icons.access_time_filled,
                                color: _gold,
                                size: 34,
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Operasional Toko',
                                      style: TextStyle(
                                        color: _ivory,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      'Atur jam buka dan kapasitas pesanan.',
                                      style: TextStyle(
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

                        Row(
                          children: [
                            _buildSummaryCard(
                              title: 'Total Jadwal',
                              value: '${_schedules.length}',
                              icon: Icons.calendar_month_outlined,
                              color: _gold,
                            ),
                            const SizedBox(width: 10),
                            _buildSummaryCard(
                              title: 'Hari Buka',
                              value: '$openCount',
                              icon: Icons.check_circle_outline,
                              color: _success,
                            ),
                            const SizedBox(width: 10),
                            _buildSummaryCard(
                              title: 'Hari Tutup',
                              value: '$closedCount',
                              icon: Icons.cancel_outlined,
                              color: _danger,
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        const Text(
                          'Jadwal Operasional',
                          style: TextStyle(
                            color: _ivory,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 13),

                        ..._schedules.map(_buildScheduleCard),

                        const SizedBox(height: 75),
                      ],
                    ),
            ),
    );
  }
}
