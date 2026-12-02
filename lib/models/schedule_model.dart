class ScheduleModel {
  final int id;
  final int dayOfWeek;
  final String? openTime;
  final String? closeTime;
  final bool isOpen;
  final int maxOrders;

  ScheduleModel({
    required this.id,
    required this.dayOfWeek,
    this.openTime,
    this.closeTime,
    required this.isOpen,
    required this.maxOrders,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      dayOfWeek: int.tryParse(json['day_of_week'].toString()) ?? 0,
      openTime: json['open_time']?.toString(),
      closeTime: json['close_time']?.toString(),
      isOpen: json['is_open'].toString() == '1' || json['is_open'] == true,
      maxOrders: int.tryParse(json['max_orders'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'day_of_week': dayOfWeek,
      'open_time': openTime,
      'close_time': closeTime,
      'is_open': isOpen ? 1 : 0,
      'max_orders': maxOrders,
    };
  }

  String get dayName {
    const days = [
      '',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    if (dayOfWeek < 1 || dayOfWeek > 7) {
      return 'Tidak diketahui';
    }

    return days[dayOfWeek];
  }
}
