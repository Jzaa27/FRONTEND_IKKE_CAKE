class OrderModel {
  final int id;
  final String orderNumber;
  final int totalPrice;
  final String status;
  final String paymentMethod;
  final String? deliveryDate;
  final String? deliveryTime;
  final String? notes;
  final String? createdAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.totalPrice,
    required this.status,
    required this.paymentMethod,
    this.deliveryDate,
    this.deliveryTime,
    this.notes,
    this.createdAt,
  });

  // Mengubah angka dari int, double, atau String menjadi int.
  static int _parseInt(dynamic value) {
    if (value == null) return 0;

    if (value is int) return value;

    if (value is num) return value.round();

    final parsed = num.tryParse(value.toString().trim());

    return parsed?.round() ?? 0;
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: _parseInt(json['id']),
      orderNumber: json['order_number']?.toString() ?? '',
      totalPrice: _parseInt(json['total_price']),
      status: json['status']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? '',
      deliveryDate: json['delivery_date']?.toString(),
      deliveryTime: json['delivery_time']?.toString(),
      notes: json['notes']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'total_price': totalPrice,
      'status': status,
      'payment_method': paymentMethod,
      'delivery_date': deliveryDate,
      'delivery_time': deliveryTime,
      'notes': notes,
      'created_at': createdAt,
    };
  }
}
