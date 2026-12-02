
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

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: int.parse(json['id'].toString()),
      orderNumber: json['order_number'] ?? '',
      totalPrice: int.parse(json['total_price'].toString()),
      status: json['status'] ?? '',
      paymentMethod: json['payment_method'] ?? '',
      deliveryDate: json['delivery_date']?.toString(),
      deliveryTime: json['delivery_time']?.toString(),
      notes: json['notes'],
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
